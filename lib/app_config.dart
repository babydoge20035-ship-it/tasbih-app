import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// One dhikr entry: what is recited and how many times.
class Dhikr {
  const Dhikr({
    required this.text,
    required this.transliteration,
    required this.target,
  });

  final String text;
  final String transliteration;
  final int target;

  factory Dhikr.fromJson(Map<String, dynamic> json, Dhikr fallback) {
    return Dhikr(
      text: (json['text'] as String?) ?? fallback.text,
      transliteration:
          (json['transliteration'] as String?) ?? fallback.transliteration,
      target: (json['target'] as num?)?.toInt() ?? fallback.target,
    );
  }
}

/// Everything about the app that a description can change lives in
/// app_config.json at the repository root. This class reads it.
class AppConfig {
  AppConfig({
    required this.appName,
    required this.primaryColor,
    required this.accentColor,
    required this.backgroundColor,
    required this.textColor,
    required this.dark,
    required this.title,
    required this.subtitle,
    required this.counterSuffix,
    required this.tapHint,
    required this.resetLabel,
    required this.nextLabel,
    required this.doneMessage,
    required this.dhikrList,
  });

  final String appName;
  final Color primaryColor;
  final Color accentColor;
  final Color backgroundColor;
  final Color textColor;
  final bool dark;
  final String title;
  final String subtitle;
  final String counterSuffix;
  final String tapHint;
  final String resetLabel;
  final String nextLabel;
  final String doneMessage;
  final List<Dhikr> dhikrList;

  static const List<Dhikr> _fallbackDhikr = <Dhikr>[
    Dhikr(text: 'Subhan Allah', transliteration: 'Subhan Allah', target: 33),
  ];

  static Future<AppConfig> load() async {
    Map<String, dynamic> raw = <String, dynamic>{};
    try {
      final String text = await rootBundle.loadString('app_config.json');
      final dynamic decoded = json.decode(text);
      if (decoded is Map<String, dynamic>) {
        raw = decoded;
      }
    } catch (_) {
      raw = <String, dynamic>{};
    }
    return AppConfig.fromJson(raw);
  }

  factory AppConfig.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> theme =
        (json['theme'] as Map<String, dynamic>?) ?? <String, dynamic>{};
    final Map<String, dynamic> strings =
        (json['strings'] as Map<String, dynamic>?) ?? <String, dynamic>{};

    final List<Dhikr> dhikrList = <Dhikr>[];
    final dynamic dhikrRaw = json['dhikr'];
    if (dhikrRaw is List && dhikrRaw.isNotEmpty) {
      for (final dynamic item in dhikrRaw) {
        if (item is Map<String, dynamic>) {
          dhikrList.add(Dhikr.fromJson(item, _fallbackDhikr.first));
        }
      }
    }
    if (dhikrList.isEmpty) {
      dhikrList.addAll(_fallbackDhikr);
    }

    return AppConfig(
      appName: (json['app_name'] as String?) ?? 'Tasbih',
      primaryColor: _color(theme['primary_color'], const Color(0xFF0E7C66)),
      accentColor: _color(theme['accent_color'], const Color(0xFFC9A227)),
      backgroundColor: _color(theme['background_color'], const Color(0xFF08201C)),
      textColor: _color(theme['text_color'], const Color(0xFFF2F7F4)),
      dark: (theme['dark'] as bool?) ?? true,
      title: (strings['title'] as String?) ?? 'Tasbih',
      subtitle: (strings['subtitle'] as String?) ?? 'Dhikr counter',
      counterSuffix: (strings['counter_suffix'] as String?) ?? 'of',
      tapHint: (strings['tap_hint'] as String?) ?? 'Tap the circle to count',
      resetLabel: (strings['reset_label'] as String?) ?? 'Reset',
      nextLabel: (strings['next_label'] as String?) ?? 'Next dhikr',
      doneMessage:
          (strings['done_message'] as String?) ?? 'Target reached.',
      dhikrList: dhikrList,
    );
  }

  static Color _color(dynamic value, Color fallback) {
    if (value is! String) {
      return fallback;
    }
    String hex = value.replaceAll('#', '').trim();
    if (hex.length == 6) {
      hex = 'FF$hex';
    }
    final int? parsed = int.tryParse(hex, radix: 16);
    return parsed == null ? fallback : Color(parsed);
  }
}

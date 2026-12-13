import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_config.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final AppConfig config = await AppConfig.load();
  runApp(TasbihApp(config: config));
}

class TasbihApp extends StatelessWidget {
  const TasbihApp({super.key, required this.config});

  final AppConfig config;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = ColorScheme.fromSeed(
      seedColor: config.primaryColor,
      brightness: config.dark ? Brightness.dark : Brightness.light,
    ).copyWith(
      primary: config.primaryColor,
      secondary: config.accentColor,
      surface: config.backgroundColor,
    );

    return MaterialApp(
      title: config.appName,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: scheme,
        scaffoldBackgroundColor: config.backgroundColor,
        textTheme: ThemeData(
          brightness: config.dark ? Brightness.dark : Brightness.light,
        ).textTheme.apply(
              bodyColor: config.textColor,
              displayColor: config.textColor,
            ),
      ),
      home: CounterPage(config: config),
    );
  }
}

class CounterPage extends StatefulWidget {
  const CounterPage({super.key, required this.config});

  final AppConfig config;

  @override
  State<CounterPage> createState() => _CounterPageState();
}

class _CounterPageState extends State<CounterPage> {
  int _index = 0;
  int _count = 0;

  Dhikr get _dhikr => widget.config.dhikrList[_index];

  void _increment() {
    HapticFeedback.lightImpact();
    final bool reached = _count + 1 >= _dhikr.target;
    setState(() {
      _count = reached ? _dhikr.target : _count + 1;
    });
    if (reached) {
      _showDone();
    }
  }

  void _showDone() {
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(widget.config.doneMessage),
        backgroundColor: widget.config.primaryColor,
      ),
    );
  }

  void _reset() {
    setState(() {
      _count = 0;
    });
  }

  void _next() {
    setState(() {
      _index = (_index + 1) % widget.config.dhikrList.length;
      _count = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppConfig config = widget.config;
    final double progress =
        _dhikr.target == 0 ? 0 : _count / _dhikr.target;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const SizedBox(height: 8),
              Text(
                config.title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: config.textColor,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                config.subtitle,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: config.textColor.withValues(alpha: 0.65),
                ),
              ),
              const Spacer(),
              Text(
                _dhikr.text,
                textAlign: TextAlign.center,
                textDirection: TextDirection.rtl,
                style: TextStyle(
                  fontSize: 34,
                  height: 1.6,
                  fontWeight: FontWeight.w600,
                  color: config.accentColor,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                _dhikr.transliteration,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  color: config.textColor.withValues(alpha: 0.7),
                ),
              ),
              const SizedBox(height: 24),
              GestureDetector(
                onTap: _increment,
                child: Center(
                  child: SizedBox(
                    width: 240,
                    height: 240,
                    child: Stack(
                      alignment: Alignment.center,
                      children: <Widget>[
                        SizedBox(
                          width: 240,
                          height: 240,
                          child: CircularProgressIndicator(
                            value: progress,
                            strokeWidth: 10,
                            backgroundColor:
                                config.textColor.withValues(alpha: 0.12),
                            valueColor: AlwaysStoppedAnimation<Color>(
                              config.accentColor,
                            ),
                          ),
                        ),
                        Container(
                          width: 196,
                          height: 196,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: config.primaryColor.withValues(alpha: 0.22),
                            border: Border.all(
                              color: config.primaryColor,
                              width: 2,
                            ),
                          ),
                          child: Center(
                            child: Text(
                              '$_count',
                              style: TextStyle(
                                fontSize: 76,
                                fontWeight: FontWeight.w300,
                                color: config.textColor,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                '$_count ${config.counterSuffix} ${_dhikr.target}',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: config.textColor.withValues(alpha: 0.6),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                config.tapHint,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  color: config.textColor.withValues(alpha: 0.45),
                ),
              ),
              const Spacer(),
              Row(
                children: <Widget>[
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _reset,
                      icon: const Icon(Icons.refresh),
                      label: Text(config.resetLabel),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: config.textColor,
                        side: BorderSide(
                          color: config.textColor.withValues(alpha: 0.3),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _next,
                      icon: const Icon(Icons.skip_next),
                      label: Text(config.nextLabel),
                      style: FilledButton.styleFrom(
                        backgroundColor: config.primaryColor,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}

# Tasbih

A small Flutter tasbih (dhikr) counter. Everything a person sees or taps is
described in one file, `app_config.json`; the Dart code and the Android project
are generated from it.

## Change the app

Edit `app_config.json`:

| Key | What it controls |
| --- | --- |
| `app_name` | Name on the phone's launcher and in the title |
| `project_name`, `org` | Android package (`org.project_name`) |
| `version` | Version in the APK file name and the release tag |
| `theme.*` | Colours: primary, accent, background, text, dark/light |
| `strings.*` | Every label and message on screen |
| `dhikr[]` | The phrases, their transliteration and their target counts |

Commit the change. GitHub Actions builds a release APK on every push to `main`,
and the APK lands both as a workflow artifact and as a release asset.

## Build on demand

Actions -> "Build APK" -> Run workflow. The APK is attached to the run's
artifact and to a new release.

## Layout

- `app_config.json` - the whole app's content and look
- `lib/main.dart` - the counter screen
- `lib/app_config.dart` - reads and validates `app_config.json`
- `tool/prepare_android.py` - generates `android/` from the config
- `.github/workflows/build-apk.yml` - the build pipeline

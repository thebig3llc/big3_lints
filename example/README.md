# big3_lints_example

Sandbox Flutter app for testing `big3_lints` rules. The plugin loads from the
parent directory via `plugins: big3_lints: path: ../` in `analysis_options.yaml`.

## Layout

Each rule gets a folder under `lib/`:

| File | Purpose |
|------|---------|
| `violations.dart` | Code that must be flagged (marked `// expect_lint: <rule>`) |
| `compliant.dart` | Code that must not be flagged |
| `edge_cases.dart` | Undecided behavior, current result noted inline |

## Running

```sh
flutter pub get
dart analyze
```

In the IDE, run **Dart: Restart Analysis Server** after changing plugin code.

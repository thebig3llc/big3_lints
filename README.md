# big3_lints

Custom analysis rules and a shared lint set for Big 3 Dart and Flutter
projects. The rules run as a Dart analyzer plugin (built on
[`analysis_server_plugin`](https://pub.dev/packages/analysis_server_plugin)),
so they show up in the IDE, `dart analyze`, and `flutter analyze` alongside the
built-in lints.

## Requirements

- Dart SDK 3.12.4 or newer (`dart --version`).
- Read access to `github.com/thebig3llc/big3_lints` (the repository is
  private), with Git able to authenticate over HTTPS without prompting. On
  macOS, signing in once with Git stores the credentials in the Keychain;
  `gh auth setup-git` also works.

## Installation

### 1. Enable the plugin

Add a top-level `plugins` section to your project's `analysis_options.yaml`:

```yaml
plugins:
  big3_lints:
    git:
      url: https://github.com/thebig3llc/big3_lints.git
      ref: main # a branch, tag, or commit
```

`plugins` must be a **top-level** key. The older `analyzer: plugins:` form
belongs to the legacy plugin system and is ignored.

You do not need to add `big3_lints` to `pubspec.yaml` for the plugin to run.
The analysis server fetches and builds the plugin on its own.

To use a local checkout instead (for example, while working on a rule), point
at it with `path`, relative to the `analysis_options.yaml` file:

```yaml
plugins:
  big3_lints:
    path: ../big3_lints
```

### 2. (Optional) Use the shared lint set

The package also ships a lint set that builds on `flutter_lints` and adds
stricter rules, such as `always_use_package_imports`, `prefer_single_quotes`, and
`prefer_const_constructors`. To use it, add the package as a dev dependency:

```yaml
# pubspec.yaml
dev_dependencies:
  big3_lints:
    git:
      url: https://github.com/thebig3llc/big3_lints.git
      ref: main
```

Then include the lint set at the top of `analysis_options.yaml`, next to the
`plugins` section from step 1:

```yaml
include: package:big3_lints/src/analysis_options.yaml

plugins:
  big3_lints:
    git:
      url: https://github.com/thebig3llc/big3_lints.git
      ref: main
```

Run `flutter pub get` (or `dart pub get`) afterwards.

### 3. Restart the analysis server

In VS Code, open the command palette (`Cmd+Shift+P`) and run
**Dart: Restart Analysis Server**. The first start after enabling the plugin
takes longer while the server builds it.

## Configuration

### Change severity or disable a rule

Configure rules under the plugin's `diagnostics` key. A rule accepts `true`,
`false`, `info`, `warning`, or `error`:

```yaml
plugins:
  big3_lints:
    git:
      url: https://github.com/thebig3llc/big3_lints.git
      ref: main
    diagnostics:
      missing_public_docs: warning # or false to turn it off
```

### Ignore a diagnostic in code

Prefix the rule name with the plugin name:

```dart
// ignore: big3_lints/missing_public_docs
String legacyField = '';
```

```dart
// ignore_for_file: big3_lints/missing_public_docs
```

## Rules

| Rule | Default | Description |
|------|---------|-------------|
| `missing_public_docs` | `info`, enabled | Public types, methods, and fields must have a doc comment. |

### `missing_public_docs`

Reports public types and members that have no documentation comment (`///` or
`/** */`):

- classes, mixins, enums, extension types, and named extensions
- methods, getters, setters, and fields declared in those types

It does **not** report:

- private members (names starting with `_`)
- members of private types
- members of unnamed extensions
- top-level functions and variables
- constructors
- `@override` of the widget methods `build` and `createState`
- generated files. A file counts as generated if its name ends in a
  common generator suffix (`.g.dart`, `.freezed.dart`, `.gr.dart`,
  `.mocks.dart`, `.gen.dart`, `.pb*.dart`), or if the comments at the top of
  the file say it is generated and should not be edited (for example
  `// GENERATED CODE - DO NOT MODIFY BY HAND`). Files with
  `// ignore_for_file: type=lint`, such as `flutter gen-l10n` output, are
  also skipped.

Other members annotated with `@override`, such as `toString`, **are** reported.

```dart
class UserService {        // missing_public_docs
  String baseUrl = '';     // missing_public_docs
  void fetchUser() {}      // missing_public_docs
}

/// Talks to the user API.
class UserService {
  /// Base URL for API requests.
  String baseUrl = '';

  /// Fetches the current user.
  void fetchUser() {}
}
```

## Command line and CI

Plugin diagnostics are reported by both analyzers:

```sh
dart analyze
flutter analyze
```

Run them from the project root. The machine running them needs the same Git
access as step 1, because the plugin is fetched the first time it runs.

## Troubleshooting

**No `big3_lints` diagnostics appear.**

1. Check that `plugins` is a top-level key in `analysis_options.yaml`, not
   nested under `analyzer`.
2. Restart the analysis server.
3. Check that `git ls-remote https://github.com/thebig3llc/big3_lints.git`
   succeeds on your machine without asking for a password.
4. Run `dart analyze` from the project root and look for
   `An error occurred while executing an analyzer plugin`. `dart analyze`
   still exits successfully when the plugin fails to load, so check the
   output rather than the exit code.

**The plugin doesn't pick up a newer version.** The analysis server caches
built plugins in `~/.dartServer/.plugin_manager/`. Delete that directory and
restart the analysis server so the plugin is fetched and built again.

## Development

```
lib/
  main.dart                     # Plugin entry point (required, see below)
  big3_lints.dart               # Public library exports
  src/
    main.dart                   # Big3Lints plugin: registers rules
    missing_public_docs.dart    # missing_public_docs rule
    analysis_options.yaml       # Shared lint set
example/                        # Flutter app that uses the plugin via `path: ../`
```

`lib/main.dart` must exist and declare a top-level `plugin` variable. The
analysis server imports `package:big3_lints/main.dart` and reads `plugin` to
load the rules. If you move or rename it, the plugin fails to load without
reporting an error.

### Adding a rule

1. Create a class in `lib/src/` that extends `AnalysisRule`. Use
   `missing_public_docs.dart` as a template.
2. Register it in `Big3Lints.register` in `lib/src/main.dart`:
   - `registry.registerWarningRule(...)`: on by default.
   - `registry.registerLintRule(...)`: off until a project enables it with
     `diagnostics: { rule_name: true }`.
3. Add passing and failing cases under `example/lib/`.
4. Add the rule to the [Rules](#rules) table.

### Testing changes

The example app loads the plugin from this checkout:

```sh
cd example
dart analyze
```

`dart analyze` rebuilds the plugin when its source changes. In the IDE, restart
the analysis server after each change to the plugin.

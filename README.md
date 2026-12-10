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

The package also ships a lint set that builds on `flutter_lints` and adds:

- the analyzer's strict modes: `strict-casts`, `strict-inference`, and
  `strict-raw-types`
- async safety rules: `unawaited_futures` and `avoid_void_async`
- doc rules: `document_ignores` and
  `missing_code_block_language_in_doc_comment`
- rules for bugs that show up in release builds, such as
  `avoid_type_to_string`, `no_runtimeType_toString`, `test_types_in_equals`,
  and `throw_in_finally`
- style rules, such as `always_use_package_imports`, `prefer_single_quotes`,
  `prefer_const_constructors`, `prefer_final_locals`, and `use_colored_box`

The strict modes report **errors**, not lints. For example, an implicit
downcast from `dynamic` becomes a compile error. Expect new errors in existing
code when you first adopt the set.

To use it, add the package as a dev dependency:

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

The lint set does not exclude generated files. An `analyzer: exclude:` block
only applies to paths next to the file that declares it, so it has to go in
your own `analysis_options.yaml`:

```yaml
include: package:big3_lints/src/analysis_options.yaml

analyzer:
  exclude:
    - "**/*.g.dart"
    - "**/*.freezed.dart"
```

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

### Skip files for a rule

List glob patterns under a top-level `big3_lints` key in your project's
`analysis_options.yaml` to skip files for one rule. This is useful for
generated files the rule can't detect, such as generator output without a
recognizable header:

```yaml
big3_lints:
  missing_public_docs:
    exclude:
      - lib/generated/**
      - lib/api/api_client.dart
```

- Patterns are globs relative to the package root, like `analyzer: exclude:`.
  `lib/api/api_client.dart` matches only that file;
  `**/api_client.dart` matches it in any directory.
- `big3_lints` is its own top-level key, not part of `plugins: big3_lints:`.
  The analyzer warns about extra keys under `plugins`.
- Only the `analysis_options.yaml` at the package root is read. Sections in
  files pulled in with `include:` are ignored.
- Unlike `analyzer: exclude:`, other lints still run on these files.
- Restart the analysis server after changing the list.
- A malformed section, such as an `exclude` that isn't a list or an invalid
  glob, makes `dart analyze` fail with a `FormatException` that names the
  problem.

### Ignore a diagnostic in code

Prefix the rule name with the plugin name. The shared lint set enables
`document_ignores`, so put a comment above the ignore that says why:

```dart
// Kept for the v1 JSON format; removed in v2.
// ignore: big3_lints/missing_public_docs
String legacyField = '';
```

```dart
// Generated by hand-written tooling that can't emit doc comments.
// ignore_for_file: big3_lints/missing_public_docs
```

## Rules

| Rule | Default | Description |
|------|---------|-------------|
| `missing_public_docs` | `info`, enabled | Public types, methods, constructors, and fields must have a doc comment. |

### `missing_public_docs`

Reports public types and members that have no documentation comment (`///` or
`/** */`):

- classes, class type aliases (`class A = B with C;`), mixins, enums,
  extension types, and named extensions
- methods, getters, setters, and fields declared in those types
- fields declared by primary constructor parameters: parameters marked
  `final` or `var`, and an extension type's representation field. Put the
  doc comment before the parameter:

  ```dart
  /// A user id.
  extension type UserId(
    /// The raw id.
    int value
  ) {}
  ```

- constructors (unnamed, named, `const`, and `factory`) declared in classes
  and extension types, so their docs show in hovers and completion popups

It does **not** report:

- private members (names starting with `_`), including private named
  constructors such as `Foo._()`
- members of private types
- members of unnamed extensions
- top-level functions and variables
- enum constructors. Only the enum itself can call them.
- primary constructors declared in the type header, such as
  `class Rect(final int width, final int height)`. The type's doc comment
  covers the constructor; the fields its parameters declare are still
  reported. Parameters without `final` or `var` declare no field and are not
  reported.
- members annotated with `@override`, such as `build`, `initState`,
  `dispose`, `props`, `toString`, and `==`. They inherit the docs of the
  member they override. Only the annotation is checked, so an override
  without `@override` is still reported (`annotate_overrides`, in
  `flutter_lints`, flags the missing annotation too).
- generated files. A file counts as generated if:
  - its name ends in a common generator suffix (`.g.dart`, `.freezed.dart`,
    `.gr.dart`, `.mocks.dart`, `.gen.dart`, `.pb*.dart`)
  - a `//` comment at the top of the file starts by saying what generated
    it: `// Generated by`, `// File generated by`, `// Code generated by`, or
    `// This file is generated by` (for example
    `// File generated by FlutterFire CLI.` in `firebase_options.dart`)
  - the comments at the top of the file say it is generated and should not
    be edited (for example `// GENERATED CODE - DO NOT MODIFY BY HAND`)

  Files with `// ignore_for_file: type=lint`, such as `flutter gen-l10n`
  output, are also skipped.
- files in the package's test directories: `test/`, `integration_test/`,
  `test_driver/`, and `testing/`
- files matched by the rule's `exclude` patterns (see
  [Skip files for a rule](#skip-files-for-a-rule))

```dart
class UserService {        // missing_public_docs
  UserService();           // missing_public_docs
  String baseUrl = '';     // missing_public_docs
  void fetchUser() {}      // missing_public_docs
}

/// Talks to the user API.
class UserService {
  /// Creates a service that talks to the production API.
  UserService();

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

**`dart analyze` fails with `FormatException: big3_lints: ...`.** The
`big3_lints` section of `analysis_options.yaml` is malformed. The message
names the file and the key to fix. See
[Skip files for a rule](#skip-files-for-a-rule).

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
    rule_excludes.dart          # Per-rule `exclude` globs from analysis_options.yaml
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

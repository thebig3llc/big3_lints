# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this is

`big3_lints` is a Dart analyzer plugin built on `analysis_server_plugin` (the new plugin system, configured with a top-level `plugins:` key, not `analyzer: plugins:`). It also ships a shared lint set at `lib/src/analysis_options.yaml` that builds on `flutter_lints`. Consumers pull it from the private GitHub repo by `git:` URL. It is not published to pub.dev. `README.md` is the user-facing doc for install, config, and rule behavior.

The parent directory's `../CLAUDE.md` describes the chat UI kit packages and does not apply here.

## Commands

```sh
dart pub get                 # package root
cd example && dart analyze   # exercise the plugin against the fixtures
dart analyze                 # from root: analyzes lib/ and example/ (example loads the plugin)
dart format lib example/lib
```

There is no `test/` directory and no unit test harness. Verification means running `dart analyze` in `example/` and checking the reported diagnostics against the fixture comments (see below).

Gotchas when verifying:
- `dart analyze` exits 0 even if the plugin fails to load. Look for `An error occurred while executing an analyzer plugin` in the output.
- `dart analyze` rebuilds the plugin when its source changes. The IDE does not; restart the analysis server.
- Stale plugin builds are cached in `~/.dartServer/.plugin_manager/`. Delete it if changes don't show up.

## Architecture

- `lib/main.dart` re-exports `plugin` from `lib/src/main.dart`. The analysis server generates a bootstrap that imports `package:big3_lints/main.dart` and reads the top-level `plugin` variable. Renaming or moving either one breaks loading **silently**.
- `lib/src/main.dart`: `Big3Lints extends Plugin`. Rules are registered in `register()`:
  - `registerWarningRule`: on by default.
  - `registerLintRule`: off until a consumer enables it under `plugins: big3_lints: diagnostics:`.
- Each rule is a class in `lib/src/` extending `AnalysisRule`. It declares a `LintCode`, and `registerNodeProcessors` adds a private `SimpleAstVisitor` for the node types it cares about. `missing_public_docs.dart` is the reference implementation. It uses `addCompilationUnit` to compute per-file state (generated-file detection) before member visits, and `rule.reportAtToken` to report.
- Diagnostics are namespaced by plugin name in ignores: `// ignore: big3_lints/<rule_name>`.
- The root `analysis_options.yaml` includes `lib/src/analysis_options.yaml`, so the plugin's own code must pass the shared lint set (`always_use_package_imports`, `prefer_single_quotes`, `directives_ordering`, and so on).

## Example fixtures

`example/` is a Flutter app whose `analysis_options.yaml` loads the plugin with `path: ../`. Fixtures for each rule live in `example/lib/<rule_name>/`:
- `violations.dart`: every line marked `// expect_lint: <rule_name>` (or `(xN)` for multiple hits) should be reported.
- `compliant.dart`: should produce no diagnostics from the rule.
- `edge_cases.dart`: debatable cases, each with a note saying whether it is currently flagged. Update the notes when the behavior changes.
- `generated_*.dart` / `*.g.dart`: generated-file skipping.

`expect_lint` comments are documentation only (a `custom_lint` convention). Nothing checks them automatically.

## Adding or changing a rule

1. Add the rule class in `lib/src/` and register it in `Big3Lints.register`.
2. Export it from `lib/big3_lints.dart`.
3. Add fixtures under `example/lib/<rule_name>/`.
4. Update the Rules table and the rule's section in `README.md`. The README documents the exact exemptions for each rule, so keep it in sync with the code.

## Dependencies

`analyzer` is pinned to a wide range (`>=13.0.0 <15.0.0`), and dependencies have been downgraded several times to fix pub resolution failures in consuming projects (consumers add this package as a `dev_dependency` to get the lint set). Don't tighten or bump these constraints without checking that they still resolve alongside typical Flutter app dependencies. `pubspec.lock` is gitignored.

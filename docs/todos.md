# Todos

Open findings from the code review of the constructor and primary-constructor
changes to `missing_public_docs` (December 2026), plus follow-ups noted while
making them.

Items are listed in the order to tackle them. Items 1 and 2 come first because
they belong to the constructor change that hasn't been committed yet, and should
be settled before it is. Item 3 is the most severe bug overall and comes right
after.

Severity labels: **Important** is a bug that causes wrong results or silently
lost diagnostics. **Nit** is minor, or a consistency or process issue.
**Follow-up** is not a bug.

## Before committing the constructor change

### 1. Enum factory constructors are never reported (Important)

- **Where:** `visitConstructorDeclaration` in `lib/src/missing_public_docs.dart`
  (the "Enum constructors can only be called inside the enum" check).
- **Problem:** The rule skips every constructor declared in an enum. That
  reasoning only holds for generative constructors. A factory constructor such
  as `factory Color.parse(String s)` can be called from anywhere as
  `Color.parse('red')`, so callers see that it has no docs.
- **Example:** `/// Colors. enum Color { red, green; factory Color.parse(String s) => values.byName(s); }`
  has no diagnostic on `Color.parse`.
- **Fix:** Skip enum constructors only when `node.factoryKeyword == null`.
  Correct the same claim in the README ("enum constructors. Only the enum
  itself can call them."), in the `Priority` note in `compliant.dart`, and in
  the `Size` note in `edge_cases.dart`. Add an enum factory case to
  `violations.dart`.
- **Effort:** Small.

### 2. Decide how to roll out the new constructor diagnostics (Nit, needs a decision)

- **Where:** `registerNodeProcessors` in `lib/src/missing_public_docs.dart`.
- **Problem:** The rule is on by default, so updating the git ref reports
  every undocumented public constructor in consuming apps. That includes every
  widget's `const Foo({super.key});` and every freezed
  `const factory User(...) = _User;`. `flutter analyze` exits 1 on infos by
  default, so consumer CI can start failing with no code change on their side.
- **Decisions needed:**
  - Commit as a breaking change (`feat(lint)!:` with a `BREAKING CHANGE:`
    footer that explains the migration), or put constructor checks behind an
    opt-in.
  - Whether to exempt constructors whose only parameter is `super.key`.
  - Whether to exempt freezed-style redirecting factories (`= _User;`).
- **Also:** Add a `CHANGELOG.md` entry for the new constructor, class type
  alias, and primary-constructor field checks.

## Bugs in the `exclude` option

### 3. A malformed `big3_lints:` section silently turns the rule off (Important)

- **Where:** `RuleExcludes.isExcluded` in `lib/src/rule_excludes.dart`,
  called from `_Visitor.visitCompilationUnit`.
- **Problem:** A malformed section makes `isExcluded` throw a
  `FormatException` on purpose, expecting it to surface as an error.
  `analysis_server_plugin` catches it in `runZonedGuarded` and sends only a
  non-fatal plugin error. Analysis of every library stops before anything is
  reported, and `dart analyze` still exits 0.
- **Example:** A user writes `exlude:` or `exclude: lib/gen/**` (not a list)
  under `big3_lints: missing_public_docs:`. No `missing_public_docs`
  diagnostics appear anywhere, CI passes, and doc enforcement stops with no
  visible sign.
- **The README is wrong too:** the bullet on malformed sections in the
  "Skip files for a rule" section, and the troubleshooting entry
  "`dart analyze` fails with `FormatException: big3_lints: ...`", both say
  `dart analyze` fails. It doesn't.
- **Fix options (needs a decision):**
  - Catch the error once per options file, log it, and keep linting with no
    excludes.
  - Or report a diagnostic on `analysis_options.yaml` so the mistake shows in
    the IDE and in `dart analyze`.
  - Either way, update the README to match.
- **Tackle together with item 4:** same code path, same failure.

### 4. A read failure on `analysis_options.yaml` aborts the rule (Nit)

- **Where:** `RuleExcludes._parse` in `lib/src/rule_excludes.dart`
  (`file.readAsStringSync()`).
- **Problem:** Only `YamlException` is caught. A `FileSystemException`
  (permission denied, or the file deleted between the `exists` check and the
  read) escapes and drops the rule's diagnostics for that pass, the same way
  item 3 does.
- **Example:** An editor saves `analysis_options.yaml` by deleting and
  rewriting it during re-analysis. That pass reports nothing.
- **Fix:** Catch `FileSystemException`, log it, and return no excludes.

### 5. A misspelled rule name under `big3_lints:` is ignored silently (Nit)

- **Where:** `RuleExcludes._parse` in `lib/src/rule_excludes.dart`
  (`plugin[ruleName]` lookup).
- **Problem:** Unknown option keys under a rule are rejected, but unknown rule
  names under `big3_lints:` are never checked.
- **Example:** `big3_lints: { missing_public_doc: { exclude: [lib/generated/**] } }`
  (missing the "s"). Generated files keep getting flagged, and nothing points
  to the typo.
- **Fix:** Check that every key under `big3_lints` is a registered rule name.
  Surface unknown keys the same way item 3 decides to surface errors.

## Rule consistency

### 6. Constructors that outside code can't call are still reported (Nit, needs a decision)

- **Where:** `visitConstructorDeclaration` in `lib/src/missing_public_docs.dart`.
- **Problem:** The reason for exempting enum constructors (callers outside the
  type never see them) also applies to generative constructors of `sealed`,
  `abstract interface`, and `abstract final` classes. Outside the library
  these can't be instantiated or extended. They are still reported.
- **Example:** `/// Shapes. sealed class Shape { const Shape(); }` reports
  `Shape()`, but only subclasses in the same library can call it.
- **Fix options:** Also skip generative constructors of these classes, or keep
  reporting them and record the inconsistency in `edge_cases.dart`.

### 7. `typedef` aliases are never reported (Follow-up)

- **Where:** `registerNodeProcessors` in `lib/src/missing_public_docs.dart`.
- **Problem:** Class type aliases (`class A = B with C;`) are now checked, but
  `typedef Callback = void Function();` and `typedef Json = Map<String, Object?>;`
  are not. The README doesn't promise them, so this isn't a bug.
- **Fix if wanted:** Register `addGenericTypeAlias`, add a
  `GenericTypeAlias` case to `_typeName`, add fixtures, and list it in the
  README.

## Process and housekeeping

### 8. Confirm the new `glob` and `yaml` dependencies (Nit)

- **Where:** `pubspec.yaml`.
- **Problem:** The branch adds `glob: ^2.0.0` and `yaml: ^3.0.0` as direct
  dependencies. The project's rule is to confirm new dependencies, and
  `CLAUDE.md` warns that constraints must keep resolving in consumer apps.
- **Fix:** Confirm both were intended, and check that they resolve alongside
  typical Flutter app dependencies. Risk is low: both are already transitive
  dependencies of `analyzer`.

### 9. Check that hovers show doc comments on primary-constructor fields (Follow-up)

- **Problem:** The rule tells users to put `///` before a declaring parameter,
  for example `extension type UserId(/// The raw id. int value)`. The analyzer
  source suggests the field takes its docs from that comment, but this hasn't
  been checked in the IDE.
- **Check:** In `example/lib/missing_public_docs/compliant.dart`, hover
  `width` on a `Rect` instance and `value` on a `UserId`. If no docs appear,
  revisit the README guidance.

### 10. Keep `violations.dart` out of `dart format` (Follow-up)

- **Problem:** `example/lib/missing_public_docs/violations.dart` is
  deliberately unformatted. `dart format` moves the trailing
  `// expect_lint:` comments off the lines they mark. `CLAUDE.md` says to run
  `dart format lib example/lib`, which would break them.
- **Fix:** Add a note to `CLAUDE.md` and leave the file out of the format
  command.

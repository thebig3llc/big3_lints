# big3_lints

Custom lint rules for Big 3 projects, built with `analysis_server_plugin`.

## Rules

| Rule | Severity | Description |
|------|----------|-------------|
| `missing_public_docs` | Warning | Public methods and fields must have `///` doc comments |

## Usage

### 1. Add to `pubspec.yaml`

```yaml
dev_dependencies:
  big3_lints: ^0.0.1
```

### 2. Enable in `analysis_options.yaml`

```yaml
analyzer:
  plugins:
    - big3_lints
```

### 3. Restart the analysis server

In VS Code: `Cmd+Shift+P` → **Dart: Restart Analysis Server**

Violations will appear as warnings in the IDE and in `dart analyze`.

## Example

```dart
// Warning: missing doc comment
class MyService {
  String apiKey = '';       // ⚠ missing_public_docs
  void fetchData() {}       // ⚠ missing_public_docs
}

// Correct
class MyService {
  /// The API key used for authenticated requests.
  String apiKey = '';

  /// Fetches data from the remote API.
  void fetchData() {}
}
```

Private members (prefixed with `_`) are exempt.

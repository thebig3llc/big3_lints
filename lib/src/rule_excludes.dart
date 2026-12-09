import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/file_system/file_system.dart';
import 'package:glob/glob.dart';
import 'package:yaml/yaml.dart';

/// Files that a rule skips, read from the `big3_lints` section of the
/// package's root `analysis_options.yaml`:
///
/// ```yaml
/// big3_lints:
///   missing_public_docs:
///     exclude:
///       - lib/firebase_options.dart
/// ```
///
/// Patterns are globs relative to the package root, like
/// `analyzer: exclude:`. The plugin reads this section itself because
/// `analysis_server_plugin` has no per-rule options.
class RuleExcludes {
  /// The rule's key under the `big3_lints` section.
  final String ruleName;

  /// Parsed globs per options file path, reused until the file changes.
  final Map<String, ({int modificationStamp, List<Glob> globs})> _cache = {};

  /// Creates the excludes for the rule named [ruleName].
  RuleExcludes(this.ruleName);

  /// Whether the unit being analyzed in [context] matches one of the rule's
  /// exclude patterns.
  ///
  /// Throws a [FormatException] if the rule's section is malformed, so the
  /// mistake surfaces as a plugin error instead of being ignored.
  bool isExcluded(RuleContext context) {
    final root = context.package?.root;
    final path = context.currentUnit?.file.path;
    if (root == null || path == null) return false;

    final globs = _globsFor(root);
    if (globs.isEmpty) return false;

    final relativePath = root.provider.pathContext.relative(
      path,
      from: root.path,
    );
    return globs.any((glob) => glob.matches(relativePath));
  }

  /// The exclude globs in [root]'s `analysis_options.yaml`, re-read only
  /// when the file has changed.
  List<Glob> _globsFor(Folder root) {
    final file = root.getFile('analysis_options.yaml');
    if (!file.exists) return const [];

    final stamp = file.modificationStamp;
    final cached = _cache[file.path];
    if (cached != null && cached.modificationStamp == stamp) {
      return cached.globs;
    }

    final globs = _parse(file);
    _cache[file.path] = (modificationStamp: stamp, globs: globs);
    return globs;
  }

  /// Reads the `big3_lints: <ruleName>: exclude:` globs from [file].
  List<Glob> _parse(File file) {
    final Object? options;
    try {
      options = loadYaml(file.readAsStringSync());
    } on YamlException {
      // The analyzer already reports syntax errors in analysis_options.yaml.
      return const [];
    }
    if (options is! Map) return const [];

    final plugin = options['big3_lints'];
    if (plugin == null) return const [];
    if (plugin is! Map) throw _error(file, '`big3_lints` must be a map.');

    final rule = plugin[ruleName];
    if (rule == null) return const [];
    if (rule is! Map) {
      throw _error(file, '`big3_lints: $ruleName` must be a map.');
    }
    for (final key in rule.keys) {
      if (key != 'exclude') {
        throw _error(
          file,
          'Unknown option `$key` under `big3_lints: $ruleName`. '
          'Supported options: exclude.',
        );
      }
    }

    final exclude = rule['exclude'];
    if (exclude == null) return const [];
    if (exclude is! List) {
      throw _error(
        file,
        '`big3_lints: $ruleName: exclude` must be a list of glob patterns.',
      );
    }
    return [for (final pattern in exclude) _glob(pattern, file)];
  }

  /// Compiles [pattern] from [file] into a [Glob].
  Glob _glob(Object? pattern, File file) {
    if (pattern is! String) {
      throw _error(
        file,
        'Exclude patterns for `$ruleName` must be strings, got `$pattern`.',
      );
    }
    try {
      return Glob(pattern, context: file.provider.pathContext);
    } on FormatException catch (e) {
      throw _error(
        file,
        'Invalid exclude pattern `$pattern` for `$ruleName`: ${e.message}',
      );
    }
  }

  FormatException _error(File file, String message) =>
      FormatException('big3_lints: ${file.path}: $message');
}

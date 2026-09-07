import 'package:analysis_server_plugin/plugin.dart';
import 'package:analysis_server_plugin/registry.dart';
import 'package:big3_lints/src/missing_public_docs.dart';

/// The plugin instance that the Dart Analysis Server looks up when it loads
/// this package as an analyzer plugin.
///
/// The name and location of this variable are part of the
/// `analysis_server_plugin` contract: the server generates a bootstrap file
/// which imports `package:big3_lints/main.dart` and references `plugin`.
final Plugin plugin = Big3Lints();

/// Registers the Big 3 custom analysis rules with the analysis server.
class Big3Lints extends Plugin {
  @override
  String get name => 'big3_lints';

  @override
  void register(PluginRegistry registry) {
    registry.registerWarningRule(MissingPublicDocs());
  }
}

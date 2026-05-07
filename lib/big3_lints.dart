import 'dart:async';

import 'package:analysis_server_plugin/plugin.dart';
import 'package:analysis_server_plugin/registry.dart';
import 'package:big3_lints/src/missing_public_docs.dart';

class Big3Lints extends Plugin{
  @override
  String get name => 'Big 3 Plugin';

  @override
  FutureOr<void> register(PluginRegistry registry) {
    registry.registerWarningRule(MissingPublicDocs());
  }
}
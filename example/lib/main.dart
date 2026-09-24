// Sandbox app for exercising big3_lints rules.
//
// Rule test files live in lib/<rule_name>/:
//   violations.dart  - code that must be flagged
//   compliant.dart   - code that must not be flagged
//   edge_cases.dart  - behavior still under discussion
//
// Run `dart analyze` in this directory to see diagnostics.

import 'package:flutter/material.dart';

void main() {
  runApp(const MainApp());
}

/// Root widget.
class MainApp extends StatelessWidget {
  /// Creates the root widget.
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: Scaffold(
        body: Center(
          child: Text('big3_lints example'),
        ),
      ),
    );
  }
}

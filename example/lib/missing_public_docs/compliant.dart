// Nothing in this file should trigger `missing_public_docs`.

import 'package:flutter/widgets.dart';

/// Documented service.
class UserService {
  /// Base URL for API requests.
  String baseUrl = 'https://api.example.com';

  /// Retry and timeout settings.
  int retries = 3, timeoutSeconds = 30;

  // ignore: slash_for_doc_comments
  /** Block-style doc comments count too. */
  static const String version = '1.0.0';

  // Private members are exempt.
  String _token = '';
  void _refresh() => _token = '';

  /// Fetches a user by [id].
  void fetchUser(String id) => _refresh();

  /// Display name for the current user.
  String get displayName => _token;
}

/// Documented mixin.
mixin Loggable {
  /// Logs [message].
  void log(String message) {}
}

/// Documented stateful widget.
class Counter extends StatefulWidget {
  /// Creates a [Counter].
  const Counter({super.key});

  // `createState` overrides are exempt.
  @override
  State<Counter> createState() => _CounterState();
}

class _CounterState extends State<Counter> {
  @override
  Widget build(BuildContext context) => const SizedBox();
}

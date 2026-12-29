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

/// Documented stateful widget with a public state class.
class Clock extends StatefulWidget {
  /// Creates a [Clock].
  const Clock({super.key});

  @override
  State<Clock> createState() => ClockState();
}

/// Public state class. Its lifecycle overrides are exempt.
class ClockState extends State<Clock> {
  int _ticks = 0;

  @override
  void initState() {
    super.initState();
    _ticks = 1;
  }

  @override
  void dispose() {
    _ticks = 0;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Text('$_ticks');
}

/// Base for value types, like `Equatable` from `package:equatable`.
abstract class Value {
  /// The fields compared for equality.
  List<Object?> get props;
}

/// Documented value type. Overridden getters, operators and methods are
/// exempt.
class Money implements Value {
  /// Creates an amount of money.
  const Money(this.cents, this.currency);

  /// Amount in cents.
  final int cents;

  /// ISO 4217 currency code.
  final String currency;

  @override
  List<Object?> get props => [cents, currency];

  @override
  bool operator ==(Object other) =>
      other is Money && other.cents == cents && other.currency == currency;

  @override
  int get hashCode => Object.hash(cents, currency);

  @override
  String toString() => 'Money($cents $currency)';
}

/// Interface with a getter.
abstract class Named {
  /// Display name.
  String get name;
}

/// Documented class with documented named and factory constructors.
class Session {
  /// Creates a session for [user].
  Session(this.user);

  /// Creates a session with no signed-in user.
  Session.anonymous() : user = '';

  /// Reads a session from [json].
  factory Session.fromJson(Map<String, Object?> json) =>
      Session(json['user']! as String);

  // Private constructors are exempt.
  Session._restored() : user = 'restored';

  /// The signed-in user, or empty when anonymous.
  final String user;

  /// Restores the last session.
  static Session restore() => Session._restored();
}

/// Documented enum. Enum constructors are exempt because only the enum itself
/// can call them.
enum Priority {
  /// Low priority.
  low(1),

  /// High priority.
  high(2);

  const Priority(this.weight);

  /// Sort weight.
  final int weight;
}

/// Documented class whose primary constructor declares documented fields.
class Rect(
  /// Width in pixels.
  final int width,

  /// Height in pixels.
  final int height,
) {}

/// Documented extension type with a documented representation field.
extension type UserId(
  /// The raw id.
  int value
) {}

/// Documented class type alias.
class LoggedService = UserService with Loggable;

/// Documented class whose primary constructor declares an overriding field.
/// Overriding fields are exempt.
class Pet(@override final String name) implements Named {}

/// Documented class that overrides a getter with a field. Overriding fields
/// are exempt.
class Person implements Named {
  /// Creates a person called [name].
  Person(this.name);

  @override
  final String name;
}

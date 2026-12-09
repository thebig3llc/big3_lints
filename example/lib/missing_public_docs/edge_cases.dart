// Cases where the desired behavior is debatable. Current rule behavior noted
// inline; adjust the rule and update these notes as decisions are made.

import 'package:flutter/widgets.dart';

/// Widget with overrides.
class Greeting extends StatelessWidget {
  /// Creates a [Greeting].
  const Greeting({super.key});

  // Members marked `@override` inherit docs from the member they override.
  // Currently NOT flagged.
  @override
  Widget build(BuildContext context) => const SizedBox();

  @override
  String toStringShort() => 'Greeting';
}

/// Class with an override that is missing its annotation.
class Labeled {
  /// Creates a [Labeled].
  const Labeled();

  // The rule checks for the `@override` annotation, not the class hierarchy,
  // so an unannotated override is reported. Currently FLAGGED.
  // ignore: annotate_overrides
  String toString() => 'Labeled';
}

// Public members inside a private class aren't part of the public API.
// Currently NOT flagged.
class _Internal {
  int count = 0;
  void increment() => count++;
}

// Top-level types are checked. Currently FLAGGED.
class UndocumentedClass {}

// Top-level functions and variables are not visited by the rule. Currently
// NOT flagged.
int topLevelCounter = 0;
void topLevelFunction() {}

// Constructors are not visited by the rule. Currently NOT flagged.
/// Documented class, undocumented constructor.
class Point {
  Point(this.x, this.y);

  /// X coordinate.
  final int x;

  /// Y coordinate.
  final int y;
}

/// Keeps the private class referenced so it isn't reported as unused.
int useInternal() => _Internal().count;

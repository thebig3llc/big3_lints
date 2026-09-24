// Cases where the desired behavior is debatable. Current rule behavior noted
// inline; adjust the rule and update these notes as decisions are made.

import 'package:flutter/widgets.dart';

/// Widget with an override.
class Greeting extends StatelessWidget {
  /// Creates a [Greeting].
  const Greeting({super.key});

  // Overrides inherit docs from the parent. Currently FLAGGED.
  @override
  Widget build(BuildContext context) => const SizedBox();
}

// Public members inside a private class aren't part of the public API.
// Currently FLAGGED.
class _Internal {
  int count = 0;
  void increment() => count++;
}

// Top-level declarations are not visited by the rule. Currently NOT flagged.
int topLevelCounter = 0;
void topLevelFunction() {}
class UndocumentedClass {}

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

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

// An undocumented constructor in a documented class, so the constructor has
// no info in hovers or completion popups. Currently FLAGGED.
/// Documented class, undocumented constructor.
class Point {
  Point(this.x, this.y);

  /// X coordinate.
  final int x;

  /// Y coordinate.
  final int y;
}

// Enum constructors can only be called inside the enum, so callers never see
// their docs. Currently NOT flagged.
/// Documented enum, undocumented constructor.
enum Size {
  /// Small.
  small(8),

  /// Large.
  large(16);

  const Size(this.pixels);

  /// Size in pixels.
  final int pixels;
}

// A primary constructor parameter without `final` or `var` doesn't declare a
// field, so it isn't public API. Currently NOT flagged.
/// Documented class with a plain primary constructor parameter.
class Scaled(int factor) {
  /// The factor, doubled.
  final int doubled = factor * 2;
}

/// Keeps the private class referenced so it isn't reported as unused.
int useInternal() => _Internal().count;

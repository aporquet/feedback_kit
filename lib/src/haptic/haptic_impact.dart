/// Physical haptic patterns, abstracting Flutter's `HapticFeedback` calls.
///
/// Each value maps to a concrete `HapticFeedback` method in
/// `DefaultHapticRenderer`:
/// - [light]: `HapticFeedback.lightImpact()`
/// - [medium]: `HapticFeedback.mediumImpact()`
/// - [heavy]: `HapticFeedback.heavyImpact()`
/// - [selection]: `HapticFeedback.selectionClick()`
/// - [vibrate]: `HapticFeedback.vibrate()`
enum HapticImpact {
  /// A light collision.
  light,

  /// A medium collision.
  medium,

  /// A heavy collision.
  heavy,

  /// A selection tick (e.g. scrolling through a picker).
  selection,

  /// A long, generic vibration.
  vibrate,
}

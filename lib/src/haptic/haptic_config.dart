import 'package:flutter/foundation.dart';

import '../types/feedback_style.dart';
import '../types/map_hash.dart';
import 'haptic_impact.dart';

/// Configuration for haptic feedback.
///
/// Maps each [FeedbackStyle] to a physical [HapticImpact], and allows
/// disabling haptics globally via [enabled].
@immutable
class HapticConfig {
  /// Physical pattern played for each [FeedbackStyle].
  final Map<FeedbackStyle, HapticImpact> impacts;

  /// Whether haptic feedback is played at all.
  ///
  /// When false, [DefaultHapticRenderer] is a no-op — useful to honor a
  /// user "reduce haptics" preference from a single place.
  final bool enabled;

  const HapticConfig({
    this.impacts = const {
      FeedbackStyle.success: HapticImpact.medium,
      FeedbackStyle.warning: HapticImpact.medium,
      FeedbackStyle.error: HapticImpact.heavy,
      FeedbackStyle.info: HapticImpact.light,
    },
    this.enabled = true,
  });

  /// Returns the [HapticImpact] configured for [style].
  ///
  /// Falls back to [HapticImpact.light] if the style is not mapped.
  HapticImpact impactFor(FeedbackStyle style) {
    return impacts[style] ?? HapticImpact.light;
  }

  /// Creates a copy with the given values replaced.
  HapticConfig copyWith({
    Map<FeedbackStyle, HapticImpact>? impacts,
    bool? enabled,
  }) {
    return HapticConfig(
      impacts: impacts ?? this.impacts,
      enabled: enabled ?? this.enabled,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is HapticConfig &&
        mapEquals(other.impacts, impacts) &&
        other.enabled == enabled;
  }

  @override
  int get hashCode => Object.hash(enabled, mapContentHash(impacts));
}

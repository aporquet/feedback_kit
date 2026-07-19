import 'package:flutter/services.dart';

import '../haptic/haptic_config.dart';
import '../haptic/haptic_impact.dart';
import '../haptic/haptic_request.dart';

/// Default haptic renderer, backed by Flutter's [HapticFeedback].
///
/// Used by `FeedbackBuilder` when no custom `HapticTrigger` is provided.
/// Needs no [BuildContext] — the effect is a platform channel call.
class DefaultHapticRenderer {
  const DefaultHapticRenderer._();

  /// Plays the haptic described by [request], honoring [config].
  ///
  /// No-op when [HapticConfig.enabled] is false.
  static void trigger(HapticRequest request, HapticConfig config) {
    if (!config.enabled) return;

    switch (config.impactFor(request.style)) {
      case HapticImpact.light:
        HapticFeedback.lightImpact();
      case HapticImpact.medium:
        HapticFeedback.mediumImpact();
      case HapticImpact.heavy:
        HapticFeedback.heavyImpact();
      case HapticImpact.selection:
        HapticFeedback.selectionClick();
      case HapticImpact.vibrate:
        HapticFeedback.vibrate();
    }
  }
}

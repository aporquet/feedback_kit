import 'package:flutter/foundation.dart';

import '../types/feedback_style.dart';

/// Represents a pending haptic feedback request.
///
/// A haptic request carries no UI — only the semantic [style], which
/// [HapticConfig] maps to a concrete physical pattern.
@immutable
class HapticRequest {
  /// The semantic style driving which haptic pattern is played.
  final FeedbackStyle style;

  const HapticRequest({this.style = FeedbackStyle.info});
}

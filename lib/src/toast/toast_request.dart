import 'package:flutter/foundation.dart';

import '../types/feedback_style.dart';

/// Toast display position.
enum ToastPosition { top, center, bottom }

/// Represents a toast display request.
///
/// A toast is a lightweight, non-intrusive feedback that disappears automatically.
/// Unlike snackbars, toasts have no action and display as an overlay
/// without blocking the UI.
@immutable
class ToastRequest {
  /// Message to display in the toast.
  final String message;

  /// Visual style of the toast (colors based on Theme).
  final FeedbackStyle style;

  /// Display duration. If null, uses [ToastConfig] default duration.
  final Duration? duration;

  /// Toast display position.
  final ToastPosition position;

  const ToastRequest({
    required this.message,
    this.style = FeedbackStyle.info,
    this.duration,
    this.position = ToastPosition.bottom,
  });
}

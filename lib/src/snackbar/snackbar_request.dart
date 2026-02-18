import 'package:flutter/material.dart';

import '../types/feedback_style.dart';

/// Represents a pending snackbar display request.
///
/// Contains all the information needed to display a snackbar:
/// - [message]: The text to display
/// - [style]: The visual style (info, warning, error, success)
/// - [duration]: Display duration (optional, uses config default otherwise)
/// - [actionLabel]: Action button label (optional)
/// - [onAction]: Action button callback (optional)
/// - [behavior]: Snackbar behavior (floating, fixed)
@immutable
class SnackbarRequest {
  /// The message to display in the snackbar.
  final String message;

  /// The visual style of the snackbar.
  final FeedbackStyle style;

  /// Custom display duration.
  /// If null, uses [SnackbarConfig] default duration.
  final Duration? duration;

  /// Action button label.
  /// If null, no action button is displayed.
  final String? actionLabel;

  /// Callback invoked when the user taps the action button.
  final VoidCallback? onAction;

  /// Snackbar behavior (floating or fixed).
  /// If null, uses [SnackbarConfig] default behavior.
  final SnackBarBehavior? behavior;

  const SnackbarRequest({
    required this.message,
    this.style = FeedbackStyle.info,
    this.duration,
    this.actionLabel,
    this.onAction,
    this.behavior,
  });
}

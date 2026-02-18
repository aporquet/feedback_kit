import 'package:flutter/material.dart';

import '../types/feedback_style.dart';

/// Represents a dialog display request.
///
/// A dialog is a modal feedback that requires user action.
/// Can be used for confirmations, alerts or simple forms.
@immutable
class DialogRequest {
  /// Dialog title.
  final String title;

  /// Optional text message (plain text).
  final String? message;

  /// Optional custom widget content (replaces [message]).
  final Widget? content;

  /// Visual style of the dialog (affects icon and colors).
  final FeedbackStyle style;

  /// Confirm button label.
  final String confirmLabel;

  /// Cancel button label. If null, no cancel button is shown.
  final String? cancelLabel;

  /// If true, the dialog can be dismissed by tapping outside.
  final bool barrierDismissible;

  const DialogRequest({
    required this.title,
    this.message,
    this.content,
    this.style = FeedbackStyle.info,
    this.confirmLabel = 'OK',
    this.cancelLabel,
    this.barrierDismissible = true,
  });
}

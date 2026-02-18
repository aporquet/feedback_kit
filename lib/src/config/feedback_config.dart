import 'package:flutter/widgets.dart';

import '../dialog/dialog_config.dart';
import '../dialog/dialog_request.dart';
import '../snackbar/snackbar_config.dart';
import '../snackbar/snackbar_request.dart';
import '../toast/toast_config.dart';
import '../toast/toast_request.dart';

/// Custom builder for snackbars.
/// Receives the context, request and config. Must display the feedback.
typedef SnackbarBuilder = void Function(
  BuildContext context,
  SnackbarRequest request,
  SnackbarConfig config,
);

/// Custom builder for toasts.
/// Receives the context, request and config. Must display the feedback.
typedef ToastBuilder = void Function(
  BuildContext context,
  ToastRequest request,
  ToastConfig config,
);

/// Custom builder for dialogs.
/// Must return a Future<bool> (confirmed or not).
typedef DialogBuilder = Future<bool> Function(
  BuildContext context,
  DialogRequest request,
  DialogConfig config,
);

/// Global configuration for all feedback types.
///
/// Provides centralized configuration for:
/// - Snackbars via [snackbarConfig]
/// - Toasts via [toastConfig]
/// - Dialogs via [dialogConfig]
///
/// Optionally accepts custom builders to fully replace the default
/// Material-based display:
/// - [snackbarBuilder] for custom snackbar rendering
/// - [toastBuilder] for custom toast rendering
/// - [dialogBuilder] for custom dialog rendering
///
/// Usage with [FeedbackScope]:
/// ```dart
/// FeedbackScope(
///   config: FeedbackConfig(
///     snackbarConfig: SnackbarConfig(
///       backgroundColors: {
///         FeedbackStyle.success: Colors.green,
///       },
///     ),
///     toastConfig: ToastConfig(
///       defaultDuration: Duration(seconds: 3),
///     ),
///     dialogConfig: DialogConfig(
///       borderRadius: 20.0,
///     ),
///   ),
///   child: MaterialApp(...),
/// )
/// ```
class FeedbackConfig {
  /// Snackbar configuration.
  final SnackbarConfig snackbarConfig;

  /// Toast configuration.
  final ToastConfig toastConfig;

  /// Dialog configuration.
  final DialogConfig dialogConfig;

  /// Optional custom builder for snackbars.
  /// When provided, replaces the default Material SnackBar display.
  final SnackbarBuilder? snackbarBuilder;

  /// Optional custom builder for toasts.
  /// When provided, replaces the default overlay-based toast display.
  final ToastBuilder? toastBuilder;

  /// Optional custom builder for dialogs.
  /// When provided, replaces the default AlertDialog display.
  /// Must return a Future<bool> indicating whether confirmed.
  final DialogBuilder? dialogBuilder;

  const FeedbackConfig({
    this.snackbarConfig = const SnackbarConfig(),
    this.toastConfig = const ToastConfig(),
    this.dialogConfig = const DialogConfig(),
    this.snackbarBuilder,
    this.toastBuilder,
    this.dialogBuilder,
  });

  /// Creates a copy with the given values replaced.
  FeedbackConfig copyWith({
    SnackbarConfig? snackbarConfig,
    ToastConfig? toastConfig,
    DialogConfig? dialogConfig,
    SnackbarBuilder? snackbarBuilder,
    ToastBuilder? toastBuilder,
    DialogBuilder? dialogBuilder,
  }) {
    return FeedbackConfig(
      snackbarConfig: snackbarConfig ?? this.snackbarConfig,
      toastConfig: toastConfig ?? this.toastConfig,
      dialogConfig: dialogConfig ?? this.dialogConfig,
      snackbarBuilder: snackbarBuilder ?? this.snackbarBuilder,
      toastBuilder: toastBuilder ?? this.toastBuilder,
      dialogBuilder: dialogBuilder ?? this.dialogBuilder,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is FeedbackConfig &&
        other.snackbarConfig == snackbarConfig &&
        other.toastConfig == toastConfig &&
        other.dialogConfig == dialogConfig &&
        other.snackbarBuilder == snackbarBuilder &&
        other.toastBuilder == toastBuilder &&
        other.dialogBuilder == dialogBuilder;
  }

  @override
  int get hashCode => Object.hash(
        snackbarConfig,
        toastConfig,
        dialogConfig,
        snackbarBuilder,
        toastBuilder,
        dialogBuilder,
      );
}

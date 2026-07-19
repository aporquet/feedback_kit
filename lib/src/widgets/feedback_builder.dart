import 'package:flutter/material.dart';

import '../config/feedback_config.dart';
import '../dialog/i_dialog_presenter.dart';
import '../haptic/haptic_request.dart';
import '../haptic/i_haptic_presenter.dart';
import '../snackbar/i_snackbar_presenter.dart';
import '../snackbar/snackbar_request.dart';
import '../toast/i_toast_presenter.dart';
import '../toast/toast_request.dart';
import 'default_dialog_renderer.dart';
import 'default_haptic_renderer.dart';
import 'default_snackbar_renderer.dart';
import 'default_toast_renderer.dart';
import 'feedback_scope.dart';

/// Widget that automatically handles feedback display.
///
/// Eliminates repetitive boilerplate in each screen for managing feedback.
/// Automatically detects if the ViewModel implements:
/// - [ISnackbarPresenter] for snackbars
/// - [IToastPresenter] for toasts
/// - [IDialogPresenter] for dialogs
/// - [IHapticPresenter] for haptics
///
/// **Before** (15+ lines of boilerplate per screen):
/// ```dart
/// ListenableBuilder(
///   listenable: viewModel,
///   builder: (context, child) {
///     final snackbar = viewModel.pendingSnackbar;
///     if (snackbar != null) {
///       WidgetsBinding.instance.addPostFrameCallback((_) {
///         ScaffoldMessenger.of(context).showSnackBar(...);
///         viewModel.clearSnackbar();
///       });
///     }
///     return _buildContent();
///   },
/// );
/// ```
///
/// **After** (3 lines):
/// ```dart
/// FeedbackBuilder(
///   viewModel: viewModel,
///   builder: (context) => _buildContent(),
/// )
/// ```
///
/// Configuration (colors, duration, icons) is retrieved from
/// [FeedbackScope] or can be overridden via the [config] parameter.
///
/// Custom builders can be provided via [FeedbackConfig] to fully replace
/// the default Material-based display (e.g. for Cupertino or custom UI).
class FeedbackBuilder<T extends ChangeNotifier> extends StatelessWidget {
  /// The ViewModel to listen to.
  ///
  /// If the ViewModel implements [ISnackbarPresenter], snackbars
  /// will be automatically displayed.
  final T viewModel;

  /// Builder for the main content.
  final Widget Function(BuildContext context) builder;

  /// Optional configuration that overrides [FeedbackScope].
  final FeedbackConfig? config;

  const FeedbackBuilder({
    super.key,
    required this.viewModel,
    required this.builder,
    this.config,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        final vm = viewModel;

        if (vm is ISnackbarPresenter) {
          final p = vm as ISnackbarPresenter;
          _playQueued<SnackbarRequest>(
              context, p.pendingSnackbar, _showSnackbar, p.clearSnackbar);
        }

        if (vm is IToastPresenter) {
          final p = vm as IToastPresenter;
          _playQueued<ToastRequest>(
              context, p.pendingToast, _showToast, p.clearToast);
        }

        if (vm is IHapticPresenter) {
          final p = vm as IHapticPresenter;
          _playQueued<HapticRequest>(
              context, p.pendingHaptic, _playHaptic, p.clearHaptic);
        }

        if (vm is IDialogPresenter) {
          _handleDialog(context, vm as IDialogPresenter);
        }

        return builder(context);
      },
    );
  }

  /// Shared post-frame playback for the queue-based feedbacks.
  ///
  /// Resolves the effective config, plays the pending [request] via [play]
  /// after the current frame, then [clear]s it. Snackbar, toast and haptic
  /// all differ only in [play] — the surrounding lifecycle lives here once.
  void _playQueued<R>(
    BuildContext context,
    R? request,
    void Function(BuildContext context, R request, FeedbackConfig config) play,
    VoidCallback clear,
  ) {
    if (request == null) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!context.mounted) return;
      play(context, request, config ?? FeedbackScope.of(context));
      clear();
    });
  }

  void _showSnackbar(
    BuildContext context,
    SnackbarRequest request,
    FeedbackConfig config,
  ) {
    final snackbarConfig = config.snackbarConfig;
    final customBuilder = config.snackbarBuilder;
    if (customBuilder != null) {
      customBuilder(context, request, snackbarConfig);
    } else {
      DefaultSnackbarRenderer.show(context, request, snackbarConfig);
    }
  }

  void _showToast(
    BuildContext context,
    ToastRequest request,
    FeedbackConfig config,
  ) {
    final toastConfig = config.toastConfig;
    final customBuilder = config.toastBuilder;
    if (customBuilder != null) {
      customBuilder(context, request, toastConfig);
    } else {
      DefaultToastRenderer.show(context, request, toastConfig);
    }
  }

  void _playHaptic(
    BuildContext context,
    HapticRequest request,
    FeedbackConfig config,
  ) {
    final hapticConfig = config.hapticConfig;
    final customTrigger = config.hapticTrigger;
    if (customTrigger != null) {
      customTrigger(request, hapticConfig);
    } else {
      DefaultHapticRenderer.trigger(request, hapticConfig);
    }
  }

  void _handleDialog(BuildContext context, IDialogPresenter presenter) {
    final request = presenter.pendingDialog;
    if (request == null) return;

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!context.mounted) return;

      final effectiveConfig = config ?? FeedbackScope.of(context);
      final dialogConfig = effectiveConfig.dialogConfig;

      final customBuilder = effectiveConfig.dialogBuilder;
      if (customBuilder != null) {
        final confirmed = await customBuilder(context, request, dialogConfig);
        presenter.completeDialog(confirmed);
      } else {
        DefaultDialogRenderer.show(context, request, dialogConfig, presenter);
      }
    });
  }
}

import 'package:flutter/material.dart';

import '../config/feedback_config.dart';
import '../dialog/i_dialog_presenter.dart';
import '../snackbar/i_snackbar_presenter.dart';
import '../toast/i_toast_presenter.dart';
import 'default_dialog_renderer.dart';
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
        if (viewModel is ISnackbarPresenter) {
          _handleSnackbar(context, viewModel as ISnackbarPresenter);
        }

        if (viewModel is IToastPresenter) {
          _handleToast(context, viewModel as IToastPresenter);
        }

        if (viewModel is IDialogPresenter) {
          _handleDialog(context, viewModel as IDialogPresenter);
        }

        return builder(context);
      },
    );
  }

  void _handleSnackbar(BuildContext context, ISnackbarPresenter presenter) {
    final request = presenter.pendingSnackbar;
    if (request == null) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!context.mounted) return;

      final effectiveConfig = config ?? FeedbackScope.of(context);
      final snackbarConfig = effectiveConfig.snackbarConfig;

      final customBuilder = effectiveConfig.snackbarBuilder;
      if (customBuilder != null) {
        customBuilder(context, request, snackbarConfig);
      } else {
        DefaultSnackbarRenderer.show(context, request, snackbarConfig);
      }

      presenter.clearSnackbar();
    });
  }

  void _handleToast(BuildContext context, IToastPresenter presenter) {
    final request = presenter.pendingToast;
    if (request == null) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!context.mounted) return;

      final effectiveConfig = config ?? FeedbackScope.of(context);
      final toastConfig = effectiveConfig.toastConfig;

      final customBuilder = effectiveConfig.toastBuilder;
      if (customBuilder != null) {
        customBuilder(context, request, toastConfig);
      } else {
        DefaultToastRenderer.show(context, request, toastConfig);
      }

      presenter.clearToast();
    });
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

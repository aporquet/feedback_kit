import 'package:flutter/material.dart';

import '../dialog/dialog_config.dart';
import '../dialog/dialog_request.dart';
import '../dialog/i_dialog_presenter.dart';
import '../types/feedback_style.dart';

/// Default Material-based dialog renderer.
///
/// Used by [FeedbackBuilder] when no custom [DialogBuilder] is provided.
class DefaultDialogRenderer {
  const DefaultDialogRenderer._();

  /// Displays a dialog using [showDialog] and completes the presenter.
  static Future<void> show(
    BuildContext context,
    DialogRequest request,
    DialogConfig config,
    IDialogPresenter presenter,
  ) async {
    final colorScheme = Theme.of(context).colorScheme;
    final icon = config.getIcon(request.style);
    final iconColor = _getIconColor(context, request.style, config);

    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: request.barrierDismissible,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: _getBackgroundColor(request.style, config),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(config.borderRadius),
        ),
        titlePadding: config.titlePadding,
        contentPadding: config.contentPadding,
        actionsPadding: config.actionsPadding,
        title: Row(
          children: [
            if (icon != null) ...[
              Icon(icon, color: iconColor, size: 24),
              const SizedBox(width: 12),
            ],
            Expanded(child: Text(request.title)),
          ],
        ),
        content: request.content ??
            (request.message != null ? Text(request.message!) : null),
        actions: [
          if (request.cancelLabel != null)
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(request.cancelLabel!),
            ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: TextButton.styleFrom(
              foregroundColor: request.style == FeedbackStyle.error
                  ? colorScheme.error
                  : null,
            ),
            child: Text(request.confirmLabel),
          ),
        ],
      ),
    );

    presenter.completeDialog(confirmed ?? false);
  }

  /// Background color for [style], or null to keep the theme's default
  /// dialog surface. Only overrides when [DialogConfig.backgroundColors]
  /// maps the style — so unconfigured dialogs are visually unchanged.
  static Color? _getBackgroundColor(FeedbackStyle style, DialogConfig config) {
    final configColors = config.backgroundColors;
    if (configColors != null && configColors.containsKey(style)) {
      return configColors[style];
    }
    return null;
  }

  static Color _getIconColor(
    BuildContext context,
    FeedbackStyle style,
    DialogConfig config,
  ) {
    final configColors = config.textColors;
    if (configColors != null && configColors.containsKey(style)) {
      return configColors[style]!;
    }

    final colorScheme = Theme.of(context).colorScheme;
    return switch (style) {
      FeedbackStyle.error => colorScheme.error,
      FeedbackStyle.success => colorScheme.tertiary,
      FeedbackStyle.warning => colorScheme.error,
      FeedbackStyle.info => colorScheme.primary,
    };
  }
}

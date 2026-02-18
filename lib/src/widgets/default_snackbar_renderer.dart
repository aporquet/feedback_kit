import 'package:flutter/material.dart';

import '../snackbar/snackbar_config.dart';
import '../snackbar/snackbar_request.dart';
import '../types/feedback_style.dart';

/// Default Material-based snackbar renderer.
///
/// Used by [FeedbackBuilder] when no custom [SnackbarBuilder] is provided.
class DefaultSnackbarRenderer {
  const DefaultSnackbarRenderer._();

  /// Displays a snackbar using [ScaffoldMessenger].
  static void show(
    BuildContext context,
    SnackbarRequest request,
    SnackbarConfig config,
  ) {
    final icon = config.getIcon(request.style);
    final backgroundColor = _getBackgroundColor(context, request.style, config);
    final textColor = _getTextColor(context, request.style, config);

    final content = Row(
      children: [
        if (icon != null) ...[
          Icon(icon, color: textColor, size: 20),
          const SizedBox(width: 12),
        ],
        Expanded(
          child: Text(
            request.message,
            style: TextStyle(color: textColor),
          ),
        ),
      ],
    );

    SnackBarAction? action;
    final actionLabel = request.actionLabel;
    if (actionLabel != null && request.onAction != null) {
      action = SnackBarAction(
        label: actionLabel,
        textColor: textColor,
        onPressed: request.onAction!,
      );
    }

    final effectiveBehavior = request.behavior ?? config.behavior;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: content,
        backgroundColor: backgroundColor,
        duration: request.duration ?? config.defaultDuration,
        behavior: effectiveBehavior,
        margin: effectiveBehavior == SnackBarBehavior.floating
            ? config.margin
            : null,
        elevation: config.elevation,
        shape: config.shape,
        action: action,
      ),
    );
  }

  static Color _getBackgroundColor(
    BuildContext context,
    FeedbackStyle style,
    SnackbarConfig config,
  ) {
    final configColors = config.backgroundColors;
    if (configColors != null && configColors.containsKey(style)) {
      return configColors[style]!;
    }

    final colorScheme = Theme.of(context).colorScheme;
    return switch (style) {
      FeedbackStyle.error => colorScheme.error,
      FeedbackStyle.success => colorScheme.tertiary,
      FeedbackStyle.warning => colorScheme.errorContainer,
      FeedbackStyle.info => colorScheme.primary,
    };
  }

  static Color _getTextColor(
    BuildContext context,
    FeedbackStyle style,
    SnackbarConfig config,
  ) {
    final configColors = config.textColors;
    if (configColors != null && configColors.containsKey(style)) {
      return configColors[style]!;
    }

    final colorScheme = Theme.of(context).colorScheme;
    return switch (style) {
      FeedbackStyle.error => colorScheme.onError,
      FeedbackStyle.success => colorScheme.onTertiary,
      FeedbackStyle.warning => colorScheme.onErrorContainer,
      FeedbackStyle.info => colorScheme.onPrimary,
    };
  }
}

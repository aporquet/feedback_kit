import 'package:flutter/widgets.dart';

import '../config/feedback_config.dart';

/// InheritedWidget that provides [FeedbackConfig] to descendant widgets.
///
/// Place at the top of the widget tree (typically around MaterialApp)
/// to configure feedback theming throughout the application.
///
/// Usage:
/// ```dart
/// FeedbackScope(
///   config: FeedbackConfig(
///     snackbarConfig: SnackbarConfig(
///       backgroundColors: {
///         FeedbackStyle.success: AppTheme.successColor,
///         FeedbackStyle.error: AppTheme.errorColor,
///       },
///       defaultDuration: Duration(seconds: 3),
///     ),
///   ),
///   child: MaterialApp(...),
/// )
/// ```
///
/// Descendant [FeedbackBuilder] widgets will automatically use this config.
class FeedbackScope extends InheritedWidget {
  /// The feedback configuration to propagate.
  final FeedbackConfig config;

  const FeedbackScope({
    super.key,
    required this.config,
    required super.child,
  });

  /// Retrieves the [FeedbackConfig] from the context.
  ///
  /// Returns the default config if no [FeedbackScope] is found.
  static FeedbackConfig of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<FeedbackScope>();
    return scope?.config ?? const FeedbackConfig();
  }

  /// Retrieves the [FeedbackConfig] from the context, or null if not found.
  static FeedbackConfig? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<FeedbackScope>()?.config;
  }

  @override
  bool updateShouldNotify(FeedbackScope oldWidget) {
    return config != oldWidget.config;
  }
}

import 'package:flutter/material.dart';

import '../types/feedback_style.dart';
import '../types/map_hash.dart';

/// Configuration for snackbar display.
///
/// Allows customizing:
/// - Background colors per style (optional, falls back to Theme)
/// - Text colors per style (optional, falls back to Theme)
/// - Icons per style
/// - Default duration
/// - Behavior (floating/fixed)
/// - Margins and elevation
///
/// If colors are not defined, [FeedbackBuilder] will automatically
/// use `Theme.of(context).colorScheme` colors.
@immutable
class SnackbarConfig {
  /// Background colors per [FeedbackStyle].
  /// If null, uses Theme colors (colorScheme).
  final Map<FeedbackStyle, Color>? backgroundColors;

  /// Text colors per [FeedbackStyle].
  /// If null, uses Theme colors (colorScheme.onXxx).
  final Map<FeedbackStyle, Color>? textColors;

  /// Icons per [FeedbackStyle].
  final Map<FeedbackStyle, IconData> icons;

  /// Default display duration.
  final Duration defaultDuration;

  /// Snackbar behavior (floating or fixed).
  final SnackBarBehavior behavior;

  /// Margins around the snackbar (for behavior = floating).
  final EdgeInsets margin;

  /// Snackbar elevation.
  final double? elevation;

  /// Snackbar shape.
  final ShapeBorder? shape;

  /// Whether to show an icon based on the style.
  final bool showIcon;

  const SnackbarConfig({
    this.backgroundColors,
    this.textColors,
    this.icons = const {
      FeedbackStyle.info: Icons.info_outline,
      FeedbackStyle.warning: Icons.warning_amber_outlined,
      FeedbackStyle.error: Icons.error_outline,
      FeedbackStyle.success: Icons.check_circle_outline,
    },
    this.defaultDuration = const Duration(seconds: 4),
    this.behavior = SnackBarBehavior.floating,
    this.margin = const EdgeInsets.all(8),
    this.elevation,
    this.shape,
    this.showIcon = true,
  });

  /// Returns the icon for the given [style].
  /// Returns null if [showIcon] is false.
  IconData? getIcon(FeedbackStyle style) {
    if (!showIcon) return null;
    return icons[style];
  }

  /// Creates a copy with the given values replaced.
  SnackbarConfig copyWith({
    Map<FeedbackStyle, Color>? backgroundColors,
    Map<FeedbackStyle, Color>? textColors,
    Map<FeedbackStyle, IconData>? icons,
    Duration? defaultDuration,
    SnackBarBehavior? behavior,
    EdgeInsets? margin,
    double? elevation,
    ShapeBorder? shape,
    bool? showIcon,
  }) {
    return SnackbarConfig(
      backgroundColors: backgroundColors ?? this.backgroundColors,
      textColors: textColors ?? this.textColors,
      icons: icons ?? this.icons,
      defaultDuration: defaultDuration ?? this.defaultDuration,
      behavior: behavior ?? this.behavior,
      margin: margin ?? this.margin,
      elevation: elevation ?? this.elevation,
      shape: shape ?? this.shape,
      showIcon: showIcon ?? this.showIcon,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SnackbarConfig &&
        mapEquals(other.backgroundColors, backgroundColors) &&
        mapEquals(other.textColors, textColors) &&
        mapEquals(other.icons, icons) &&
        other.defaultDuration == defaultDuration &&
        other.behavior == behavior &&
        other.margin == margin &&
        other.elevation == elevation &&
        other.shape == shape &&
        other.showIcon == showIcon;
  }

  @override
  int get hashCode {
    return Object.hash(
      mapContentHash(backgroundColors),
      mapContentHash(textColors),
      mapContentHash(icons),
      defaultDuration,
      behavior,
      margin,
      elevation,
      shape,
      showIcon,
    );
  }
}

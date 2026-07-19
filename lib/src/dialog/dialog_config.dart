import 'package:flutter/material.dart';

import '../types/feedback_style.dart';
import '../types/map_hash.dart';

/// Configuration for dialog display.
///
/// Dialogs automatically use Theme colors by default.
/// This config allows customizing appearance and icons.
@immutable
class DialogConfig {
  /// Dialog border radius.
  final double borderRadius;

  /// Title padding.
  final EdgeInsets titlePadding;

  /// Content padding.
  final EdgeInsets contentPadding;

  /// Actions (buttons) padding.
  final EdgeInsets actionsPadding;

  /// Whether to show an icon based on the style.
  final bool showIcon;

  /// Icons per [FeedbackStyle].
  final Map<FeedbackStyle, IconData> icons;

  /// Background colors per [FeedbackStyle].
  /// If null, uses default dialog background from Theme.
  final Map<FeedbackStyle, Color>? backgroundColors;

  /// Icon/accent colors per [FeedbackStyle].
  /// If null, uses Theme colors (colorScheme).
  final Map<FeedbackStyle, Color>? textColors;

  const DialogConfig({
    this.borderRadius = 16.0,
    this.titlePadding = const EdgeInsets.fromLTRB(24, 24, 24, 8),
    this.contentPadding = const EdgeInsets.fromLTRB(24, 12, 24, 16),
    this.actionsPadding = const EdgeInsets.fromLTRB(16, 0, 16, 16),
    this.showIcon = true,
    this.icons = const {
      FeedbackStyle.info: Icons.info_outline,
      FeedbackStyle.warning: Icons.warning_amber_outlined,
      FeedbackStyle.error: Icons.error_outline,
      FeedbackStyle.success: Icons.check_circle_outline,
    },
    this.backgroundColors,
    this.textColors,
  });

  /// Returns the icon for the given [style].
  /// Returns null if [showIcon] is false.
  IconData? getIcon(FeedbackStyle style) {
    if (!showIcon) return null;
    return icons[style];
  }

  DialogConfig copyWith({
    double? borderRadius,
    EdgeInsets? titlePadding,
    EdgeInsets? contentPadding,
    EdgeInsets? actionsPadding,
    bool? showIcon,
    Map<FeedbackStyle, IconData>? icons,
    Map<FeedbackStyle, Color>? backgroundColors,
    Map<FeedbackStyle, Color>? textColors,
  }) {
    return DialogConfig(
      borderRadius: borderRadius ?? this.borderRadius,
      titlePadding: titlePadding ?? this.titlePadding,
      contentPadding: contentPadding ?? this.contentPadding,
      actionsPadding: actionsPadding ?? this.actionsPadding,
      showIcon: showIcon ?? this.showIcon,
      icons: icons ?? this.icons,
      backgroundColors: backgroundColors ?? this.backgroundColors,
      textColors: textColors ?? this.textColors,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is DialogConfig &&
        other.borderRadius == borderRadius &&
        other.titlePadding == titlePadding &&
        other.contentPadding == contentPadding &&
        other.actionsPadding == actionsPadding &&
        other.showIcon == showIcon &&
        mapEquals(other.icons, icons) &&
        mapEquals(other.backgroundColors, backgroundColors) &&
        mapEquals(other.textColors, textColors);
  }

  @override
  int get hashCode => Object.hash(
        borderRadius,
        titlePadding,
        contentPadding,
        actionsPadding,
        showIcon,
        mapContentHash(icons),
        mapContentHash(backgroundColors),
        mapContentHash(textColors),
      );
}

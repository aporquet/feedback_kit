import 'package:flutter/material.dart';

import '../types/feedback_style.dart';
import '../types/map_hash.dart';
import 'toast_request.dart';

/// Configuration for toast display.
///
/// Toasts automatically use Theme colors by default.
/// This config allows customizing duration, position and appearance.
@immutable
class ToastConfig {
  /// Default display duration.
  final Duration defaultDuration;

  /// Default display position.
  final ToastPosition defaultPosition;

  /// Toast border radius.
  final double borderRadius;

  /// Toast internal padding.
  final EdgeInsets padding;

  /// Toast external margin.
  final EdgeInsets margin;

  /// Toast background opacity (0.0 - 1.0).
  final double backgroundOpacity;

  /// Background colors per [FeedbackStyle].
  /// If null, uses Theme colors (colorScheme).
  final Map<FeedbackStyle, Color>? backgroundColors;

  /// Text colors per [FeedbackStyle].
  /// If null, uses Theme colors (colorScheme.onXxx).
  final Map<FeedbackStyle, Color>? textColors;

  const ToastConfig({
    this.defaultDuration = const Duration(seconds: 2),
    this.defaultPosition = ToastPosition.bottom,
    this.borderRadius = 8.0,
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
    this.margin = const EdgeInsets.all(16),
    this.backgroundOpacity = 0.9,
    this.backgroundColors,
    this.textColors,
  });

  ToastConfig copyWith({
    Duration? defaultDuration,
    ToastPosition? defaultPosition,
    double? borderRadius,
    EdgeInsets? padding,
    EdgeInsets? margin,
    double? backgroundOpacity,
    Map<FeedbackStyle, Color>? backgroundColors,
    Map<FeedbackStyle, Color>? textColors,
  }) {
    return ToastConfig(
      defaultDuration: defaultDuration ?? this.defaultDuration,
      defaultPosition: defaultPosition ?? this.defaultPosition,
      borderRadius: borderRadius ?? this.borderRadius,
      padding: padding ?? this.padding,
      margin: margin ?? this.margin,
      backgroundOpacity: backgroundOpacity ?? this.backgroundOpacity,
      backgroundColors: backgroundColors ?? this.backgroundColors,
      textColors: textColors ?? this.textColors,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ToastConfig &&
        other.defaultDuration == defaultDuration &&
        other.defaultPosition == defaultPosition &&
        other.borderRadius == borderRadius &&
        other.padding == padding &&
        other.margin == margin &&
        other.backgroundOpacity == backgroundOpacity &&
        mapEquals(other.backgroundColors, backgroundColors) &&
        mapEquals(other.textColors, textColors);
  }

  @override
  int get hashCode => Object.hash(
        defaultDuration,
        defaultPosition,
        borderRadius,
        padding,
        margin,
        backgroundOpacity,
        mapContentHash(backgroundColors),
        mapContentHash(textColors),
      );
}

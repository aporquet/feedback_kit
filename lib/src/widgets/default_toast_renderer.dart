import 'package:flutter/material.dart';

import '../toast/toast_config.dart';
import '../toast/toast_request.dart';
import '../types/feedback_style.dart';

/// Default overlay-based toast renderer.
///
/// Used by [FeedbackBuilder] when no custom [ToastBuilder] is provided.
class DefaultToastRenderer {
  const DefaultToastRenderer._();

  /// Displays a toast as an animated overlay.
  static void show(
    BuildContext context,
    ToastRequest request,
    ToastConfig config,
  ) {
    final backgroundColor = _getBackgroundColor(context, request.style, config);
    final textColor = _getTextColor(context, request.style, config);

    final overlay = Overlay.of(context);
    final duration = request.duration ?? config.defaultDuration;

    OverlayEntry? overlayEntry;
    overlayEntry = OverlayEntry(
      builder: (context) => _ToastOverlay(
        message: request.message,
        backgroundColor: backgroundColor,
        textColor: textColor,
        position: request.position,
        borderRadius: config.borderRadius,
        padding: config.padding,
        margin: config.margin,
        backgroundOpacity: config.backgroundOpacity,
        duration: duration,
        onDismiss: () => overlayEntry?.remove(),
      ),
    );

    overlay.insert(overlayEntry);
  }

  static Color _getBackgroundColor(
    BuildContext context,
    FeedbackStyle style,
    ToastConfig config,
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
      FeedbackStyle.info => colorScheme.inverseSurface,
    };
  }

  static Color _getTextColor(
    BuildContext context,
    FeedbackStyle style,
    ToastConfig config,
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
      FeedbackStyle.info => colorScheme.onInverseSurface,
    };
  }
}

/// Internal widget to display a toast as an overlay.
class _ToastOverlay extends StatefulWidget {
  final String message;
  final Color backgroundColor;
  final Color textColor;
  final ToastPosition position;
  final double borderRadius;
  final EdgeInsets padding;
  final EdgeInsets margin;
  final double backgroundOpacity;
  final Duration duration;
  final VoidCallback onDismiss;

  const _ToastOverlay({
    required this.message,
    required this.backgroundColor,
    required this.textColor,
    required this.position,
    required this.borderRadius,
    required this.padding,
    required this.margin,
    required this.backgroundOpacity,
    required this.duration,
    required this.onDismiss,
  });

  @override
  State<_ToastOverlay> createState() => _ToastOverlayState();
}

class _ToastOverlayState extends State<_ToastOverlay>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;
  Animation<double>? _fadeAnimation;

  @override
  void initState() {
    super.initState();
    final controller = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _controller = controller;
    _fadeAnimation = CurvedAnimation(
      parent: controller,
      curve: Curves.easeInOut,
    );

    controller.forward();

    Future.delayed(widget.duration, () {
      if (mounted) {
        controller.reverse().then((_) {
          if (mounted) {
            widget.onDismiss();
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fadeAnimation = _fadeAnimation;
    if (fadeAnimation == null) return const SizedBox.shrink();

    return Positioned(
      left: 0,
      right: 0,
      child: SafeArea(
        child: Align(
          alignment: _getAlignment(),
          child: FadeTransition(
            opacity: fadeAnimation,
            child: Padding(
              padding: widget.margin,
              child: Material(
                color: Colors.transparent,
                child: Container(
                  padding: widget.padding,
                  decoration: BoxDecoration(
                    color: widget.backgroundColor
                        .withValues(alpha: widget.backgroundOpacity),
                    borderRadius: BorderRadius.circular(widget.borderRadius),
                  ),
                  child: Text(
                    widget.message,
                    style: TextStyle(
                      color: widget.textColor,
                      fontSize: 14,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Alignment _getAlignment() {
    return switch (widget.position) {
      ToastPosition.top => Alignment.topCenter,
      ToastPosition.center => Alignment.center,
      ToastPosition.bottom => Alignment.bottomCenter,
    };
  }
}

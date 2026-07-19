import 'package:feedback_kit/feedback_kit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// These tests guard the switch from reference-based to content-based map
/// equality (`mapEquals`) in the config classes.
///
/// Each pair below builds its maps at runtime (not `const`), so the two maps
/// are distinct instances with identical content. Reference equality — the
/// previous behavior — would report them as different; content equality
/// reports them equal, and `hashCode` must agree.
void main() {
  // Runtime-built (non-const) maps: distinct instances, same content.
  Map<FeedbackStyle, Color> colors() => {
        FeedbackStyle.success: Colors.green,
        FeedbackStyle.error: Colors.red,
      };

  group('SnackbarConfig content equality', () {
    test('equal content → equal and same hashCode', () {
      final a = SnackbarConfig(backgroundColors: colors());
      final b = SnackbarConfig(backgroundColors: colors());

      expect(a, equals(b));
      expect(a.hashCode, b.hashCode);
    });

    test('different content → not equal', () {
      final a = SnackbarConfig(backgroundColors: colors());
      const b = SnackbarConfig(
        backgroundColors: {FeedbackStyle.success: Colors.blue},
      );

      expect(a, isNot(equals(b)));
    });
  });

  group('ToastConfig content equality', () {
    test('equal content → equal and same hashCode', () {
      final a = ToastConfig(backgroundColors: colors());
      final b = ToastConfig(backgroundColors: colors());

      expect(a, equals(b));
      expect(a.hashCode, b.hashCode);
    });
  });

  group('DialogConfig content equality', () {
    test('equal content → equal and same hashCode', () {
      final a = DialogConfig(backgroundColors: colors());
      final b = DialogConfig(backgroundColors: colors());

      expect(a, equals(b));
      expect(a.hashCode, b.hashCode);
    });
  });

  group('HapticConfig content equality', () {
    Map<FeedbackStyle, HapticImpact> impacts() => {
          FeedbackStyle.success: HapticImpact.medium,
          FeedbackStyle.error: HapticImpact.heavy,
        };

    test('equal content → equal and same hashCode', () {
      final a = HapticConfig(impacts: impacts());
      final b = HapticConfig(impacts: impacts());

      expect(a, equals(b));
      expect(a.hashCode, b.hashCode);
    });

    test('enabled flag differentiates', () {
      final a = HapticConfig(impacts: impacts());
      final b = HapticConfig(impacts: impacts(), enabled: false);

      expect(a, isNot(equals(b)));
    });
  });

  group('FeedbackConfig content equality', () {
    test('nested config maps compared by content', () {
      final a = FeedbackConfig(
        snackbarConfig: SnackbarConfig(backgroundColors: colors()),
      );
      final b = FeedbackConfig(
        snackbarConfig: SnackbarConfig(backgroundColors: colors()),
      );

      expect(a, equals(b));
      expect(a.hashCode, b.hashCode);
    });
  });
}

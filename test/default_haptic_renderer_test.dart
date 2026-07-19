import 'package:feedback_kit/feedback_kit.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Haptic rendering through FeedbackBuilder', () {
    late List<MethodCall> platformCalls;

    setUp(() {
      platformCalls = [];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, (call) async {
        platformCalls.add(call);
        return null;
      });
    });

    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, null);
    });

    // Arguments passed to the 'HapticFeedback.vibrate' platform method.
    List<Object?> hapticArgs() => platformCalls
        .where((c) => c.method == 'HapticFeedback.vibrate')
        .map((c) => c.arguments)
        .toList();

    testWidgets('success haptic triggers a medium impact', (tester) async {
      final viewModel = _TestViewModel();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: FeedbackBuilder(
              viewModel: viewModel,
              builder: (_) => const Text('Content'),
            ),
          ),
        ),
      );

      viewModel.presentHaptic(style: FeedbackStyle.success);
      await tester.pumpAndSettle();

      expect(hapticArgs(), contains('HapticFeedbackType.mediumImpact'));
      expect(viewModel.pendingHaptic, isNull); // cleared after playing
    });

    testWidgets('error haptic triggers a heavy impact', (tester) async {
      final viewModel = _TestViewModel();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: FeedbackBuilder(
              viewModel: viewModel,
              builder: (_) => const Text('Content'),
            ),
          ),
        ),
      );

      viewModel.presentHaptic(style: FeedbackStyle.error);
      await tester.pumpAndSettle();

      expect(hapticArgs(), contains('HapticFeedbackType.heavyImpact'));
    });

    testWidgets('disabled config plays no haptic', (tester) async {
      final viewModel = _TestViewModel();

      await tester.pumpWidget(
        MaterialApp(
          home: FeedbackScope(
            config: const FeedbackConfig(
              hapticConfig: HapticConfig(enabled: false),
            ),
            child: Scaffold(
              body: FeedbackBuilder(
                viewModel: viewModel,
                builder: (_) => const Text('Content'),
              ),
            ),
          ),
        ),
      );

      viewModel.presentHaptic(style: FeedbackStyle.success);
      await tester.pumpAndSettle();

      expect(hapticArgs(), isEmpty);
      expect(viewModel.pendingHaptic, isNull); // still cleared
    });
  });
}

class _TestViewModel extends ChangeNotifier with HapticPresenterMixin {}

import 'package:feedback_kit/feedback_kit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ToastPresenterMixin', () {
    test('presentToast sets pending toast and notifies', () {
      final viewModel = _TestViewModel();
      var notified = false;
      viewModel.addListener(() => notified = true);

      viewModel.presentToast('Test message');

      expect(viewModel.pendingToast, isNotNull);
      expect(viewModel.pendingToast?.message, 'Test message');
      expect(viewModel.pendingToast?.style, FeedbackStyle.info);
      expect(viewModel.hasToastToShow, isTrue);
      expect(notified, isTrue);
    });

    test('presentToast with custom style', () {
      final viewModel = _TestViewModel();

      viewModel.presentToast('Warning', style: FeedbackStyle.warning);

      expect(viewModel.pendingToast?.style, FeedbackStyle.warning);
    });

    test('presentToast with custom position', () {
      final viewModel = _TestViewModel();

      viewModel.presentToast('Top toast', position: ToastPosition.top);

      expect(viewModel.pendingToast?.position, ToastPosition.top);
    });

    test('presentToastRequest sets pending toast', () {
      final viewModel = _TestViewModel();

      viewModel.presentToastRequest(const ToastRequest(
        message: 'Custom request',
        style: FeedbackStyle.success,
        position: ToastPosition.center,
      ));

      expect(viewModel.pendingToast?.message, 'Custom request');
      expect(viewModel.pendingToast?.style, FeedbackStyle.success);
      expect(viewModel.pendingToast?.position, ToastPosition.center);
    });

    test('clearToast does not notify when queue becomes empty', () {
      final viewModel = _TestViewModel();
      viewModel.presentToast('Test');

      var notified = false;
      viewModel.addListener(() => notified = true);

      viewModel.clearToast();

      expect(viewModel.pendingToast, isNull);
      expect(viewModel.hasToastToShow, isFalse);
      expect(notified, isFalse);
    });

    test('hasToastToShow returns correct value', () {
      final viewModel = _TestViewModel();

      expect(viewModel.hasToastToShow, isFalse);

      viewModel.presentToast('Test');
      expect(viewModel.hasToastToShow, isTrue);

      viewModel.clearToast();
      expect(viewModel.hasToastToShow, isFalse);
    });

    test('multiple presentToast calls queue up', () {
      final viewModel = _TestViewModel();
      viewModel.presentToast('First');
      viewModel.presentToast('Second');

      expect(viewModel.pendingToast!.message, 'First');
    });

    test('clearToast exposes next item in queue', () {
      final viewModel = _TestViewModel();
      viewModel.presentToast('First');
      viewModel.presentToast('Second');

      viewModel.clearToast();

      expect(viewModel.pendingToast!.message, 'Second');
    });

    test('clearToast notifies listeners when queue is not empty', () {
      final viewModel = _TestViewModel();
      viewModel.presentToast('First');
      viewModel.presentToast('Second');

      var notified = false;
      viewModel.addListener(() => notified = true);

      viewModel.clearToast();

      expect(notified, isTrue);
    });

    test('queue empties completely after clearing all items', () {
      final viewModel = _TestViewModel();
      viewModel.presentToast('First');
      viewModel.presentToast('Second');

      viewModel.clearToast();
      viewModel.clearToast();

      expect(viewModel.pendingToast, isNull);
      expect(viewModel.hasToastToShow, isFalse);
    });

    test('clearToast on empty queue is a no-op', () {
      final viewModel = _TestViewModel();
      var notified = false;
      viewModel.addListener(() => notified = true);

      viewModel.clearToast();

      expect(notified, isFalse);
      expect(viewModel.pendingToast, isNull);
    });
  });

  group('ToastRequest', () {
    test('default values', () {
      const request = ToastRequest(message: 'Test');

      expect(request.message, 'Test');
      expect(request.style, FeedbackStyle.info);
      expect(request.duration, isNull);
      expect(request.position, ToastPosition.bottom);
    });

    test('custom values', () {
      const request = ToastRequest(
        message: 'Custom',
        style: FeedbackStyle.error,
        duration: Duration(seconds: 5),
        position: ToastPosition.top,
      );

      expect(request.message, 'Custom');
      expect(request.style, FeedbackStyle.error);
      expect(request.duration, const Duration(seconds: 5));
      expect(request.position, ToastPosition.top);
    });
  });

  group('ToastConfig', () {
    test('default values', () {
      const config = ToastConfig();

      expect(config.defaultDuration, const Duration(seconds: 2));
      expect(config.defaultPosition, ToastPosition.bottom);
      expect(config.borderRadius, 8.0);
      expect(config.backgroundOpacity, 0.9);
      expect(config.backgroundColors, isNull);
      expect(config.textColors, isNull);
    });

    test('copyWith', () {
      const config = ToastConfig();
      final modified = config.copyWith(
        defaultDuration: const Duration(seconds: 5),
        borderRadius: 16.0,
      );

      expect(modified.defaultDuration, const Duration(seconds: 5));
      expect(modified.borderRadius, 16.0);
      expect(modified.defaultPosition, ToastPosition.bottom);
    });

    test('copyWith backgroundColors and textColors', () {
      const config = ToastConfig();
      final modified = config.copyWith(
        backgroundColors: {FeedbackStyle.error: Colors.red},
        textColors: {FeedbackStyle.error: Colors.white},
      );

      expect(modified.backgroundColors, {FeedbackStyle.error: Colors.red});
      expect(modified.textColors, {FeedbackStyle.error: Colors.white});
    });

    test('equality includes backgroundColors and textColors', () {
      const config1 = ToastConfig();
      const config2 = ToastConfig();
      const config3 = ToastConfig(
        backgroundColors: {FeedbackStyle.error: Colors.red},
      );

      expect(config1, equals(config2));
      expect(config1, isNot(equals(config3)));
    });
  });

  group('FeedbackBuilder with Toast', () {
    testWidgets('detects IToastPresenter and shows toast', (tester) async {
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

      expect(find.text('Content'), findsOneWidget);

      viewModel.presentToastRequest(const ToastRequest(
        message: 'Toast message',
        duration: Duration(milliseconds: 100),
      ));
      await tester.pump();
      await tester.pump();

      expect(find.text('Toast message'), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
    });

    testWidgets('toast disappears after duration', (tester) async {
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

      viewModel.presentToastRequest(const ToastRequest(
        message: 'Short toast',
        duration: Duration(milliseconds: 100),
      ));
      await tester.pump();
      await tester.pump();

      expect(find.text('Short toast'), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();

      expect(find.text('Short toast'), findsNothing);
    });

    testWidgets('two queued toasts are both rendered via queue',
        (tester) async {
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

      // Present two toasts rapidly
      viewModel.presentToastRequest(const ToastRequest(
        message: 'First',
        duration: Duration(milliseconds: 100),
      ));
      viewModel.presentToastRequest(const ToastRequest(
        message: 'Second',
        duration: Duration(milliseconds: 100),
      ));
      // Multiple pump cycles needed: each toast goes through
      // build → postFrameCallback → show overlay → clearToast → notify.
      await tester.pump();
      await tester.pump();
      await tester.pump();

      // Both toasts rendered as overlays (stacked)
      expect(find.text('First'), findsOneWidget);
      expect(find.text('Second'), findsOneWidget);

      // Queue is fully drained
      expect(viewModel.pendingToast, isNull);

      // Clean up overlays
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
    });

    testWidgets('clears toast after showing', (tester) async {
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

      viewModel.presentToastRequest(const ToastRequest(
        message: 'Test',
        duration: Duration(milliseconds: 100),
      ));
      await tester.pump();
      await tester.pump();

      expect(viewModel.pendingToast, isNull);

      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
    });
  });
}

class _TestViewModel extends ChangeNotifier with ToastPresenterMixin {}

import 'package:feedback_kit/feedback_kit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('HapticPresenterMixin', () {
    late _TestViewModel viewModel;

    setUp(() {
      viewModel = _TestViewModel();
    });

    test('presentHaptic queues a request with the given style', () {
      viewModel.presentHaptic(style: FeedbackStyle.success);

      expect(viewModel.pendingHaptic!.style, FeedbackStyle.success);
      expect(viewModel.hasHapticToShow, isTrue);
    });

    test('presentHaptic defaults to info style', () {
      viewModel.presentHaptic();

      expect(viewModel.pendingHaptic!.style, FeedbackStyle.info);
    });

    test('multiple presentHaptic calls queue up', () {
      viewModel.presentHaptic(style: FeedbackStyle.success);
      viewModel.presentHaptic(style: FeedbackStyle.error);

      expect(viewModel.pendingHaptic!.style, FeedbackStyle.success);
    });

    test('clearHaptic exposes next item in queue', () {
      viewModel.presentHaptic(style: FeedbackStyle.success);
      viewModel.presentHaptic(style: FeedbackStyle.error);

      viewModel.clearHaptic();

      expect(viewModel.pendingHaptic!.style, FeedbackStyle.error);
    });

    test('clearHaptic notifies listeners when queue is not empty', () {
      viewModel.presentHaptic(style: FeedbackStyle.success);
      viewModel.presentHaptic(style: FeedbackStyle.error);

      var notified = false;
      viewModel.addListener(() => notified = true);

      viewModel.clearHaptic();

      expect(notified, isTrue);
    });

    test('clearHaptic does NOT notify when queue becomes empty', () {
      viewModel.presentHaptic(style: FeedbackStyle.success);

      var notified = false;
      viewModel.addListener(() => notified = true);

      viewModel.clearHaptic();

      expect(notified, isFalse);
    });

    test('queue empties completely after clearing all items', () {
      viewModel.presentHaptic(style: FeedbackStyle.success);
      viewModel.presentHaptic(style: FeedbackStyle.error);

      viewModel.clearHaptic();
      viewModel.clearHaptic();

      expect(viewModel.pendingHaptic, isNull);
      expect(viewModel.hasHapticToShow, isFalse);
    });

    test('clearHaptic on empty queue is a no-op', () {
      var notified = false;
      viewModel.addListener(() => notified = true);

      viewModel.clearHaptic();

      expect(notified, isFalse);
      expect(viewModel.pendingHaptic, isNull);
    });
  });
}

class _TestViewModel extends ChangeNotifier with HapticPresenterMixin {}

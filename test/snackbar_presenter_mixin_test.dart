import 'package:feedback_kit/feedback_kit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('SnackbarPresenterMixin', () {
    late _TestViewModel viewModel;

    setUp(() {
      viewModel = _TestViewModel();
    });

    test('clearSnackbar does NOT notify listeners when queue becomes empty',
        () {
      viewModel.presentSnackbar('Test');

      var notified = false;
      viewModel.addListener(() => notified = true);

      viewModel.clearSnackbar();

      expect(notified, isFalse);
    });

    test('multiple presentSnackbar calls queue up', () {
      viewModel.presentSnackbar('First');
      viewModel.presentSnackbar('Second');

      expect(viewModel.pendingSnackbar!.message, 'First');
    });

    test('clearSnackbar exposes next item in queue', () {
      viewModel.presentSnackbar('First');
      viewModel.presentSnackbar('Second');

      viewModel.clearSnackbar();

      expect(viewModel.pendingSnackbar!.message, 'Second');
    });

    test('clearSnackbar notifies listeners when queue is not empty', () {
      viewModel.presentSnackbar('First');
      viewModel.presentSnackbar('Second');

      var notified = false;
      viewModel.addListener(() => notified = true);

      viewModel.clearSnackbar();

      expect(notified, isTrue);
    });

    test('queue empties completely after clearing all items', () {
      viewModel.presentSnackbar('First');
      viewModel.presentSnackbar('Second');

      viewModel.clearSnackbar();
      viewModel.clearSnackbar();

      expect(viewModel.pendingSnackbar, isNull);
      expect(viewModel.hasSnackbarToShow, isFalse);
    });

    test('clearSnackbar on empty queue is a no-op', () {
      var notified = false;
      viewModel.addListener(() => notified = true);

      viewModel.clearSnackbar();

      expect(notified, isFalse);
      expect(viewModel.pendingSnackbar, isNull);
    });
  });
}

class _TestViewModel extends ChangeNotifier with SnackbarPresenterMixin {}

import 'package:feedback_kit/feedback_kit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DialogPresenterMixin', () {
    test('presentDialogRequest sets pending dialog and notifies', () {
      final viewModel = _TestViewModel();
      var notified = false;
      viewModel.addListener(() => notified = true);

      viewModel.presentDialogRequest(const DialogRequest(title: 'Test'));

      expect(viewModel.pendingDialog, isNotNull);
      expect(viewModel.pendingDialog?.title, 'Test');
      expect(viewModel.hasDialogToShow, isTrue);
      expect(notified, isTrue);
    });

    test('clearDialog clears pending without notifying', () {
      final viewModel = _TestViewModel();
      viewModel.presentDialogRequest(const DialogRequest(title: 'Test'));

      var notified = false;
      viewModel.addListener(() => notified = true);

      viewModel.clearDialog();

      expect(viewModel.pendingDialog, isNull);
      expect(viewModel.hasDialogToShow, isFalse);
      expect(notified, isFalse);
    });

    test('completeDialog completes future with true', () async {
      final viewModel = _TestViewModel();

      final future = viewModel.presentDialog(title: 'Confirm?');

      viewModel.completeDialog(true);

      expect(await future, isTrue);
      expect(viewModel.pendingDialog, isNull);
    });

    test('completeDialog completes future with false', () async {
      final viewModel = _TestViewModel();

      final future = viewModel.presentDialog(title: 'Confirm?');

      viewModel.completeDialog(false);

      expect(await future, isFalse);
    });

    test('hasDialogToShow returns correct value', () {
      final viewModel = _TestViewModel();

      expect(viewModel.hasDialogToShow, isFalse);

      viewModel.presentDialogRequest(const DialogRequest(title: 'Test'));
      expect(viewModel.hasDialogToShow, isTrue);

      viewModel.clearDialog();
      expect(viewModel.hasDialogToShow, isFalse);
    });

    test('presentDialog completes previous Completer with false', () async {
      final viewModel = _TestViewModel();

      final first = viewModel.presentDialog(title: 'First');
      viewModel.presentDialog(title: 'Second');

      expect(await first, isFalse);
      expect(viewModel.pendingDialog?.title, 'Second');
    });

    test('presentDialogRequest completes previous Completer with false',
        () async {
      final viewModel = _TestViewModel();

      final first = viewModel.presentDialog(title: 'First');
      viewModel.presentDialogRequest(const DialogRequest(title: 'Second'));

      expect(await first, isFalse);
      expect(viewModel.pendingDialog?.title, 'Second');
    });

    test('completeDialog without pending dialog is a no-op', () {
      final viewModel = _TestViewModel();

      // Should not throw
      viewModel.completeDialog(true);

      expect(viewModel.pendingDialog, isNull);
    });

    test('clearDialog without pending dialog is a no-op', () {
      final viewModel = _TestViewModel();
      var notified = false;
      viewModel.addListener(() => notified = true);

      // Should not throw
      viewModel.clearDialog();

      expect(viewModel.pendingDialog, isNull);
      expect(notified, isFalse);
    });

    test('rapid replacement of 3 dialogs completes first two with false',
        () async {
      final viewModel = _TestViewModel();

      final first = viewModel.presentDialog(title: 'First');
      final second = viewModel.presentDialog(title: 'Second');
      final third = viewModel.presentDialog(title: 'Third');

      expect(await first, isFalse);
      expect(await second, isFalse);
      expect(viewModel.pendingDialog?.title, 'Third');

      viewModel.completeDialog(true);
      expect(await third, isTrue);
    });

    test('no double-completion if Completer is already completed', () async {
      final viewModel = _TestViewModel();

      final first = viewModel.presentDialog(title: 'First');
      viewModel.completeDialog(true);

      expect(await first, isTrue);

      // Calling presentDialog again should not throw
      final second = viewModel.presentDialog(title: 'Second');
      viewModel.completeDialog(false);

      expect(await second, isFalse);
    });
  });

  group('DialogRequest', () {
    test('default values', () {
      const request = DialogRequest(title: 'Test');

      expect(request.title, 'Test');
      expect(request.message, isNull);
      expect(request.content, isNull);
      expect(request.style, FeedbackStyle.info);
      expect(request.confirmLabel, 'OK');
      expect(request.cancelLabel, isNull);
      expect(request.barrierDismissible, isTrue);
    });

    test('custom values', () {
      const request = DialogRequest(
        title: 'Delete?',
        message: 'Are you sure?',
        style: FeedbackStyle.warning,
        confirmLabel: 'Delete',
        cancelLabel: 'Cancel',
        barrierDismissible: false,
      );

      expect(request.title, 'Delete?');
      expect(request.message, 'Are you sure?');
      expect(request.style, FeedbackStyle.warning);
      expect(request.confirmLabel, 'Delete');
      expect(request.cancelLabel, 'Cancel');
      expect(request.barrierDismissible, isFalse);
    });
  });

  group('DialogConfig', () {
    test('default values', () {
      const config = DialogConfig();

      expect(config.borderRadius, 16.0);
      expect(config.showIcon, isTrue);
      expect(config.backgroundColors, isNull);
      expect(config.textColors, isNull);
    });

    test('getIcon returns correct icons', () {
      const config = DialogConfig();

      expect(config.getIcon(FeedbackStyle.info), Icons.info_outline);
      expect(
          config.getIcon(FeedbackStyle.warning), Icons.warning_amber_outlined);
      expect(config.getIcon(FeedbackStyle.error), Icons.error_outline);
      expect(config.getIcon(FeedbackStyle.success), Icons.check_circle_outline);
    });

    test('getIcon returns null when showIcon is false', () {
      const config = DialogConfig(showIcon: false);

      expect(config.getIcon(FeedbackStyle.info), isNull);
      expect(config.getIcon(FeedbackStyle.error), isNull);
    });

    test('copyWith', () {
      const config = DialogConfig();
      final modified = config.copyWith(
        borderRadius: 24.0,
        showIcon: false,
      );

      expect(modified.borderRadius, 24.0);
      expect(modified.showIcon, isFalse);
    });

    test('copyWith backgroundColors and textColors', () {
      const config = DialogConfig();
      final modified = config.copyWith(
        backgroundColors: {FeedbackStyle.error: Colors.red},
        textColors: {FeedbackStyle.error: Colors.white},
      );

      expect(modified.backgroundColors, {FeedbackStyle.error: Colors.red});
      expect(modified.textColors, {FeedbackStyle.error: Colors.white});
    });

    test('equality includes backgroundColors and textColors', () {
      const config1 = DialogConfig();
      const config2 = DialogConfig();
      const config3 = DialogConfig(
        backgroundColors: {FeedbackStyle.error: Colors.red},
      );

      expect(config1, equals(config2));
      expect(config1, isNot(equals(config3)));
    });

    test('equality includes icons', () {
      const config1 = DialogConfig();
      const config2 = DialogConfig(
        icons: {FeedbackStyle.info: Icons.help_outline},
      );

      expect(config1, isNot(equals(config2)));
    });
  });

  group('FeedbackBuilder with Dialog', () {
    testWidgets('shows dialog when pendingDialog is set', (tester) async {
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

      viewModel.presentDialogRequest(const DialogRequest(
        title: 'Confirm?',
        message: 'Are you sure?',
      ));
      await tester.pumpAndSettle();

      expect(find.text('Confirm?'), findsOneWidget);
      expect(find.text('Are you sure?'), findsOneWidget);
      expect(find.text('OK'), findsOneWidget);
    });

    testWidgets('shows cancel button when cancelLabel is set', (tester) async {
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

      viewModel.presentDialogRequest(const DialogRequest(
        title: 'Delete?',
        confirmLabel: 'Delete',
        cancelLabel: 'Cancel',
      ));
      await tester.pumpAndSettle();

      expect(find.text('Delete'), findsOneWidget);
      expect(find.text('Cancel'), findsOneWidget);
    });

    testWidgets('confirm button completes with true', (tester) async {
      final viewModel = _TestViewModel();
      bool? dialogResult;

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

      viewModel.presentDialog(title: 'Confirm?').then((result) {
        dialogResult = result;
      });
      await tester.pumpAndSettle();

      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      expect(dialogResult, isTrue);
    });

    testWidgets('cancel button completes with false', (tester) async {
      final viewModel = _TestViewModel();
      bool? dialogResult;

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

      viewModel
          .presentDialog(
        title: 'Confirm?',
        cancelLabel: 'Cancel',
      )
          .then((result) {
        dialogResult = result;
      });
      await tester.pumpAndSettle();

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      expect(dialogResult, isFalse);
    });

    testWidgets('shows icon based on style', (tester) async {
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

      viewModel.presentDialogRequest(const DialogRequest(
        title: 'Warning',
        style: FeedbackStyle.warning,
      ));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.warning_amber_outlined), findsOneWidget);
    });

    testWidgets('dialog dismissed when tapping outside (barrierDismissible)',
        (tester) async {
      final viewModel = _TestViewModel();
      bool? dialogResult;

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

      viewModel.presentDialog(title: 'Test').then((result) {
        dialogResult = result;
      });
      await tester.pumpAndSettle();

      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();

      expect(dialogResult, isFalse);
    });
  });

  group('Combined ViewModels', () {
    testWidgets('ViewModel can have both snackbar and dialog', (tester) async {
      final viewModel = _CombinedViewModel();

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

      // Show snackbar
      viewModel.presentSnackbar('Snackbar message');
      await tester.pumpAndSettle();
      expect(find.text('Snackbar message'), findsOneWidget);

      // Dismiss snackbar
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      // Show dialog
      viewModel.presentDialogRequest(const DialogRequest(title: 'Dialog'));
      await tester.pumpAndSettle();
      expect(find.text('Dialog'), findsOneWidget);
    });
  });
}

class _TestViewModel extends ChangeNotifier with DialogPresenterMixin {}

class _CombinedViewModel extends ChangeNotifier
    with SnackbarPresenterMixin, DialogPresenterMixin {}

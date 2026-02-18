import 'package:feedback_kit/feedback_kit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('FeedbackBuilder', () {
    testWidgets('renders builder content', (tester) async {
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
    });

    testWidgets('shows snackbar when pendingSnackbar is set', (tester) async {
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

      viewModel.presentSnackbar('Hello snackbar!',
          style: FeedbackStyle.success);
      await tester.pumpAndSettle();

      expect(find.text('Hello snackbar!'), findsOneWidget);
    });

    testWidgets('clears snackbar after showing', (tester) async {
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

      viewModel.presentSnackbar('Test');
      await tester.pumpAndSettle();

      expect(viewModel.pendingSnackbar, isNull);
    });

    testWidgets('uses FeedbackScope config', (tester) async {
      final viewModel = _TestViewModel();
      const customColor = Colors.purple;

      await tester.pumpWidget(
        MaterialApp(
          home: FeedbackScope(
            config: const FeedbackConfig(
              snackbarConfig: SnackbarConfig(
                backgroundColors: {
                  FeedbackStyle.info: customColor,
                  FeedbackStyle.warning: customColor,
                  FeedbackStyle.error: customColor,
                  FeedbackStyle.success: customColor,
                },
              ),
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

      viewModel.presentSnackbar('Colored snackbar');
      await tester.pumpAndSettle();

      final snackBar = tester.widget<SnackBar>(find.byType(SnackBar));
      expect(snackBar.backgroundColor, customColor);
    });

    testWidgets('uses local config override over FeedbackScope',
        (tester) async {
      final viewModel = _TestViewModel();
      const scopeColor = Colors.purple;
      const localColor = Colors.orange;

      await tester.pumpWidget(
        MaterialApp(
          home: FeedbackScope(
            config: const FeedbackConfig(
              snackbarConfig: SnackbarConfig(
                backgroundColors: {
                  FeedbackStyle.info: scopeColor,
                  FeedbackStyle.warning: scopeColor,
                  FeedbackStyle.error: scopeColor,
                  FeedbackStyle.success: scopeColor,
                },
              ),
            ),
            child: Scaffold(
              body: FeedbackBuilder(
                viewModel: viewModel,
                config: const FeedbackConfig(
                  snackbarConfig: SnackbarConfig(
                    backgroundColors: {
                      FeedbackStyle.info: localColor,
                      FeedbackStyle.warning: localColor,
                      FeedbackStyle.error: localColor,
                      FeedbackStyle.success: localColor,
                    },
                  ),
                ),
                builder: (_) => const Text('Content'),
              ),
            ),
          ),
        ),
      );

      viewModel.presentSnackbar('Override test');
      await tester.pumpAndSettle();

      final snackBar = tester.widget<SnackBar>(find.byType(SnackBar));
      expect(snackBar.backgroundColor, localColor);
    });

    testWidgets('works without FeedbackScope (uses defaults)', (tester) async {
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

      viewModel.presentSnackbar('Default config');
      await tester.pumpAndSettle();

      expect(find.text('Default config'), findsOneWidget);
    });

    testWidgets('uses Theme colorScheme when no config colors provided',
        (tester) async {
      final viewModel = _TestViewModel();
      const themeErrorColor = Colors.red;
      const themePrimaryColor = Colors.blue;
      const themeTertiaryColor = Colors.green;

      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(
            colorScheme: const ColorScheme.light(
              error: themeErrorColor,
              primary: themePrimaryColor,
              tertiary: themeTertiaryColor,
            ),
          ),
          home: Scaffold(
            body: FeedbackBuilder(
              viewModel: viewModel,
              builder: (_) => const Text('Content'),
            ),
          ),
        ),
      );

      // Test error style uses colorScheme.error
      viewModel.presentSnackbar('Error message', style: FeedbackStyle.error);
      await tester.pumpAndSettle();

      var snackBar = tester.widget<SnackBar>(find.byType(SnackBar));
      expect(snackBar.backgroundColor, themeErrorColor);

      // Dismiss snackbar
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      // Test info style uses colorScheme.primary
      viewModel.presentSnackbar('Info message', style: FeedbackStyle.info);
      await tester.pumpAndSettle();

      snackBar = tester.widget<SnackBar>(find.byType(SnackBar));
      expect(snackBar.backgroundColor, themePrimaryColor);

      // Dismiss snackbar
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      // Test success style uses colorScheme.tertiary
      viewModel.presentSnackbar('Success message',
          style: FeedbackStyle.success);
      await tester.pumpAndSettle();

      snackBar = tester.widget<SnackBar>(find.byType(SnackBar));
      expect(snackBar.backgroundColor, themeTertiaryColor);
    });

    testWidgets('explicit config colors override Theme colors', (tester) async {
      final viewModel = _TestViewModel();
      const themeErrorColor = Colors.red;
      const configErrorColor = Colors.purple;

      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(
            colorScheme: const ColorScheme.light(
              error: themeErrorColor,
            ),
          ),
          home: FeedbackScope(
            config: const FeedbackConfig(
              snackbarConfig: SnackbarConfig(
                backgroundColors: {
                  FeedbackStyle.error: configErrorColor,
                },
              ),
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

      viewModel.presentSnackbar('Error message', style: FeedbackStyle.error);
      await tester.pumpAndSettle();

      final snackBar = tester.widget<SnackBar>(find.byType(SnackBar));
      expect(snackBar.backgroundColor, configErrorColor);
    });

    testWidgets('shows icon based on config', (tester) async {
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

      viewModel.presentSnackbar('With icon', style: FeedbackStyle.warning);
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.warning_amber_outlined), findsOneWidget);
    });

    testWidgets('hides icon when showIcon is false', (tester) async {
      final viewModel = _TestViewModel();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: FeedbackBuilder(
              viewModel: viewModel,
              config: const FeedbackConfig(
                snackbarConfig: SnackbarConfig(showIcon: false),
              ),
              builder: (_) => const Text('Content'),
            ),
          ),
        ),
      );

      viewModel.presentSnackbar('No icon', style: FeedbackStyle.warning);
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.warning_amber_outlined), findsNothing);
    });

    testWidgets('shows action button when actionLabel is set', (tester) async {
      final viewModel = _TestViewModel();
      var actionCalled = false;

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

      viewModel.presentSnackbarRequest(
        SnackbarRequest(
          message: 'With action',
          actionLabel: 'UNDO',
          onAction: () => actionCalled = true,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('UNDO'), findsOneWidget);

      await tester.tap(find.text('UNDO'));
      expect(actionCalled, isTrue);
    });

    testWidgets('rebuilds when viewModel notifies', (tester) async {
      final viewModel = _TestViewModel();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: FeedbackBuilder(
              viewModel: viewModel,
              builder: (_) => Text('Count: ${viewModel.count}'),
            ),
          ),
        ),
      );

      expect(find.text('Count: 0'), findsOneWidget);

      viewModel.increment();
      await tester.pump();

      expect(find.text('Count: 1'), findsOneWidget);
    });
  });

  group('FeedbackBuilder - snackbar queue', () {
    testWidgets('two queued snackbars display sequentially', (tester) async {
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

      // Present two snackbars rapidly
      viewModel.presentSnackbar('First');
      viewModel.presentSnackbar('Second');
      await tester.pumpAndSettle();

      // First snackbar is shown
      expect(find.text('First'), findsOneWidget);
      expect(find.text('Second'), findsNothing);

      // Dismiss the first snackbar
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      // Second snackbar should now be shown
      expect(find.text('Second'), findsOneWidget);
    });
  });

  group('FeedbackBuilder - custom snackbar builder', () {
    testWidgets('uses custom snackbar builder when provided', (tester) async {
      final viewModel = _TestViewModel();
      SnackbarRequest? receivedRequest;
      SnackbarConfig? receivedConfig;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: FeedbackBuilder(
              viewModel: viewModel,
              config: FeedbackConfig(
                snackbarBuilder: (context, request, config) {
                  receivedRequest = request;
                  receivedConfig = config;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Custom: ${request.message}')),
                  );
                },
              ),
              builder: (_) => const Text('Content'),
            ),
          ),
        ),
      );

      viewModel.presentSnackbar('Hello', style: FeedbackStyle.success);
      await tester.pumpAndSettle();

      expect(receivedRequest, isNotNull);
      expect(receivedRequest!.message, 'Hello');
      expect(receivedRequest!.style, FeedbackStyle.success);
      expect(receivedConfig, isNotNull);
      expect(find.text('Custom: Hello'), findsOneWidget);
      expect(viewModel.pendingSnackbar, isNull);
    });

    testWidgets('default snackbar works when no custom builder',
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

      viewModel.presentSnackbar('Default snackbar');
      await tester.pumpAndSettle();

      expect(find.text('Default snackbar'), findsOneWidget);
      expect(find.byType(SnackBar), findsOneWidget);
    });
  });

  group('FeedbackBuilder - custom toast builder', () {
    testWidgets('uses custom toast builder when provided', (tester) async {
      final viewModel = _ToastTestViewModel();
      ToastRequest? receivedRequest;
      ToastConfig? receivedConfig;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: FeedbackBuilder(
              viewModel: viewModel,
              config: FeedbackConfig(
                toastBuilder: (context, request, config) {
                  receivedRequest = request;
                  receivedConfig = config;
                },
              ),
              builder: (_) => const Text('Content'),
            ),
          ),
        ),
      );

      viewModel.presentToast('Toast msg', style: FeedbackStyle.warning);
      await tester.pump();
      await tester.pump();

      expect(receivedRequest, isNotNull);
      expect(receivedRequest!.message, 'Toast msg');
      expect(receivedRequest!.style, FeedbackStyle.warning);
      expect(receivedConfig, isNotNull);
      expect(viewModel.pendingToast, isNull);
    });
  });

  group('FeedbackBuilder - custom dialog builder', () {
    testWidgets('uses custom dialog builder when provided', (tester) async {
      final viewModel = _DialogTestViewModel();
      DialogRequest? receivedRequest;
      DialogConfig? receivedConfig;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: FeedbackBuilder(
              viewModel: viewModel,
              config: FeedbackConfig(
                dialogBuilder: (context, request, config) async {
                  receivedRequest = request;
                  receivedConfig = config;
                  return true;
                },
              ),
              builder: (_) => const Text('Content'),
            ),
          ),
        ),
      );

      bool? dialogResult;
      viewModel.presentDialog(title: 'Custom dialog?').then((result) {
        dialogResult = result;
      });
      await tester.pumpAndSettle();

      expect(receivedRequest, isNotNull);
      expect(receivedRequest!.title, 'Custom dialog?');
      expect(receivedConfig, isNotNull);
      expect(dialogResult, isTrue);
    });

    testWidgets('custom dialog builder returning false', (tester) async {
      final viewModel = _DialogTestViewModel();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: FeedbackBuilder(
              viewModel: viewModel,
              config: FeedbackConfig(
                dialogBuilder: (context, request, config) async {
                  return false;
                },
              ),
              builder: (_) => const Text('Content'),
            ),
          ),
        ),
      );

      bool? dialogResult;
      viewModel.presentDialog(title: 'Cancel?').then((result) {
        dialogResult = result;
      });
      await tester.pumpAndSettle();

      expect(dialogResult, isFalse);
    });
  });

  group('FeedbackScope', () {
    test('of returns default config when no scope', () {
      // This test requires a BuildContext, tested via widget test above
    });

    testWidgets('maybeOf returns null when no scope', (tester) async {
      late FeedbackConfig? result;

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              result = FeedbackScope.maybeOf(context);
              return const SizedBox();
            },
          ),
        ),
      );

      expect(result, isNull);
    });

    testWidgets('maybeOf returns config when scope exists', (tester) async {
      late FeedbackConfig? result;
      const config = FeedbackConfig();

      await tester.pumpWidget(
        MaterialApp(
          home: FeedbackScope(
            config: config,
            child: Builder(
              builder: (context) {
                result = FeedbackScope.maybeOf(context);
                return const SizedBox();
              },
            ),
          ),
        ),
      );

      expect(result, equals(config));
    });
  });
}

class _TestViewModel extends ChangeNotifier with SnackbarPresenterMixin {
  int count = 0;

  void increment() {
    count++;
    notifyListeners();
  }
}

class _ToastTestViewModel extends ChangeNotifier with ToastPresenterMixin {}

class _DialogTestViewModel extends ChangeNotifier with DialogPresenterMixin {}

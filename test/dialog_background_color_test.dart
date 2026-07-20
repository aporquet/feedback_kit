import 'package:feedback_kit/feedback_kit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Guards that DialogConfig.backgroundColors is actually applied by the
/// default renderer, with a safe theme fallback (null → AlertDialog default).
void main() {
  Future<void> pumpDialog(
    WidgetTester tester,
    _TestViewModel vm, {
    FeedbackConfig? config,
    required FeedbackStyle style,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        home: FeedbackScope(
          config: config ?? const FeedbackConfig(),
          child: Scaffold(
            body: FeedbackBuilder(
              viewModel: vm,
              builder: (_) => const Text('Content'),
            ),
          ),
        ),
      ),
    );
    vm.presentDialog(title: 'Title', style: style);
    await tester.pumpAndSettle();
  }

  AlertDialog dialog(WidgetTester tester) =>
      tester.widget<AlertDialog>(find.byType(AlertDialog));

  testWidgets('applies the configured background color for the style',
      (tester) async {
    await pumpDialog(
      tester,
      _TestViewModel(),
      style: FeedbackStyle.info,
      config: const FeedbackConfig(
        dialogConfig: DialogConfig(
          backgroundColors: {FeedbackStyle.info: Color(0xFF6200EE)},
        ),
      ),
    );

    expect(dialog(tester).backgroundColor, const Color(0xFF6200EE));
  });

  testWidgets('keeps theme default (null) when not configured', (tester) async {
    await pumpDialog(tester, _TestViewModel(), style: FeedbackStyle.info);

    expect(dialog(tester).backgroundColor, isNull);
  });

  testWidgets('unmapped style falls back to theme default without crashing',
      (tester) async {
    await pumpDialog(
      tester,
      _TestViewModel(),
      style: FeedbackStyle.error, // not present in the map below
      config: const FeedbackConfig(
        dialogConfig: DialogConfig(
          backgroundColors: {FeedbackStyle.success: Color(0xFF00FF00)},
        ),
      ),
    );

    expect(dialog(tester).backgroundColor, isNull);
  });
}

class _TestViewModel extends ChangeNotifier with DialogPresenterMixin {}

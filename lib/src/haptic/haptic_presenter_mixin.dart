import 'package:flutter/foundation.dart';

import '../types/feedback_queue.dart';
import '../types/feedback_style.dart';
import 'haptic_request.dart';
import 'i_haptic_presenter.dart';

/// Mixin that implements [IHapticPresenter] for a ChangeNotifier.
///
/// Provides the storage and notification logic for haptic feedback.
/// [FeedbackBuilder] automatically detects this mixin and plays haptics.
///
/// The ViewModel only records the *intention* here — no `HapticFeedback`
/// call happens in this layer, which keeps it a pure, unit-testable value:
///
/// ```dart
/// final vm = MyViewModel()..presentHaptic(style: FeedbackStyle.success);
/// expect(vm.pendingHaptic!.style, FeedbackStyle.success);
/// ```
mixin HapticPresenterMixin on ChangeNotifier implements IHapticPresenter {
  late final FeedbackQueue<HapticRequest> _hapticQueue =
      FeedbackQueue(notifyListeners);

  @override
  HapticRequest? get pendingHaptic => _hapticQueue.pending;

  @override
  bool get hasHapticToShow => _hapticQueue.hasPending;

  @override
  void presentHaptic({FeedbackStyle style = FeedbackStyle.info}) {
    presentHapticRequest(HapticRequest(style: style));
  }

  @override
  void presentHapticRequest(HapticRequest request) => _hapticQueue.add(request);

  @override
  void clearHaptic() => _hapticQueue.clear();
}

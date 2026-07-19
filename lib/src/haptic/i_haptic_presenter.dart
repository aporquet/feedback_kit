import '../types/feedback_style.dart';
import 'haptic_request.dart';

/// Full interface for haptic presenters, used by widgets.
///
/// Implemented by [HapticPresenterMixin], which provides the storage
/// and notification logic. [FeedbackBuilder] consumes this interface
/// to detect and play pending haptics.
///
/// Unlike the visual presenters, haptics need no [BuildContext] to run —
/// the ViewModel only records the *intention*, and [FeedbackBuilder] plays
/// the platform vibration.
///
/// ## Clean Architecture pattern
///
/// ```dart
/// // 1. UseCase defines a semantic presenter interface
/// abstract interface class ISaveItemPresenter {
///   void presentSaveSuccess();
/// }
///
/// // 2. ViewModel implements it and reinforces feedback with a haptic
/// class MyViewModel extends ChangeNotifier
///     with SnackbarPresenterMixin, HapticPresenterMixin
///     implements ISaveItemPresenter {
///
///   @override
///   void presentSaveSuccess() {
///     presentSnackbar('Saved!', style: FeedbackStyle.success);
///     presentHaptic(style: FeedbackStyle.success);
///   }
/// }
/// ```
abstract interface class IHapticPresenter {
  /// Pending haptic to play. Null if none.
  HapticRequest? get pendingHaptic;

  /// Whether a haptic is pending.
  bool get hasHapticToShow;

  /// Requests a haptic for the given [style].
  void presentHaptic({FeedbackStyle style});

  /// Requests a haptic with a custom request.
  void presentHapticRequest(HapticRequest request);

  /// Clears the pending haptic (called by [FeedbackBuilder] after playing).
  void clearHaptic();
}

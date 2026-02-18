import '../types/feedback_style.dart';
import 'toast_request.dart';

/// Full interface for toast presenters, used by widgets.
///
/// Implemented by [ToastPresenterMixin], which provides the storage
/// and notification logic. [FeedbackBuilder] consumes this interface
/// to detect and display pending toasts.
///
/// ## Clean Architecture pattern
///
/// Your **UseCase** should define its own semantic presenter interface,
/// and your **ViewModel** translates those semantic calls into toast
/// feedback using the mixin:
///
/// ```dart
/// // 1. UseCase defines a semantic presenter interface
/// abstract interface class ISyncPresenter {
///   void presentSyncComplete(int itemCount);
/// }
///
/// // 2. ViewModel implements it and translates to toast feedback
/// class MyViewModel extends ChangeNotifier
///     with ToastPresenterMixin
///     implements ISyncPresenter {
///
///   @override
///   void presentSyncComplete(int itemCount) {
///     presentToast('$itemCount items synced', style: FeedbackStyle.success);
///   }
/// }
/// ```
abstract interface class IToastPresenter {
  /// Pending toast to display. Null if no toast to show.
  ToastRequest? get pendingToast;

  /// Whether a toast is pending.
  bool get hasToastToShow;

  /// Displays a toast with the specified message and style.
  void presentToast(
    String message, {
    FeedbackStyle style,
    ToastPosition position,
  });

  /// Displays a toast with a custom request.
  void presentToastRequest(ToastRequest request);

  /// Clears the pending toast (called by FeedbackBuilder after display).
  void clearToast();
}

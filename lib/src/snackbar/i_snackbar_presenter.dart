import '../types/feedback_style.dart';
import 'snackbar_request.dart';

/// Full interface for snackbar presenters, used by widgets.
///
/// Implemented by [SnackbarPresenterMixin], which provides the storage
/// and notification logic. [FeedbackBuilder] consumes this interface
/// to detect and display pending snackbars.
///
/// ## Clean Architecture pattern
///
/// Your **UseCase** should define its own semantic presenter interface,
/// and your **ViewModel** translates those semantic calls into snackbar
/// feedback using the mixin:
///
/// ```dart
/// // 1. UseCase defines a semantic presenter interface
/// abstract interface class ISaveItemPresenter {
///   void presentSaveSuccess(String itemName);
///   void presentSaveError(String reason);
/// }
///
/// // 2. ViewModel implements it and translates to snackbar feedback
/// class MyViewModel extends ChangeNotifier
///     with SnackbarPresenterMixin
///     implements ISaveItemPresenter {
///
///   @override
///   void presentSaveSuccess(String itemName) {
///     presentSnackbar('$itemName saved!', style: FeedbackStyle.success);
///   }
///
///   @override
///   void presentSaveError(String reason) {
///     presentSnackbar('Error: $reason', style: FeedbackStyle.error);
///   }
/// }
/// ```
abstract interface class ISnackbarPresenter {
  /// The pending snackbar to display, or null if none.
  SnackbarRequest? get pendingSnackbar;

  /// True if a snackbar is pending display.
  bool get hasSnackbarToShow;

  /// Presents a snackbar with a message and style.
  void presentSnackbar(String message, {FeedbackStyle style});

  /// Presents a snackbar with a full request.
  void presentSnackbarRequest(SnackbarRequest request);

  /// Clears the pending snackbar after display.
  ///
  /// Called by [FeedbackBuilder] after displaying the snackbar.
  /// Does NOT trigger a rebuild (no notifyListeners).
  void clearSnackbar();
}

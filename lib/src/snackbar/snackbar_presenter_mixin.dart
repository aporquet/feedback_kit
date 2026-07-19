import 'package:flutter/foundation.dart';

import '../types/feedback_queue.dart';
import '../types/feedback_style.dart';
import 'i_snackbar_presenter.dart';
import 'snackbar_request.dart';

/// Mixin that implements [ISnackbarPresenter] for a ChangeNotifier.
///
/// Provides the storage and notification logic for snackbar feedback.
/// [FeedbackBuilder] automatically detects this mixin and displays snackbars.
///
/// ## Clean Architecture pattern
///
/// 1. Your **UseCase** defines a semantic presenter interface
/// 2. Your **ViewModel** implements that interface + uses this mixin
/// 3. [FeedbackBuilder] displays the snackbars automatically
///
/// ```dart
/// // UseCase defines what to present semantically
/// abstract interface class ISaveItemPresenter {
///   void presentSaveSuccess(String itemName);
/// }
///
/// class SaveItemUseCase {
///   final ISaveItemPresenter _presenter;
///   SaveItemUseCase(this._presenter);
///
///   void execute(String itemName) {
///     // ... save logic
///     _presenter.presentSaveSuccess(itemName);
///   }
/// }
///
/// // ViewModel translates semantic calls to snackbar feedback
/// class MyViewModel extends ChangeNotifier
///     with SnackbarPresenterMixin
///     implements ISaveItemPresenter {
///
///   late final _saveUseCase = SaveItemUseCase(this);
///
///   void onSave() => _saveUseCase.execute('My item');
///
///   @override
///   void presentSaveSuccess(String itemName) {
///     presentSnackbar('$itemName saved!', style: FeedbackStyle.success);
///   }
/// }
/// ```
mixin SnackbarPresenterMixin on ChangeNotifier implements ISnackbarPresenter {
  late final FeedbackQueue<SnackbarRequest> _snackbarQueue =
      FeedbackQueue(notifyListeners);

  @override
  SnackbarRequest? get pendingSnackbar => _snackbarQueue.pending;

  @override
  bool get hasSnackbarToShow => _snackbarQueue.hasPending;

  @override
  void presentSnackbar(
    String message, {
    FeedbackStyle style = FeedbackStyle.info,
  }) {
    presentSnackbarRequest(SnackbarRequest(message: message, style: style));
  }

  @override
  void presentSnackbarRequest(SnackbarRequest request) =>
      _snackbarQueue.add(request);

  @override
  void clearSnackbar() => _snackbarQueue.clear();
}

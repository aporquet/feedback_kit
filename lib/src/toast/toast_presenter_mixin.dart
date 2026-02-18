import 'package:flutter/foundation.dart';

import '../types/feedback_style.dart';
import 'i_toast_presenter.dart';
import 'toast_request.dart';

/// Mixin that implements [IToastPresenter] for a ChangeNotifier.
///
/// Provides the storage and notification logic for toast feedback.
/// [FeedbackBuilder] automatically detects this mixin and displays toasts.
///
/// ## Clean Architecture pattern
///
/// 1. Your **UseCase** defines a semantic presenter interface
/// 2. Your **ViewModel** implements that interface + uses this mixin
/// 3. [FeedbackBuilder] displays the toasts automatically
///
/// ```dart
/// // UseCase defines what to present semantically
/// abstract interface class ISyncPresenter {
///   void presentSyncComplete(int itemCount);
/// }
///
/// class SyncDataUseCase {
///   final ISyncPresenter _presenter;
///   SyncDataUseCase(this._presenter);
///
///   Future<void> execute() async {
///     final count = await _repository.sync();
///     _presenter.presentSyncComplete(count);
///   }
/// }
///
/// // ViewModel translates semantic calls to toast feedback
/// class MyViewModel extends ChangeNotifier
///     with ToastPresenterMixin
///     implements ISyncPresenter {
///
///   late final _syncUseCase = SyncDataUseCase(this);
///
///   void onSync() => _syncUseCase.execute();
///
///   @override
///   void presentSyncComplete(int itemCount) {
///     presentToast('$itemCount items synced', style: FeedbackStyle.success);
///   }
/// }
/// ```
mixin ToastPresenterMixin on ChangeNotifier implements IToastPresenter {
  final List<ToastRequest> _toastQueue = [];

  @override
  ToastRequest? get pendingToast => _toastQueue.firstOrNull;

  @override
  bool get hasToastToShow => _toastQueue.isNotEmpty;

  @override
  void presentToast(
    String message, {
    FeedbackStyle style = FeedbackStyle.info,
    ToastPosition position = ToastPosition.bottom,
  }) {
    presentToastRequest(ToastRequest(
      message: message,
      style: style,
      position: position,
    ));
  }

  @override
  void presentToastRequest(ToastRequest request) {
    _toastQueue.add(request);
    notifyListeners();
  }

  @override
  void clearToast() {
    if (_toastQueue.isEmpty) return;
    _toastQueue.removeAt(0);
    if (_toastQueue.isNotEmpty) {
      notifyListeners();
    }
  }
}

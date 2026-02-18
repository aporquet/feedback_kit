import 'dart:async';

import 'package:flutter/material.dart';

import '../types/feedback_style.dart';
import 'dialog_request.dart';
import 'i_dialog_presenter.dart';

/// Mixin that implements [IDialogPresenter] for a ChangeNotifier.
///
/// Provides the storage, Completer logic, and notification for dialog feedback.
/// [FeedbackBuilder] automatically detects this mixin and displays dialogs.
///
/// ## Clean Architecture pattern
///
/// 1. Your **UseCase** defines a semantic presenter interface
/// 2. Your **ViewModel** implements that interface + uses this mixin
/// 3. [FeedbackBuilder] displays the dialogs automatically
///
/// ```dart
/// // UseCase defines what to present semantically
/// abstract interface class IDeleteItemPresenter {
///   Future<bool> presentDeleteConfirmation(String itemName);
///   void presentDeleteSuccess();
/// }
///
/// class DeleteItemUseCase {
///   final IDeleteItemPresenter _presenter;
///   DeleteItemUseCase(this._presenter);
///
///   Future<void> execute(String itemName) async {
///     final confirmed = await _presenter.presentDeleteConfirmation(itemName);
///     if (confirmed) {
///       // ... delete logic
///       _presenter.presentDeleteSuccess();
///     }
///   }
/// }
///
/// // ViewModel translates semantic calls to dialog/snackbar feedback
/// class MyViewModel extends ChangeNotifier
///     with DialogPresenterMixin, SnackbarPresenterMixin
///     implements IDeleteItemPresenter {
///
///   late final _deleteUseCase = DeleteItemUseCase(this);
///
///   void onDelete() => _deleteUseCase.execute('My item');
///
///   @override
///   Future<bool> presentDeleteConfirmation(String itemName) {
///     return presentDialog(
///       title: 'Delete $itemName?',
///       message: 'This action is irreversible.',
///       confirmLabel: 'Delete',
///       cancelLabel: 'Cancel',
///       style: FeedbackStyle.warning,
///     );
///   }
///
///   @override
///   void presentDeleteSuccess() {
///     presentSnackbar('Deleted', style: FeedbackStyle.info);
///   }
/// }
/// ```
mixin DialogPresenterMixin on ChangeNotifier implements IDialogPresenter {
  DialogRequest? _pendingDialog;
  Completer<bool>? _dialogCompleter;

  @override
  DialogRequest? get pendingDialog => _pendingDialog;

  @override
  bool get hasDialogToShow => _pendingDialog != null;

  @override
  Future<bool> presentDialog({
    required String title,
    String? message,
    Widget? content,
    FeedbackStyle style = FeedbackStyle.info,
    String confirmLabel = 'OK',
    String? cancelLabel,
    bool barrierDismissible = true,
  }) {
    final existing = _dialogCompleter;
    if (existing != null && !existing.isCompleted) {
      existing.complete(false);
    }

    final completer = Completer<bool>();
    _dialogCompleter = completer;

    _pendingDialog = DialogRequest(
      title: title,
      message: message,
      content: content,
      style: style,
      confirmLabel: confirmLabel,
      cancelLabel: cancelLabel,
      barrierDismissible: barrierDismissible,
    );
    notifyListeners();

    return completer.future;
  }

  @override
  void presentDialogRequest(DialogRequest request) {
    final existing = _dialogCompleter;
    if (existing != null && !existing.isCompleted) {
      existing.complete(false);
    }

    _dialogCompleter = Completer<bool>();
    _pendingDialog = request;
    notifyListeners();
  }

  @override
  void clearDialog() {
    _pendingDialog = null;
    // No notifyListeners() - avoids unnecessary rebuild after closing
  }

  @override
  void completeDialog(bool confirmed) {
    final completer = _dialogCompleter;
    if (completer != null && !completer.isCompleted) {
      completer.complete(confirmed);
    }
    _dialogCompleter = null;
    clearDialog();
  }
}

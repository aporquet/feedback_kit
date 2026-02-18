import 'package:flutter/material.dart';

import '../types/feedback_style.dart';
import 'dialog_request.dart';

/// Full interface for dialog presenters, used by widgets.
///
/// Implemented by [DialogPresenterMixin], which provides the storage,
/// Completer logic, and notification. [FeedbackBuilder] consumes this
/// interface to detect and display pending dialogs.
///
/// ## Clean Architecture pattern
///
/// Your **UseCase** should define its own semantic presenter interface,
/// and your **ViewModel** translates those semantic calls into dialog
/// feedback using the mixin:
///
/// ```dart
/// // 1. UseCase defines a semantic presenter interface
/// abstract interface class IDeleteItemPresenter {
///   Future<bool> presentDeleteConfirmation(String itemName);
///   void presentDeleteSuccess();
/// }
///
/// // 2. ViewModel implements it and translates to dialog feedback
/// class MyViewModel extends ChangeNotifier
///     with DialogPresenterMixin, SnackbarPresenterMixin
///     implements IDeleteItemPresenter {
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
abstract interface class IDialogPresenter {
  /// Pending dialog to display. Null if no dialog to show.
  DialogRequest? get pendingDialog;

  /// Whether a dialog is pending.
  bool get hasDialogToShow;

  /// Displays a dialog and returns true if confirmed, false if cancelled.
  Future<bool> presentDialog({
    required String title,
    String? message,
    Widget? content,
    FeedbackStyle style = FeedbackStyle.info,
    String confirmLabel = 'OK',
    String? cancelLabel,
    bool barrierDismissible = true,
  });

  /// Presents a dialog with a full request.
  void presentDialogRequest(DialogRequest request);

  /// Clears the pending dialog (called by FeedbackBuilder after closing).
  void clearDialog();

  /// Called by FeedbackBuilder when the user responds to the dialog.
  ///
  /// [confirmed] is true if the user tapped the confirm button,
  /// false if cancelled or dismissed via barrierDismissible.
  void completeDialog(bool confirmed);
}

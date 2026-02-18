# feedback_kit

[![Flutter](https://img.shields.io/badge/Flutter-%3E%3D3.16-blue.svg)](https://flutter.dev)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)

Show snackbars, toasts, and dialogs from your ViewModels — zero boilerplate, queue management included.

## Installation

```yaml
dependencies:
  feedback_kit:
    git:
      url: https://github.com/aporquet/feedback_kit.git
```

## Usage with Clean Architecture

```
UseCase → IPresenter → ViewModel (Mixin) → FeedbackBuilder → UI
```

### Step 1 — Define your presenter interface

```dart
// YOU create this — your UseCase's semantic contract
abstract interface class ISaveItemPresenter {
  void presentSaveSuccess(String itemName);
  void presentSaveError(String reason);
}
```

### Step 2 — Write your UseCase

```dart
// YOUR business logic — calls semantic methods, knows nothing about UI
class SaveItemUseCase {
  final ISaveItemPresenter _presenter;
  SaveItemUseCase(this._presenter);

  void execute(String itemName) {
    // ... business logic ...
    _presenter.presentSaveSuccess(itemName);
  }
}
```

### Step 3 — Implement in your ViewModel

```dart
// YOUR ViewModel bridges your interface with feedback_kit's mixins
class HomeViewModel extends ChangeNotifier
    with SnackbarPresenterMixin
    implements ISaveItemPresenter {

  late final _saveUseCase = SaveItemUseCase(this);

  void onSave() => _saveUseCase.execute('My item');

  @override
  void presentSaveSuccess(String itemName) {
    presentSnackbar('$itemName saved!', style: FeedbackStyle.success);
  }

  @override
  void presentSaveError(String reason) {
    presentSnackbar('Error: $reason', style: FeedbackStyle.error);
  }
}
```

### Step 4 — Wrap with FeedbackBuilder

```dart
// feedback_kit handles the rest
FeedbackBuilder(
  viewModel: viewModel,
  builder: (context) => Scaffold(
    body: ElevatedButton(
      onPressed: viewModel.onSave,
      child: Text('Save'),
    ),
  ),
)
```

The UseCase doesn't know about snackbars. The ViewModel doesn't know about `ScaffoldMessenger`. The View doesn't handle feedback logic.

### What feedback_kit provides vs what you create

| feedback_kit provides | You create |
|---|---|
| `SnackbarPresenterMixin` (presentSnackbar) | Your `IPresenter` interfaces (presentSaveSuccess, etc.) |
| `ToastPresenterMixin` (presentToast) | Your UseCases |
| `DialogPresenterMixin` (presentDialog → Future\<bool\>) | Your ViewModel implementations |
| `FeedbackBuilder` (auto-detection + rendering) | The bridge: `implements IYourPresenter` + `with XxxPresenterMixin` |
| Config, FeedbackScope, custom builders | |

## Available Mixins

| Mixin | Method | What it does |
|-------|--------|--------------|
| `SnackbarPresenterMixin` | `presentSnackbar(message, {style})` | Material snackbar with queue |
| `ToastPresenterMixin` | `presentToast(message, {style, position})` | Lightweight overlay toast with queue |
| `DialogPresenterMixin` | `presentDialog({title, ...})` | Confirmation dialog, returns `Future<bool>` |

Combine them freely:

```dart
class MyViewModel extends ChangeNotifier
    with SnackbarPresenterMixin, ToastPresenterMixin, DialogPresenterMixin {
  // ...
}
```

## Dialog with async confirmation

`presentDialog()` returns a `Future<bool>` — you can `await` the user's response directly in the ViewModel:

```dart
// YOUR presenter interface — defines the semantic contract
abstract interface class IDeleteItemPresenter {
  Future<bool> presentDeleteConfirmation(String itemName);
  void presentDeleteSuccess();
}

// YOUR UseCase — awaits the presenter, knows nothing about dialogs
class DeleteItemUseCase {
  final IDeleteItemPresenter _presenter;
  DeleteItemUseCase(this._presenter);

  Future<void> execute(String itemName) async {
    final confirmed = await _presenter.presentDeleteConfirmation(itemName);
    if (!confirmed) return;
    // ... delete logic ...
    _presenter.presentDeleteSuccess();
  }
}

// YOUR ViewModel — bridges your interface with feedback_kit's mixins
class ItemViewModel extends ChangeNotifier
    with DialogPresenterMixin, SnackbarPresenterMixin
    implements IDeleteItemPresenter {

  late final _deleteUseCase = DeleteItemUseCase(this);

  void onDelete(String itemName) => _deleteUseCase.execute(itemName);

  @override
  Future<bool> presentDeleteConfirmation(String itemName) {
    return presentDialog(
      title: 'Delete $itemName?',
      message: 'This cannot be undone.',
      confirmLabel: 'Delete',
      cancelLabel: 'Cancel',
      style: FeedbackStyle.warning,
    );
  }

  @override
  void presentDeleteSuccess() {
    presentSnackbar('Deleted', style: FeedbackStyle.info);
  }
}
```

## Configuration

**Priority:** local config (on `FeedbackBuilder`) > `FeedbackScope` > `Theme.colorScheme` defaults.

Without any config, the package uses your theme automatically.

```dart
// Global — wrap your app
FeedbackScope(
  config: FeedbackConfig(
    snackbarConfig: SnackbarConfig(
      backgroundColors: {
        FeedbackStyle.success: Colors.green,
        FeedbackStyle.error: Colors.red,
      },
      behavior: SnackBarBehavior.floating,
    ),
    toastConfig: ToastConfig(
      defaultPosition: ToastPosition.bottom,
    ),
    dialogConfig: DialogConfig(
      borderRadius: 16.0,
    ),
  ),
  child: MaterialApp(...),
)

// Local — override per screen
FeedbackBuilder(
  viewModel: viewModel,
  config: FeedbackConfig(
    snackbarConfig: SnackbarConfig(behavior: SnackBarBehavior.fixed),
  ),
  builder: (context) => MyScreen(),
)
```

## Custom Builders

Replace the default Material renderers entirely:

```dart
FeedbackConfig(
  snackbarBuilder: (context, request, config) {
    // your custom snackbar
  },
  toastBuilder: (context, request, config) {
    // your custom toast
  },
  dialogBuilder: (context, request, config) async {
    // must return Future<bool>
    return await showCupertinoDialog<bool>(...) ?? false;
  },
)
```

## License

MIT

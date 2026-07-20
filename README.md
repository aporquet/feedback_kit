# feedback_kit

[![Flutter](https://img.shields.io/badge/Flutter-%3E%3D3.16-blue.svg)](https://flutter.dev)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)

Emit UI feedback — snackbars, toasts, dialogs — straight from your ViewModels. No `BuildContext`, no global state.

## The problem

In MVVM (and Clean Architecture), your ViewModel holds logic and should stay independent of the UI. But every native way to show feedback needs a `BuildContext`:

```dart
ScaffoldMessenger.of(context).showSnackBar(...);
showDialog(context: context, ...);
```

Handing a `context` to a ViewModel is a trap:

- **Wrong layer** — the context belongs to the view (*how/where to draw*), not to the logic (*what happened*).
- **Fragile lifecycle** — a ViewModel outlives widgets; a stored context goes stale the moment its widget is gone, causing crashes.
- **Untestable** — a context drags the whole widget tree into your unit tests.

So the rule is: **the ViewModel never touches `BuildContext`.** feedback_kit is how you still show feedback while keeping that rule.

## How it works

The ViewModel doesn't display anything — it drops an *intention* into a queue and calls `notifyListeners()`. A widget that legitimately owns a context (`FeedbackBuilder`) picks it up and renders it.

```
ViewModel ──presentSnackbar()──► [ queue + notifyListeners ]      ◄── no context here
   (logic, unit-testable)                    │
FeedbackBuilder ◄── detects ISnackbarPresenter ── renders with its OWN context ──► UI
```

`FeedbackBuilder` auto-detects which presenter interfaces your ViewModel implements (snackbar / toast / dialog) and displays pending requests after each notify — you write zero display boilerplate.

## How it compares

| Approach | Constraint |
|---|---|
| `ScaffoldMessenger.of(context)`, `another_flushbar`, `top_snackbar_flutter` | Require a **`BuildContext`**. |
| `fluttertoast`, a global `scaffoldMessengerKey` | Work anywhere, through **global state**. |
| Service-locator frameworks (`get`, `stacked`) | Feedback is reachable from your logic, at the cost of a **global container** dependency — and of adopting the whole framework. |
| **feedback_kit** | **Neither** a context in the ViewModel **nor** global state. |

feedback_kit holds two rules at once: no `BuildContext` in the ViewModel, and no global state. Place your current tool on that grid — each of these approaches is a legitimate trade-off; this package simply makes a different one.

Works with any `ChangeNotifier`-based MVVM. Clean Architecture is a first-class use case (see below).

## Installation

```yaml
dependencies:
  feedback_kit:
    git:
      url: https://github.com/aporquet/feedback_kit.git
```

## Quick start

The minimum: mix a presenter into your ViewModel, then wrap your screen.

```dart
class HomeViewModel extends ChangeNotifier with SnackbarPresenterMixin {
  void onSave() {
    // ... your logic ...
    presentSnackbar('Saved!', style: FeedbackStyle.success);
  }
}
```

```dart
FeedbackBuilder(
  viewModel: viewModel,
  builder: (context) => Scaffold(
    body: ElevatedButton(
      onPressed: viewModel.onSave,
      child: const Text('Save'),
    ),
  ),
)
```

No `ScaffoldMessenger`, no context juggling. That's the whole loop.

## Clean Architecture (advanced)

The same mixins let a UseCase talk to the ViewModel through a *semantic* interface, so your domain never mentions "snackbar" or `BuildContext`.

```
UseCase → IPresenter (yours) → ViewModel (mixin) → FeedbackBuilder → UI
```

```dart
// 1. YOU define the semantic contract for your UseCase.
abstract interface class ISaveItemPresenter {
  void presentSaveSuccess(String itemName);
  void presentSaveError(String reason);
}

// 2. YOUR UseCase — business logic, talks in domain terms, knows nothing about UI.
class SaveItemUseCase {
  final ISaveItemPresenter _presenter;
  SaveItemUseCase(this._presenter);

  void execute(String itemName) {
    // ... business logic ...
    _presenter.presentSaveSuccess(itemName);
  }
}

// 3. YOUR ViewModel bridges your interface to feedback_kit's mixin.
class HomeViewModel extends ChangeNotifier
    with SnackbarPresenterMixin
    implements ISaveItemPresenter {

  late final _saveUseCase = SaveItemUseCase(this);

  void onSave() => _saveUseCase.execute('My item');

  @override
  void presentSaveSuccess(String itemName) =>
      presentSnackbar('$itemName saved!', style: FeedbackStyle.success);

  @override
  void presentSaveError(String reason) =>
      presentSnackbar('Error: $reason', style: FeedbackStyle.error);
}

// 4. Wrap the screen — feedback_kit handles the rest.
FeedbackBuilder(viewModel: viewModel, builder: (context) => MyScreen());
```

The UseCase doesn't know about snackbars. The ViewModel doesn't know about `ScaffoldMessenger`. The view doesn't handle feedback logic.

## Feedback types

| Mixin | Method | What it does |
|-------|--------|--------------|
| `SnackbarPresenterMixin` | `presentSnackbar(message, {style})` | Material snackbar, with queue |
| `ToastPresenterMixin` | `presentToast(message, {style, position})` | Lightweight overlay toast, with queue |
| `DialogPresenterMixin` | `presentDialog({title, ...})` | Confirmation dialog, returns `Future<bool>` |
| `HapticPresenterMixin` | `presentHaptic({style})` | Native vibration — no UI, no `BuildContext` |

Combine them freely on one ViewModel:

```dart
class MyViewModel extends ChangeNotifier
    with SnackbarPresenterMixin, ToastPresenterMixin, DialogPresenterMixin {
  // ...
}
```

## Dialogs return a `Future<bool>`

`presentDialog()` resolves with the user's choice, so you can `await` it right in the ViewModel — no callbacks, no context:

```dart
Future<void> onDelete(String itemName) async {
  final confirmed = await presentDialog(
    title: 'Delete $itemName?',
    message: 'This cannot be undone.',
    confirmLabel: 'Delete',
    cancelLabel: 'Cancel',
    style: FeedbackStyle.warning,
  );
  if (!confirmed) return;
  // ... delete logic ...
  presentSnackbar('Deleted', style: FeedbackStyle.info);
}
```

## Configuration

**Precedence:** local config (on `FeedbackBuilder`) > `FeedbackScope` > `Theme.colorScheme`. With no config at all, the package follows your theme automatically.

```dart
FeedbackScope(
  config: FeedbackConfig(
    snackbarConfig: SnackbarConfig(
      backgroundColors: {
        FeedbackStyle.success: Colors.green,
        FeedbackStyle.error: Colors.red,
      },
      behavior: SnackBarBehavior.floating,
    ),
    toastConfig: ToastConfig(defaultPosition: ToastPosition.bottom),
    dialogConfig: DialogConfig(borderRadius: 16.0),
    hapticConfig: HapticConfig(
      // physical pattern per style; set enabled: false to honor a
      // "reduce haptics" user preference from one place.
      impacts: {FeedbackStyle.success: HapticImpact.medium},
    ),
  ),
  child: MaterialApp(...),
)
```

Override per screen by passing `config:` to a `FeedbackBuilder`.

## Custom builders

Replace the default Material renderers entirely — e.g. for Cupertino or a fully custom look:

```dart
FeedbackConfig(
  snackbarBuilder: (context, request, config) { /* your snackbar */ },
  toastBuilder: (context, request, config) { /* your toast */ },
  dialogBuilder: (context, request, config) async {
    return await showCupertinoDialog<bool>(...) ?? false; // must return Future<bool>
  },
  hapticTrigger: (request, config) {
    // custom vibration — no BuildContext (haptics are context-free)
  },
)
```

## License

MIT

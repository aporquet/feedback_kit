import 'package:feedback_kit/feedback_kit.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return FeedbackScope(
      config: const FeedbackConfig(
        snackbarConfig: SnackbarConfig(
          backgroundColors: {
            FeedbackStyle.success: Colors.green,
            FeedbackStyle.error: Colors.red,
            FeedbackStyle.warning: Colors.orange,
            FeedbackStyle.info: Colors.blue,
          },
          textColors: {
            FeedbackStyle.success: Colors.white,
            FeedbackStyle.error: Colors.white,
            FeedbackStyle.warning: Colors.white,
            FeedbackStyle.info: Colors.white,
          },
        ),
      ),
      child: MaterialApp(
        title: 'Feedback Kit Example',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
          useMaterial3: true,
        ),
        home: const HomePage(),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Presenter interfaces — semantic contracts between UseCases and ViewModel
// ---------------------------------------------------------------------------

/// Presenter for the save item use case.
///
/// The UseCase calls these semantic methods; the ViewModel translates
/// them into concrete UI feedback (snackbar, toast, etc.).
abstract interface class ISaveItemPresenter {
  void presentSaveSuccess(String itemName);
  void presentSaveError(String reason);
}

/// Presenter for the delete item use case.
abstract interface class IDeleteItemPresenter {
  Future<bool> presentDeleteConfirmation(String itemName);
  void presentDeleteSuccess();
}

// ---------------------------------------------------------------------------
// UseCases — decide WHEN to present, using semantic methods
// ---------------------------------------------------------------------------

class SaveItemUseCase {
  final ISaveItemPresenter _presenter;

  SaveItemUseCase(this._presenter);

  void execute(String itemName) {
    // ... save logic would go here
    _presenter.presentSaveSuccess(itemName);
  }
}

class DeleteItemUseCase {
  final IDeleteItemPresenter _presenter;

  DeleteItemUseCase(this._presenter);

  Future<void> execute(String itemName) async {
    final confirmed = await _presenter.presentDeleteConfirmation(itemName);
    if (confirmed) {
      // ... delete logic would go here
      _presenter.presentDeleteSuccess();
    }
  }
}

// ---------------------------------------------------------------------------
// ViewModel — translates HOW via mixins, implements presenter interfaces
// ---------------------------------------------------------------------------

class HomeViewModel extends ChangeNotifier
    with
        SnackbarPresenterMixin,
        ToastPresenterMixin,
        DialogPresenterMixin,
        HapticPresenterMixin
    implements ISaveItemPresenter, IDeleteItemPresenter {
  late final _saveUseCase = SaveItemUseCase(this);
  late final _deleteUseCase = DeleteItemUseCase(this);

  // --- UseCase-driven actions ---

  void onSave() => _saveUseCase.execute('Mon item');

  void onDelete() => _deleteUseCase.execute('Mon item');

  // --- ISaveItemPresenter ---

  @override
  void presentSaveSuccess(String itemName) {
    presentSnackbar('$itemName sauvegardé!', style: FeedbackStyle.success);
    presentHaptic(style: FeedbackStyle.success); // reinforce the snackbar
  }

  @override
  void presentSaveError(String reason) {
    presentSnackbar('Erreur: $reason', style: FeedbackStyle.error);
  }

  // --- IDeleteItemPresenter ---

  @override
  Future<bool> presentDeleteConfirmation(String itemName) {
    return presentDialog(
      title: 'Supprimer $itemName ?',
      message: 'Cette action est irréversible.',
      confirmLabel: 'Supprimer',
      cancelLabel: 'Annuler',
      style: FeedbackStyle.warning,
    );
  }

  @override
  void presentDeleteSuccess() {
    presentSnackbar('Supprimé', style: FeedbackStyle.info);
  }

  // --- Direct ViewModel actions (no UseCase needed) ---

  void showErrorSnackbar() {
    presentSnackbar('Something went wrong', style: FeedbackStyle.error);
  }

  void showSnackbarWithAction() {
    presentSnackbarRequest(const SnackbarRequest(
      message: 'Item deleted',
      style: FeedbackStyle.info,
      actionLabel: 'UNDO',
    ));
  }

  void showInfoToast() {
    presentToast('Quick info', style: FeedbackStyle.info);
  }

  void showTopToast() {
    presentToast('Top notification',
        style: FeedbackStyle.success, position: ToastPosition.top);
  }

  Future<void> showConfirmDialog() async {
    final confirmed = await presentDialog(
      title: 'Confirm',
      message: 'Do you want to proceed?',
      confirmLabel: 'Yes',
      cancelLabel: 'No',
    );

    if (confirmed) {
      presentSnackbar('Confirmed!', style: FeedbackStyle.success);
    }
  }

  void triggerSuccessHaptic() => presentHaptic(style: FeedbackStyle.success);

  void triggerErrorHaptic() => presentHaptic(style: FeedbackStyle.error);
}

// ---------------------------------------------------------------------------
// UI
// ---------------------------------------------------------------------------

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _viewModel = HomeViewModel();

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Feedback Kit Example')),
      body: FeedbackBuilder(
        viewModel: _viewModel,
        builder: (context) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text('Clean Architecture (UseCase → Presenter → ViewModel)',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: _viewModel.onSave,
              child: const Text('Save Item (UseCase → Snackbar)'),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: _viewModel.onDelete,
              child: const Text('Delete Item (UseCase → Dialog + Snackbar)'),
            ),
            const SizedBox(height: 24),
            const Text('Snackbars',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: _viewModel.showErrorSnackbar,
              child: const Text('Error Snackbar'),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: _viewModel.showSnackbarWithAction,
              child: const Text('Snackbar with Action'),
            ),
            const SizedBox(height: 24),
            const Text('Toasts',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: _viewModel.showInfoToast,
              child: const Text('Info Toast'),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: _viewModel.showTopToast,
              child: const Text('Top Toast'),
            ),
            const SizedBox(height: 24),
            const Text('Dialogs',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: _viewModel.showConfirmDialog,
              child: const Text('Confirm Dialog'),
            ),
            const SizedBox(height: 24),
            const Text('Haptics (feel on a real device)',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: _viewModel.triggerSuccessHaptic,
              child: const Text('Success Haptic (medium)'),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: _viewModel.triggerErrorHaptic,
              child: const Text('Error Haptic (heavy)'),
            ),
          ],
        ),
      ),
    );
  }
}

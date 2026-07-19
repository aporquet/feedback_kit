/// A Flutter library for managing UI feedback (snackbars, toasts, dialogs)
/// with Clean Architecture support.
///
/// ## Features
///
/// - **Mixin-based**: Add feedback capabilities to ViewModels with mixins
/// - **Zero boilerplate**: `FeedbackBuilder` handles all the display logic
/// - **Configurable**: Centralized theming via `FeedbackScope`
/// - **Custom builders**: Replace default Material UI with your own (Cupertino, custom)
/// - **Clean Architecture**: UseCase → Presenter → ViewModel → FeedbackBuilder
///
/// ## Quick Start
///
/// ### 1. Setup (app-level)
/// ```dart
/// FeedbackScope(
///   config: FeedbackConfig(
///     snackbarConfig: SnackbarConfig(
///       backgroundColors: {
///         FeedbackStyle.success: Colors.green,
///         FeedbackStyle.error: Colors.red,
///       },
///     ),
///   ),
///   child: MaterialApp(...),
/// )
/// ```
///
/// ### 2. UseCase (defines semantic presenter interface)
/// ```dart
/// abstract interface class ISaveItemPresenter {
///   void presentSaveSuccess(String itemName);
///   void presentSaveError(String reason);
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
/// ```
///
/// ### 3. ViewModel (translates semantic calls to feedback)
/// ```dart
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
///
///   @override
///   void presentSaveError(String reason) {
///     presentSnackbar('Error: $reason', style: FeedbackStyle.error);
///   }
/// }
/// ```
///
/// ### 4. Screen (use FeedbackBuilder)
/// ```dart
/// FeedbackBuilder(
///   viewModel: viewModel,
///   builder: (context) => MyContent(),
/// )
/// ```
library feedback_kit;

// Types
export 'src/types/feedback_style.dart';
export 'src/types/feedback_queue.dart';

// Snackbar
export 'src/snackbar/snackbar_request.dart';
export 'src/snackbar/snackbar_config.dart';
export 'src/snackbar/i_snackbar_presenter.dart';
export 'src/snackbar/snackbar_presenter_mixin.dart';

// Toast
export 'src/toast/toast_request.dart';
export 'src/toast/toast_config.dart';
export 'src/toast/i_toast_presenter.dart';
export 'src/toast/toast_presenter_mixin.dart';

// Dialog
export 'src/dialog/dialog_request.dart';
export 'src/dialog/dialog_config.dart';
export 'src/dialog/i_dialog_presenter.dart';
export 'src/dialog/dialog_presenter_mixin.dart';

// Haptic
export 'src/haptic/haptic_impact.dart';
export 'src/haptic/haptic_request.dart';
export 'src/haptic/haptic_config.dart';
export 'src/haptic/i_haptic_presenter.dart';
export 'src/haptic/haptic_presenter_mixin.dart';

// Config (includes SnackbarBuilder, ToastBuilder, DialogBuilder typedefs)
export 'src/config/feedback_config.dart';

// Widgets
export 'src/widgets/feedback_scope.dart';
export 'src/widgets/feedback_builder.dart';

// Default renderers
export 'src/widgets/default_snackbar_renderer.dart';
export 'src/widgets/default_toast_renderer.dart';
export 'src/widgets/default_dialog_renderer.dart';
export 'src/widgets/default_haptic_renderer.dart';

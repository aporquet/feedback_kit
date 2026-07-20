## 0.2.0

- Haptic support with `HapticPresenterMixin` and `HapticConfig` (context-free vibration, keyed by `FeedbackStyle`)
- `HapticTrigger` for custom haptic playback, `HapticConfig.enabled` to disable globally
- `DialogConfig.backgroundColors` is now honored by the default dialog renderer (was previously ignored); unconfigured dialogs keep the theme default

## 0.1.0

- Initial release
- Snackbar support with `SnackbarPresenterMixin` and `SnackbarConfig`
- Toast support with `ToastPresenterMixin` and `ToastConfig`
- Dialog support with `DialogPresenterMixin` and `DialogConfig`
- `FeedbackBuilder` widget for automatic feedback display
- `FeedbackScope` for centralized configuration
- Custom builders (`SnackbarBuilder`, `ToastBuilder`, `DialogBuilder`) for fully customizable UI
- Theme-aware colors with per-style overrides

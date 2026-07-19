import 'package:flutter/foundation.dart';

/// Internal FIFO queue shared by the queue-based presenters
/// (snackbar, toast, haptic).
///
/// Holds pending feedback requests and calls [_onNotify] — typically
/// `ChangeNotifier.notifyListeners` — when the visible item changes, so a
/// listening `FeedbackBuilder` rebuilds and displays it.
///
/// This centralizes the enqueue / dequeue / notification logic that every
/// queue-based presenter mixin used to duplicate. Each mixin keeps its own
/// typed method names and delegates the mechanics here.
class FeedbackQueue<T> {
  FeedbackQueue(this._onNotify);

  final VoidCallback _onNotify;
  final List<T> _items = [];

  /// The request currently waiting to be shown, or null if none.
  T? get pending => _items.isEmpty ? null : _items.first;

  /// Whether a request is waiting to be shown.
  bool get hasPending => _items.isNotEmpty;

  /// Enqueues [item] and notifies listeners.
  void add(T item) {
    _items.add(item);
    _onNotify();
  }

  /// Removes the current item after it has been shown.
  ///
  /// Notifies only when another item remains — this deliberately avoids a
  /// rebuild when the queue becomes empty (a display was just consumed, not
  /// a new one requested).
  void clear() {
    if (_items.isEmpty) return;
    _items.removeAt(0);
    if (_items.isNotEmpty) {
      _onNotify();
    }
  }
}

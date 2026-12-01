import 'package:flutter/foundation.dart';

/// Base class for every MVVM view model.
///
/// View models own all mutable screen state. Views are stateless and only
/// render the state exposed here, forwarding user intent back as method calls.
abstract class ViewModel extends ChangeNotifier {
  final List<String> _messages = <String>[];
  bool _disposed = false;

  bool get isDisposed => _disposed;

  /// Removes and returns the queued one-shot user messages (snack bars).
  ///
  /// Views drain the queue while building and present it after the frame so
  /// messages never trigger navigation or state changes during a build.
  List<String> takeMessages() {
    if (_messages.isEmpty) {
      return const <String>[];
    }
    final result = List<String>.of(_messages);
    _messages.clear();
    return result;
  }

  /// Queues a one-shot message and asks the view to render it.
  @protected
  void showMessage(String message) {
    if (_disposed) {
      return;
    }
    _messages.add(message);
    notifyChanged();
  }

  /// Notifies listeners unless this view model has already been disposed.
  @protected
  void notifyChanged() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

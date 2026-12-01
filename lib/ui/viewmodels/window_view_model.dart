import 'dart:async';

import 'package:window_manager/window_manager.dart';

import 'view_model.dart';

/// State and commands for the frameless window (maximize, drag, resize and
/// the custom title-bar buttons).
class WindowViewModel extends ViewModel with WindowListener {
  WindowViewModel() {
    windowManager.addListener(this);
    unawaited(refreshMaximized());
  }

  bool _maximized = false;

  bool get maximized => _maximized;

  @override
  void onWindowMaximize() {
    _setMaximized(true);
  }

  @override
  void onWindowUnmaximize() {
    _setMaximized(false);
  }

  @override
  void onWindowRestore() {
    unawaited(refreshMaximized());
  }

  Future<void> refreshMaximized() async {
    try {
      final maximized = await windowManager.isMaximized();
      if (!isDisposed) {
        _setMaximized(maximized);
      }
    } on Object {
      // Window manager not available (for example in widget tests).
    }
  }

  Future<void> toggleMaximize() async {
    try {
      if (await windowManager.isMaximized()) {
        await windowManager.unmaximize();
      } else {
        await windowManager.maximize();
      }
      await refreshMaximized();
    } on Object {
      // Ignore window manager failures.
    }
  }

  Future<void> startDragging() async {
    await _run(windowManager.startDragging);
  }

  Future<void> minimize() async {
    await _run(windowManager.minimize);
  }

  Future<void> close() async {
    await _run(windowManager.close);
  }

  Future<void> startResizing(ResizeEdge edge) async {
    if (_maximized) {
      return;
    }
    try {
      await windowManager.startResizing(edge);
    } on Object {
      // Ignore window manager failures.
    }
  }

  Future<void> _run(Future<void> Function() action) async {
    try {
      await action();
    } on Object {
      // Ignore window manager failures.
    }
  }

  void _setMaximized(bool value) {
    if (_maximized == value) {
      return;
    }
    _maximized = value;
    notifyChanged();
  }

  @override
  void dispose() {
    windowManager.removeListener(this);
    super.dispose();
  }
}

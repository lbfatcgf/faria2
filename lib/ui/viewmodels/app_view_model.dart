import 'dart:async';
import 'dart:io';

import 'dart:ui' show AppExitResponse;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:window_manager/window_manager.dart';

import '../../core/app_paths.dart';
import '../../core/app_settings.dart';
import '../../core/localization.dart';
import '../../core/download_manager.dart';
import '../../core/engine_controller.dart';
import '../../core/font_service.dart';
import '../../core/platform_launcher.dart';
import '../../core/tracker_service.dart';
import '../../core/tray_service.dart';
import 'view_model.dart';

/// Application-level view model: bootstraps paths, settings, the aria2 engine,
/// the tray and the desktop window.
///
/// The root widget is stateless and only renders the state exposed here.
class AppViewModel extends ViewModel with WindowListener {
  AppViewModel() {
    _lifecycle = AppLifecycleListener(onExitRequested: _handleExitRequested);
    windowManager.addListener(this);
    unawaited(_configureWindow());
    unawaited(bootstrap());
  }

  late final AppLifecycleListener _lifecycle;

  AppPaths? _paths;
  AppSettings? _settings;
  EngineController? _engine;
  DownloadManager? _downloads;
  TrackerService? _trackerService;
  FontService? _fontService;
  String? _fontFamily;
  TrayService? _tray;
  Timer? _trayTimer;
  final ValueNotifier<int> _addDownloadRequests = ValueNotifier<int>(0);
  String _appliedTrackers = '';
  bool _trayReady = false;
  bool _quitting = false;
  Object? _fatalError;

  AppPaths? get paths => _paths;
  AppSettings? get settings => _settings;
  EngineController? get engine => _engine;
  DownloadManager? get downloads => _downloads;
  TrackerService? get trackerService => _trackerService;
  String? get fontFamily => _fontFamily;
  bool get trayReady => _trayReady;
  Object? get fatalError => _fatalError;

  /// Tray "添加下载" requests; incrementing the notifier opens the add dialog.
  ValueListenable<int> get addDownloadRequests => _addDownloadRequests;

  ThemeMode get themeMode => switch (_settings?.themeMode) {
    AppThemeMode.light => ThemeMode.light,
    AppThemeMode.dark => ThemeMode.dark,
    _ => ThemeMode.system,
  };

  Locale? get locale => switch (_settings?.language) {
    AppLanguage.chinese => const Locale('zh'),
    AppLanguage.english => const Locale('en'),
    _ => null,
  };

  /// Retries the bootstrap after [fatalError] was set.
  void retry() {
    if (isDisposed) {
      return;
    }
    _fatalError = null;
    notifyChanged();
    unawaited(bootstrap());
  }

  Future<void> _configureWindow() async {
    try {
      // Intercept the native close button so faria2 can hide to the tray.
      await windowManager.setPreventClose(true);
    } on Object {
      // Window manager unavailable.
    }
  }

  @override
  void onWindowClose() {
    unawaited(_handleWindowClose());
  }

  Future<void> _handleWindowClose() async {
    if (_quitting) {
      return;
    }
    final minimize = _settings?.minimizeToTray ?? true;
    if (minimize && _trayReady) {
      try {
        await windowManager.hide();
        return;
      } on Object {
        // Fall through to a normal quit.
      }
    }
    await _quit();
  }

  Future<void> _showWindow() async {
    try {
      if (await windowManager.isMinimized()) {
        await windowManager.restore();
      }
      await windowManager.show();
      await windowManager.focus();
    } on Object {
      // Window manager unavailable.
    }
  }

  Future<void> _toggleWindow() async {
    try {
      if (await windowManager.isVisible()) {
        await windowManager.hide();
      } else {
        await _showWindow();
      }
    } on Object {
      // Window manager unavailable.
    }
  }

  Future<void> _quit() async {
    if (_quitting) {
      return;
    }
    _quitting = true;
    _trayTimer?.cancel();
    _trayTimer = null;
    _tray?.dispose();
    _tray = null;
    _trayReady = false;
    _trackerService?.dispose();
    _trackerService = null;
    _downloads?.dispose();
    _downloads = null;
    try {
      await _engine?.shutdown();
    } on Object {
      // Ignore shutdown errors while quitting.
    }
    try {
      await windowManager.setPreventClose(false);
    } on Object {
      // Ignore.
    }
    try {
      await windowManager.destroy();
    } on Object {
      // Ignore.
    }
    // Make sure the process terminates even if the window destroy path fails.
    Timer(const Duration(milliseconds: 800), () => exit(0));
  }

  Future<void> _trayAction(Future<void> Function() action) async {
    try {
      await action();
    } on Object {
      // The engine may not be ready; the tray menu will reflect it later.
    }
    _updateTray();
  }

  void _updateTray() {
    final tray = _tray;
    final engine = _engine;
    final downloads = _downloads;
    if (tray == null || engine == null || downloads == null) {
      return;
    }
    final tasks = downloads.tasks;
    tray.update(
      engineReady: engine.isReady,
      engineStatus: engine.status,
      stat: downloads.globalStat,
      canPause: tasks.any((task) => task.canPause),
      canResume: tasks.any((task) => task.canResume),
    );
  }

  Future<void> _initTray(
    AppPaths paths,
    AppSettings settings,
    DownloadManager downloads,
  ) async {
    final tray = TrayService(
      paths: paths,
      onShowWindow: () => unawaited(_showWindow()),
      onToggleWindow: () => unawaited(_toggleWindow()),
      onAddDownload: () => unawaited(_requestAddDownload()),
      onPauseAll: () => unawaited(_trayAction(downloads.pauseAll)),
      onResumeAll: () => unawaited(_trayAction(downloads.resumeAll)),
      onOpenDownloadFolder: () =>
          unawaited(PlatformLauncher.openDirectory(settings.downloadDir)),
      onQuit: () => unawaited(_quit()),
    );
    final ready = await tray.init();
    if (isDisposed) {
      tray.dispose();
      return;
    }
    if (!ready) {
      debugPrint(appL10n.trayUnavailableLog);
      return;
    }
    _tray = tray;
    _trayReady = true;
    _trayTimer = Timer.periodic(
      const Duration(seconds: 2),
      (_) => _updateTray(),
    );
    _updateTray();
    notifyChanged();
  }

  /// Brings the window to the front and asks the home view model to open its
  /// "新建下载" dialog. Used by the tray menu.
  Future<void> _requestAddDownload() async {
    await _showWindow();
    _addDownloadRequests.value++;
  }

  Future<void> _applyWindowIcon(AppPaths paths) async {
    try {
      final directory = Directory(p.join(paths.cacheDir.path, 'icons'));
      await directory.create(recursive: true);
      final name = Platform.isWindows ? 'app_icon.ico' : 'app_icon.png';
      final file = File(p.join(directory.path, name));
      final data = await rootBundle.load('assets/icons/$name');
      await file.writeAsBytes(
        data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
        flush: true,
      );
      await windowManager.setIcon(file.path);
    } on Object {
      // The window icon is cosmetic.
    }
  }

  Future<void> bootstrap() async {
    if (isDisposed) {
      return;
    }
    _disposeBootstrappedServices();
    _appliedTrackers = '';
    _fatalError = null;
    if (!Platform.isWindows && !Platform.isLinux) {
      _fatalError = UnsupportedError(appL10n.appUnsupportedPlatform);
      notifyChanged();
      return;
    }
    try {
      final paths = await AppPaths.resolve();
      final settings = await AppSettings.load(
        paths.settingsFile,
        defaultDownloadDir: paths.downloadsDir.path,
      );
      final fontService = FontService(cacheDir: paths.cacheDir);
      String? fontFamily;
      try {
        fontFamily = await fontService.resolve(settings);
      } on Object {
        fontFamily = null;
      }
      final engine = EngineController(paths: paths, settings: settings);
      final downloads = DownloadManager();
      final trackerService = TrackerService(settings: settings);
      engine.addListener(() => _handleEngineChange(engine, downloads));
      trackerService.addListener(() => _handleTrackersChanged(trackerService));
      if (isDisposed) {
        engine.dispose();
        downloads.dispose();
        trackerService.dispose();
        return;
      }
      _paths = paths;
      _settings = settings;
      _fontService = fontService;
      _fontFamily = fontFamily;
      _engine = engine;
      _downloads = downloads;
      _trackerService = trackerService;
      notifyChanged();
      if (!settings.startMinimized) {
        await _showWindow();
      }
      await _applyWindowIcon(paths);
      await _initTray(paths, settings, downloads);
      if (isDisposed) {
        return;
      }
      if (settings.startMinimized && !_trayReady) {
        // Never leave the user with no window when the tray is unavailable.
        await _showWindow();
      }
      unawaited(trackerService.refresh());
      await engine.start();
    } on Object catch (error) {
      await _showWindow();
      if (isDisposed) {
        return;
      }
      _fatalError = error;
      notifyChanged();
    }
  }

  void _disposeBootstrappedServices() {
    _trayTimer?.cancel();
    _trayTimer = null;
    _tray?.dispose();
    _tray = null;
    _trayReady = false;
    _trackerService?.dispose();
    _trackerService = null;
    _downloads?.dispose();
    _downloads = null;
    _engine?.dispose();
    _engine = null;
    _fontService = null;
    _fontFamily = null;
    _paths = null;
    _settings = null;
  }

  void _handleEngineChange(EngineController engine, DownloadManager downloads) {
    if (isDisposed) {
      return;
    }
    final rpc = engine.rpc;
    if (rpc != null) {
      if (downloads.rpc != rpc) {
        downloads.bind(rpc);
      }
    } else if (downloads.isBound) {
      downloads.unbind();
    }
    final trackers = _trackerService?.trackers ?? const <String>[];
    downloads.setTrackers(trackers);
    if (engine.isReady) {
      _applyTrackers(engine, trackers);
    } else {
      // Re-apply the trackers after the engine restarts.
      _appliedTrackers = '';
    }
    if (engine.phase == EnginePhase.failed) {
      // Never leave the user with only a hidden window when startup fails.
      unawaited(_showWindow());
    }
    _updateTray();
    notifyChanged();
  }

  void _handleTrackersChanged(TrackerService service) {
    if (isDisposed) {
      return;
    }
    final downloads = _downloads;
    final engine = _engine;
    downloads?.setTrackers(service.trackers);
    if (engine != null && engine.isReady) {
      _applyTrackers(engine, service.trackers);
    }
    notifyChanged();
  }

  void _applyTrackers(EngineController engine, List<String> trackers) {
    final signature = trackers.join(',');
    if (signature == _appliedTrackers) {
      return;
    }
    _appliedTrackers = signature;
    unawaited(engine.applyBittorrentTrackers(trackers));
  }

  /// Persists [next], updates shared state and restarts aria2 when needed.
  Future<void> applySettings(AppSettings next) async {
    final paths = _paths;
    if (paths == null) {
      return;
    }
    await next.save(paths.settingsFile);
    if (isDisposed) {
      return;
    }
    final languageChanged = _settings?.language != next.language;
    final fontChanged =
        _settings?.fontSource != next.fontSource ||
        _settings?.fontFamily != next.fontFamily ||
        _settings?.fontPath != next.fontPath;
    String? fontFamily = _fontFamily;
    if (fontChanged) {
      fontFamily = await _fontService?.resolve(next);
      if (isDisposed) {
        return;
      }
    }
    _settings = next;
    _fontFamily = fontFamily;
    notifyChanged();
    _trackerService?.updateSettings(next);
    if (languageChanged) {
      // Refresh the native tray menu after the next frame, when the active
      // localization has been applied by MaterialApp.builder.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!isDisposed) {
          _updateTray();
        }
      });
    }
    await _engine?.applySettings(next);
  }

  Future<AppExitResponse> _handleExitRequested() async {
    if (_quitting) {
      return AppExitResponse.exit;
    }
    _quitting = true;
    _trayTimer?.cancel();
    _trayTimer = null;
    _tray?.dispose();
    _tray = null;
    _trayReady = false;
    _trackerService?.dispose();
    _trackerService = null;
    _downloads?.dispose();
    _downloads = null;
    await _engine?.shutdown();
    return AppExitResponse.exit;
  }

  @override
  void dispose() {
    windowManager.removeListener(this);
    _lifecycle.dispose();
    _trayTimer?.cancel();
    _tray?.dispose();
    _addDownloadRequests.dispose();
    _trackerService?.dispose();
    _engine?.dispose();
    _downloads?.dispose();
    super.dispose();
  }
}

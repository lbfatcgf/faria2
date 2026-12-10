import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/app_paths.dart';
import '../../core/app_settings.dart';
import '../../core/app_version.dart';
import '../../core/engine_controller.dart';
import '../../core/font_service.dart';
import '../../core/localization.dart';
import '../../core/network_proxy.dart';
import '../../core/shortcut_service.dart';
import '../../core/tracker_service.dart';
import '../../core/update_service.dart';
import 'view_model.dart';

/// Manual update check/install state.
enum UpdateCheckState {
  idle,
  checking,
  upToDate,
  available,
  downloading,
  installing,
  error,
}

/// View model for the settings screen.
///
/// All text controllers, form state and validation live here; the stateless
/// view only renders fields and forwards callbacks.
class SettingsViewModel extends ViewModel {
  SettingsViewModel({
    required AppSettings initial,
    required AppPaths paths,
    required EngineController engine,
    required Future<void> Function(AppSettings) onSaved,
    this.trackerService,
  }) : _initial = initial,
       _paths = paths,
       _engine = engine,
       _onSaved = onSaved {
    _fontService = FontService(cacheDir: paths.cacheDir);
    downloadDir = TextEditingController(text: initial.downloadDir);
    aria2Path = TextEditingController(text: initial.aria2Path);
    rpcPort = TextEditingController(
      text: initial.rpcPort == 0 ? '' : '${initial.rpcPort}',
    );
    rpcSecret = TextEditingController(text: initial.rpcSecret);
    speedLimit = TextEditingController(text: initial.speedLimit);
    proxyUrl = TextEditingController(text: initial.proxyUrl);
    manualTrackers = TextEditingController(
      text: initial.manualTrackers.join('\n'),
    );
    newTrackerUrl = TextEditingController();
    fontFile = TextEditingController(text: initial.fontPath);
    _trackerUrls = List<String>.of(initial.trackerUrls);
    _useProxy = initial.useProxy;
    _maxConcurrentDownloads = initial.maxConcurrentDownloads;
    _maxConnectionPerServer = initial.maxConnectionPerServer;
    _split = initial.split;
    _themeMode = initial.themeMode;
    _language = initial.language;
    _fontSource = initial.fontSource;
    _fontFamily = initial.fontFamily;
    _fontPath = initial.fontPath;
    _minimizeToTray = initial.minimizeToTray;
    _startMinimized = initial.startMinimized;
    _engine.addListener(_handleExternalChange);
    trackerService?.addListener(_handleExternalChange);
    if (_fontSource == AppFontSource.system) {
      unawaited(_loadSystemFonts());
    }
    unawaited(_refreshFontPreview());
  }

  final AppSettings _initial;
  final AppPaths _paths;
  final EngineController _engine;
  late final FontService _fontService;
  final Future<void> Function(AppSettings) _onSaved;
  final TrackerService? trackerService;

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  late final TextEditingController downloadDir;
  late final TextEditingController aria2Path;
  late final TextEditingController rpcPort;
  late final TextEditingController rpcSecret;
  late final TextEditingController speedLimit;
  late final TextEditingController proxyUrl;
  late final TextEditingController manualTrackers;
  late final TextEditingController newTrackerUrl;
  late final TextEditingController fontFile;

  late List<String> _trackerUrls;
  late bool _useProxy;
  late int _maxConcurrentDownloads;
  late int _maxConnectionPerServer;
  late int _split;
  late AppThemeMode _themeMode;
  late AppLanguage _language;
  late AppFontSource _fontSource;
  late String _fontFamily;
  late String _fontPath;
  List<String> _systemFonts = const <String>[];
  String? _previewFontFamily;
  bool _fontListLoading = false;
  bool _creatingShortcuts = false;
  UpdateCheckState _updateState = UpdateCheckState.idle;
  AppRelease? _availableUpdate;
  String? _updateError;
  double _updateProgress = 0;
  late bool _minimizeToTray;
  late bool _startMinimized;
  bool _saving = false;

  AppPaths get paths => _paths;
  EngineController get engine => _engine;
  bool get saving => _saving;
  bool get useProxy => _useProxy;
  int get maxConcurrentDownloads => _maxConcurrentDownloads;
  int get maxConnectionPerServer => _maxConnectionPerServer;
  int get split => _split;
  AppThemeMode get themeMode => _themeMode;
  AppLanguage get language => _language;
  AppFontSource get fontSource => _fontSource;
  String get fontFamily => _fontFamily;
  String get fontPath => _fontPath;
  List<String> get systemFonts => _systemFonts;
  bool get fontListLoading => _fontListLoading;
  String? get previewFontFamily => _previewFontFamily;
  UpdateCheckState get updateState => _updateState;
  AppRelease? get availableUpdate => _availableUpdate;
  String? get updateError => _updateError;
  double get updateProgress => _updateProgress;
  bool get creatingShortcuts => _creatingShortcuts;
  bool get updateBusy =>
      _updateState == UpdateCheckState.checking ||
      _updateState == UpdateCheckState.downloading ||
      _updateState == UpdateCheckState.installing;
  bool get minimizeToTray => _minimizeToTray;
  bool get startMinimized => _startMinimized;
  List<String> get trackerUrls => List<String>.unmodifiable(_trackerUrls);

  bool get isLoadingTrackers => trackerService?.isLoading ?? false;
  String? get trackerError => trackerService?.lastError;
  DateTime? get trackerLastUpdated => trackerService?.lastUpdated;
  int get trackerCount => trackerService?.trackerCount ?? 0;
  int get urlTrackerCount => trackerService?.urlTrackerCount ?? 0;
  int get manualTrackerCount => trackerService?.manualTrackerCount ?? 0;

  void _handleExternalChange() => notifyChanged();

  void setThemeMode(AppThemeMode value) {
    _themeMode = value;
    notifyChanged();
  }

  void setLanguage(AppLanguage value) {
    _language = value;
    notifyChanged();
  }

  void setFontSource(AppFontSource value) {
    if (_fontSource == value) {
      return;
    }
    _fontSource = value;
    if (value == AppFontSource.system &&
        _systemFonts.isEmpty &&
        !_fontListLoading) {
      unawaited(_loadSystemFonts());
    }
    if (value == AppFontSource.defaultFont) {
      _previewFontFamily = null;
    }
    notifyChanged();
    unawaited(_refreshFontPreview());
  }

  void setSystemFont(String? value) {
    _fontFamily = value ?? '';
    notifyChanged();
    unawaited(_refreshFontPreview());
  }

  Future<bool> setFontFile(String path) async {
    final family = await _fontService.loadFontFile(path);
    if (isDisposed) {
      return false;
    }
    if (family == null) {
      showMessage(appL10n.fontLoadFailed(path));
      return false;
    }
    _fontPath = path;
    fontFile.text = path;
    _previewFontFamily = family;
    notifyChanged();
    return true;
  }

  void setMinimizeToTray(bool value) {
    _minimizeToTray = value;
    notifyChanged();
  }

  void setStartMinimized(bool value) {
    _startMinimized = value;
    notifyChanged();
  }

  void setUseProxy(bool value) {
    _useProxy = value;
    notifyChanged();
  }

  void setMaxConcurrentDownloads(int value) {
    _maxConcurrentDownloads = value;
    notifyChanged();
  }

  void setMaxConnectionPerServer(int value) {
    _maxConnectionPerServer = value;
    notifyChanged();
  }

  void setSplit(int value) {
    _split = value;
    notifyChanged();
  }

  void setDownloadDir(String value) {
    downloadDir.text = value;
  }

  void setAria2Path(String value) {
    aria2Path.text = value;
  }

  /// Validates the form, persists settings and returns true on success.
  Future<bool> save() async {
    final form = formKey.currentState;
    if (form == null || !form.validate()) {
      showMessage(appL10n.checkFormFields);
      return false;
    }
    if (_useProxy && NetworkProxy.normalize(proxyUrl.text) == null) {
      showMessage(appL10n.proxyInvalid);
      return false;
    }
    for (final tracker in _parseTrackerLines(manualTrackers.text)) {
      if (!TrackerService.isTrackerUrl(tracker)) {
        showMessage(appL10n.invalidTracker(tracker));
        return false;
      }
    }
    if (_fontSource == AppFontSource.system) {
      if (_fontFamily.trim().isEmpty) {
        showMessage(appL10n.selectSystemFontFirst);
        return false;
      }
      if (await _fontService.loadSystemFont(_fontFamily) == null) {
        showMessage(appL10n.fontLoadFailed(_fontFamily));
        return false;
      }
    }
    if (_fontSource == AppFontSource.file) {
      if (_fontPath.trim().isEmpty) {
        showMessage(appL10n.selectFontFileFirst);
        return false;
      }
      if (!File(_fontPath).existsSync()) {
        showMessage(appL10n.fontFileMissing(_fontPath));
        return false;
      }
      if (await _fontService.loadFontFile(_fontPath) == null) {
        showMessage(appL10n.fontLoadFailed(_fontPath));
        return false;
      }
    }
    _saving = true;
    notifyChanged();
    final updated = _initial.copyWith(
      downloadDir: downloadDir.text.trim(),
      aria2Path: aria2Path.text.trim(),
      rpcPort: int.tryParse(rpcPort.text.trim()) ?? 0,
      rpcSecret: rpcSecret.text.trim(),
      speedLimit: speedLimit.text.trim(),
      maxConcurrentDownloads: _maxConcurrentDownloads,
      maxConnectionPerServer: _maxConnectionPerServer,
      split: _split,
      themeMode: _themeMode,
      language: _language,
      fontSource: _fontSource,
      fontFamily: _fontFamily,
      fontPath: _fontPath,
      minimizeToTray: _minimizeToTray,
      startMinimized: _startMinimized,
      useProxy: _useProxy,
      proxyUrl: proxyUrl.text.trim().isEmpty
          ? defaultProxyAddress
          : proxyUrl.text.trim(),
      trackerUrls: List<String>.unmodifiable(_trackerUrls),
      manualTrackers: _parseTrackerLines(manualTrackers.text),
    );
    try {
      await _onSaved(updated);
      return true;
    } on Object catch (error) {
      showMessage(appL10n.settingsSaveFailed('$error'));
      return false;
    } finally {
      _saving = false;
      notifyChanged();
    }
  }

  Future<void> reinstall() async {
    try {
      await _engine.reinstall();
      showMessage(appL10n.aria2Reinstalled);
    } on Object catch (error) {
      showMessage(appL10n.reinstallFailed('$error'));
    }
  }

  Future<void> restartEngine() async {
    try {
      await _engine.restart();
    } on Object catch (error) {
      showMessage(appL10n.operationFailed('$error'));
    }
  }

  Future<void> copyRpcSecret() async {
    final secret = rpcSecret.text.trim();
    if (secret.isEmpty) {
      showMessage(appL10n.rpcKeyDisabledMessage);
      return;
    }
    await copyText(secret, appL10n.rpcKeyCopied);
  }

  void regenerateRpcSecret() {
    rpcSecret.text = AppSettings.generateSecret();
    showMessage(appL10n.rpcKeyRegenerated);
  }

  Future<void> copyRpcInfo() async {
    if (_engine.rpcPort == 0) {
      showMessage(appL10n.engineNotStartedNoRpc);
      return;
    }
    final secret = _engine.settings.rpcSecret;
    final info = <String>[
      'WebSocket: ws://127.0.0.1:${_engine.rpcPort}/jsonrpc',
      'HTTP: http://127.0.0.1:${_engine.rpcPort}/jsonrpc',
      secret.isEmpty
          ? appL10n.rpcKeyDisabledLabel
          : appL10n.rpcKeyLabel(secret),
    ].join('\n');
    await copyText(info, appL10n.rpcInfoCopied);
  }

  Future<void> copyText(String text, String message) async {
    await Clipboard.setData(ClipboardData(text: text));
    showMessage(message);
  }

  void addTrackerUrl() {
    final value = newTrackerUrl.text.trim();
    final uri = Uri.tryParse(value);
    if (value.isEmpty ||
        uri == null ||
        (uri.scheme != 'http' && uri.scheme != 'https') ||
        uri.host.isEmpty) {
      showMessage(appL10n.invalidSubscriptionUrl);
      return;
    }
    if (TrackerService.defaultUrls.contains(value) ||
        _trackerUrls.contains(value)) {
      showMessage(appL10n.subscriptionExists);
      return;
    }
    _trackerUrls = <String>[..._trackerUrls, value];
    newTrackerUrl.clear();
    notifyChanged();
  }

  void removeTrackerUrl(String url) {
    _trackerUrls = _trackerUrls.where((item) => item != url).toList();
    notifyChanged();
  }

  Future<void> refreshTrackers() async {
    await trackerService?.refresh();
  }

  String? validateDownloadDir(String? value) {
    if (value == null || value.trim().isEmpty) {
      return appL10n.validateDownloadDirRequired;
    }
    return null;
  }

  String? validateAria2Path(String? value) {
    final path = value?.trim() ?? '';
    if (path.isEmpty) {
      return null;
    }
    if (!File(path).existsSync()) {
      return appL10n.validateFileNotFound;
    }
    return null;
  }

  String? validateSpeedLimit(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return null;
    }
    if (!RegExp(
      r'^[0-9]+(\.[0-9]+)?[KMG]?$',
      caseSensitive: false,
    ).hasMatch(text)) {
      return appL10n.validateSpeedLimit;
    }
    return null;
  }

  String? validateRpcPort(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return null;
    }
    final port = int.tryParse(text);
    if (port == null || port < 0 || port > 65535) {
      return appL10n.validateRpcPort;
    }
    return null;
  }

  String? validateProxyUrl(String? value) {
    if (!_useProxy) {
      return null;
    }
    if (NetworkProxy.normalize(value ?? '') == null) {
      return appL10n.validateProxy;
    }
    return null;
  }

  String? validateManualTrackers(String? value) {
    for (final line in (value ?? '').split(RegExp(r'[\r\n]+'))) {
      final tracker = line.trim();
      if (tracker.isEmpty) {
        continue;
      }
      if (!TrackerService.isTrackerUrl(tracker)) {
        return appL10n.invalidTracker(tracker);
      }
    }
    return null;
  }

  List<String> _parseTrackerLines(String text) {
    final result = <String>[];
    final seen = <String>{};
    for (final line in text.split(RegExp(r'[\r\n]+'))) {
      final value = line.trim();
      if (value.isEmpty || !seen.add(value)) {
        continue;
      }
      result.add(value);
    }
    return List<String>.unmodifiable(result);
  }

  Future<void> _loadSystemFonts() async {
    if (_fontListLoading) {
      return;
    }
    _fontListLoading = true;
    notifyChanged();
    try {
      final fonts = await Future<List<String>>(() => _fontService.systemFonts);
      if (isDisposed) {
        return;
      }
      _systemFonts = fonts;
    } on Object {
      _systemFonts = const <String>[];
    }
    if (isDisposed) {
      return;
    }
    _fontListLoading = false;
    notifyChanged();
  }

  Future<void> createShortcuts() async {
    if (_creatingShortcuts) {
      return;
    }
    _creatingShortcuts = true;
    notifyChanged();
    try {
      await ShortcutService(supportDir: _paths.supportDir).createShortcuts();
      showMessage(appL10n.shortcutsCreated);
    } on Object catch (error) {
      showMessage(appL10n.shortcutsFailed('$error'));
    } finally {
      if (!isDisposed) {
        _creatingShortcuts = false;
        notifyChanged();
      }
    }
  }

  NetworkProxy _updateProxy() {
    return NetworkProxy(enabled: _useProxy, address: proxyUrl.text.trim());
  }

  /// Checks GitHub only when the user explicitly asks.
  Future<void> checkForUpdates() async {
    if (updateBusy) {
      return;
    }
    _updateState = UpdateCheckState.checking;
    _availableUpdate = null;
    _updateError = null;
    _updateProgress = 0;
    notifyChanged();
    try {
      final release = await UpdateService(
        cacheDir: _paths.cacheDir,
      ).checkForUpdates(currentVersion: appVersion, proxy: _updateProxy());
      if (isDisposed) {
        return;
      }
      _availableUpdate = release;
      _updateState = release == null
          ? UpdateCheckState.upToDate
          : UpdateCheckState.available;
    } on Object catch (error) {
      if (isDisposed) {
        return;
      }
      _updateState = UpdateCheckState.error;
      _updateError = '$error';
    }
    notifyChanged();
  }

  /// Downloads, stages and installs the available update, then exits.
  Future<void> installUpdate() async {
    final release = _availableUpdate;
    if (release == null || updateBusy) {
      return;
    }
    _updateState = UpdateCheckState.downloading;
    _updateProgress = 0;
    _updateError = null;
    notifyChanged();
    try {
      await UpdateService(cacheDir: _paths.cacheDir).downloadAndInstall(
        release,
        proxy: _updateProxy(),
        onProgress: (progress) {
          if (isDisposed) {
            return;
          }
          _updateProgress = progress;
          notifyChanged();
        },
      );
      if (!isDisposed) {
        _updateState = UpdateCheckState.installing;
        notifyChanged();
        await Future<void>.delayed(const Duration(milliseconds: 500));
      }
      exit(0);
    } on Object catch (error) {
      if (isDisposed) {
        return;
      }
      _updateState = UpdateCheckState.error;
      _updateError = '$error';
      notifyChanged();
    }
  }

  Future<void> _refreshFontPreview() async {
    final source = _fontSource;
    final family = _fontFamily;
    final path = _fontPath;
    String? preview;
    if (source == AppFontSource.system) {
      preview = await _fontService.loadSystemFont(family);
    } else if (source == AppFontSource.file) {
      preview = await _fontService.loadFontFile(path);
    }
    if (isDisposed ||
        source != _fontSource ||
        family != _fontFamily ||
        path != _fontPath) {
      return;
    }
    _previewFontFamily = preview;
    notifyChanged();
  }

  @override
  void dispose() {
    _engine.removeListener(_handleExternalChange);
    trackerService?.removeListener(_handleExternalChange);
    downloadDir.dispose();
    aria2Path.dispose();
    rpcPort.dispose();
    rpcSecret.dispose();
    speedLimit.dispose();
    proxyUrl.dispose();
    manualTrackers.dispose();
    newTrackerUrl.dispose();
    fontFile.dispose();
    super.dispose();
  }
}

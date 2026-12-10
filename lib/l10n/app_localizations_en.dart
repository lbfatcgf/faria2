// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get retry => 'Retry';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get delete => 'Delete';

  @override
  String get settings => 'Settings';

  @override
  String get close => 'Close';

  @override
  String get minimize => 'Minimize';

  @override
  String get maximize => 'Maximize';

  @override
  String get restore => 'Restore';

  @override
  String get unknown => 'Unknown';

  @override
  String get unknownError => 'Unknown error';

  @override
  String get idle => 'Idle';

  @override
  String get running => 'Running';

  @override
  String get notFound => 'Not found';

  @override
  String get enabled => 'Enabled';

  @override
  String get disabled => 'Disabled';

  @override
  String get appInitializing => 'Initializing download engine…';

  @override
  String get appStartupFailed => 'faria2 could not start';

  @override
  String get appUnsupportedPlatform =>
      'faria2 currently supports Windows and Linux only.';

  @override
  String get trayUnavailableLog =>
      'System tray is unavailable; closing the window will quit faria2.';

  @override
  String get downloadList => 'Downloads';

  @override
  String get openDownloadFolder => 'Open download folder';

  @override
  String get pauseAll => 'Pause all';

  @override
  String get resumeAll => 'Resume all';

  @override
  String get clearCompleted => 'Clear completed';

  @override
  String get newDownload => 'New download';

  @override
  String get noDownloadsTitle => 'No downloads yet';

  @override
  String get noDownloadsHint =>
      'Click \"New download\" to add HTTP/HTTPS/FTP, magnet links, or torrent files.';

  @override
  String get removeAndDeleteFilesTitle => 'Remove and delete files?';

  @override
  String get engineNotReady =>
      'The aria2 engine is not ready yet. Please try again shortly.';

  @override
  String unrecognizedInput(String input) {
    return 'Unrecognized link or file: $input';
  }

  @override
  String tasksAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Added $count tasks',
      one: 'Added 1 task',
    );
    return '$_temp0';
  }

  @override
  String addFailed(String error) {
    return 'Failed to add: $error';
  }

  @override
  String get copiedDownloadLink => 'Download link copied';

  @override
  String get taskRemoved => 'Task removed';

  @override
  String taskRemovedWithFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Removed the task and deleted $count files',
      one: 'Removed the task and deleted 1 file',
    );
    return '$_temp0';
  }

  @override
  String operationFailed(String error) {
    return 'Operation failed: $error';
  }

  @override
  String get pausedAll => 'All tasks paused';

  @override
  String get resumedAll => 'All tasks resumed';

  @override
  String get clearedCompleted => 'Completed records cleared';

  @override
  String deleteAllFilesConfirm(int count, String name) {
    return 'This will delete all $count files of \"$name\". This cannot be undone.';
  }

  @override
  String deleteFileConfirm(String name) {
    return 'This will delete the downloaded file for \"$name\". This cannot be undone.';
  }

  @override
  String get taskStateMetadata => 'Fetching metadata';

  @override
  String get taskStateDownloading => 'Downloading';

  @override
  String get taskStateWaiting => 'Waiting';

  @override
  String get taskStatePaused => 'Paused';

  @override
  String get taskStateComplete => 'Completed';

  @override
  String get taskStateError => 'Error';

  @override
  String get taskStateRemoved => 'Removed';

  @override
  String get taskStateUnknown => 'Unknown state';

  @override
  String get moreActions => 'More actions';

  @override
  String get parsingMagnet => 'Resolving magnet link and fetching file list…';

  @override
  String downloadFailedWithCode(String code) {
    return 'Download failed (error code $code)';
  }

  @override
  String completedWithSize(String size) {
    return 'Completed · $size';
  }

  @override
  String remainingTime(String time) {
    return 'Remaining $time';
  }

  @override
  String connections(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count connections',
      one: '1 connection',
    );
    return '$_temp0';
  }

  @override
  String get resume => 'Resume';

  @override
  String get pause => 'Pause';

  @override
  String get openContainingFolder => 'Open containing folder';

  @override
  String get openFile => 'Open file';

  @override
  String get copyDownloadLink => 'Copy download link';

  @override
  String get removeTask => 'Remove task';

  @override
  String get removeTaskWithFiles => 'Remove and delete files';

  @override
  String get unnamedFile => 'Unnamed file';

  @override
  String activeWaiting(int active, int waiting) {
    return 'Active $active · Waiting $waiting';
  }

  @override
  String get closeToTray => 'Close (minimize to tray)';

  @override
  String transferSummary(String speed, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count active',
      one: '1 active',
    );
    return '↓ $speed · $_temp0';
  }

  @override
  String get engineBootstrapFailedTitle => 'Download engine failed to start';

  @override
  String get enginePreparingTitle => 'Preparing download engine';

  @override
  String get engineFirstStartHint =>
      'The aria2 engine will be downloaded to the faria2 cache on first start. Keep your network connection available.';

  @override
  String engineProgressPercent(int percent) {
    return '$percent% completed';
  }

  @override
  String get engineInstallHint =>
      'faria2 installs aria2 in its cache directory. If the network is unavailable, you can point to an existing aria2c in Settings.';

  @override
  String get retryStart => 'Retry start';

  @override
  String get reinstallAria2 => 'Reinstall aria2';

  @override
  String get openCacheDirectory => 'Open cache directory';

  @override
  String get viewLog => 'View log';

  @override
  String cacheDirectory(String path) {
    return 'Cache directory: $path';
  }

  @override
  String get downloadSection => 'Downloads';

  @override
  String get defaultDownloadDir => 'Default download directory';

  @override
  String get chooseFolder => 'Choose folder';

  @override
  String get interfaceTheme => 'Appearance';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get languageLabel => 'Language';

  @override
  String get languageSystem => 'System';

  @override
  String get languageChinese => '中文';

  @override
  String get languageEnglish => 'English';

  @override
  String get windowTraySection => 'Window & tray';

  @override
  String get startMinimizedTitle => 'Start minimized to tray';

  @override
  String get startMinimizedSubtitle =>
      'The main window is hidden at startup and can be shown from the tray menu; it is shown automatically when the tray is unavailable.';

  @override
  String get minimizeToTrayTitle => 'Minimize to tray when closing the window';

  @override
  String get minimizeToTraySubtitle =>
      'Downloads continue in the background; use the tray menu to reopen the window, pause tasks, or quit.';

  @override
  String get trayHint =>
      'The tray icon depends on desktop support (GNOME needs the AppIndicator extension). When the tray is unavailable, closing the window quits the app.';

  @override
  String get aria2EngineSection => 'aria2 engine';

  @override
  String get aria2cPathOptional => 'aria2c path (optional)';

  @override
  String get aria2cPathHint =>
      'Leave empty to let faria2 locate or install aria2';

  @override
  String get chooseAria2c => 'Choose aria2c';

  @override
  String get restartEngine => 'Restart engine';

  @override
  String get connectionSpeedSection => 'Connections & speed';

  @override
  String get maxConcurrentDownloadsLabel => 'Max concurrent downloads';

  @override
  String get maxConcurrentDownloadsDescription =>
      'Number of downloads running at the same time';

  @override
  String get maxConnectionsPerServerLabel => 'Connections per server';

  @override
  String get maxConnectionsPerServerDescription =>
      'Maximum connections allowed per server';

  @override
  String get splitLabel => 'Split count';

  @override
  String get splitDescription => 'Number of segments per file';

  @override
  String get speedLimitOptional => 'Global speed limit (optional)';

  @override
  String get speedLimitHint => 'e.g. 1M, 500K; leave empty for unlimited';

  @override
  String get rpcPortLabel => 'aria2 RPC port';

  @override
  String get rpcPortHint =>
      'Leave empty or 0 to prefer 16800, falling back to a free port when occupied';

  @override
  String get rpcSecretOptional => 'RPC key (optional)';

  @override
  String get rpcSecretHint => 'Leave empty to disable the key';

  @override
  String get rpcSecretHelper =>
      'aria2 RPC only listens on 127.0.0.1; any local program can call it when the key is empty.';

  @override
  String get copyKey => 'Copy key';

  @override
  String get regenerate => 'Regenerate';

  @override
  String get networkProxySection => 'Network proxy';

  @override
  String get useProxyTitle => 'Use network proxy';

  @override
  String get useProxySubtitle =>
      'Both aria2c and faria2 requests go through this proxy';

  @override
  String get proxyAddressLabel => 'Proxy address';

  @override
  String get proxyAddressHint => '127.0.0.1:7890';

  @override
  String get proxyAddressHelper =>
      'Supports host:port or http://host:port; SOCKS and authenticated proxies are not supported.';

  @override
  String get defaultSubscriptionLinks => 'Default subscription URLs';

  @override
  String get extraSubscriptionLinks => 'Additional subscription URLs';

  @override
  String get noExtraLinks => 'No additional URLs';

  @override
  String get deleteLink => 'Delete URL';

  @override
  String get addSubscriptionLink => 'Add subscription URL';

  @override
  String get addSubscriptionLinkHint => 'https://example.com/trackers.txt';

  @override
  String get addLink => 'Add URL';

  @override
  String get manualTracker => 'Manual trackers';

  @override
  String get manualTrackerHint =>
      'udp://tracker.example.com:6969/announce\nOne per line';

  @override
  String get manualTrackerHelp =>
      'Manual trackers are merged and de-duplicated with subscription results; they never replace or affect subscription results.';

  @override
  String get aboutSection => 'About';

  @override
  String get aboutDescription =>
      'faria2 is a cross-platform downloader based on aria2. It looks for aria2c on startup; if none is found, it downloads aria2 for the current OS, installs it in the faria2 cache, and starts aria2c in local RPC mode.';

  @override
  String cacheConfigDirs(String cache, String support) {
    return 'Cache: $cache\nConfig: $support';
  }

  @override
  String get licenseDescription =>
      'faria2 is released under the MIT License.\naria2 is GPLv2 software, downloaded by faria2 from official release channels at runtime and not distributed with the app.';

  @override
  String get openSourceLicenses => 'Open-source licenses';

  @override
  String get reinstallConfirmTitle => 'Reinstall aria2?';

  @override
  String get reinstallConfirmBody =>
      'The aria2 engine in the default cache directory will be deleted and downloaded again on the next start. A manually specified aria2c path will also be cleared.';

  @override
  String get reinstall => 'Reinstall';

  @override
  String get executable => 'Executable';

  @override
  String get source => 'Source';

  @override
  String get rpcPortInfo => 'RPC port';

  @override
  String get rpcAuth => 'RPC authentication';

  @override
  String get rpcAuthDisabled => 'Disabled (no key)';

  @override
  String get rpcAuthEnabled => 'Enabled';

  @override
  String get copyConnectionInfo => 'Copy connection info';

  @override
  String get rpcNoKeyHint =>
      'External programs can connect directly; RPC listens on 127.0.0.1 only.';

  @override
  String get rpcKeyHint =>
      'External programs must pass token:<RPC key> as the first JSON-RPC parameter.';

  @override
  String get engineDirectory => 'Engine directory';

  @override
  String skippedCandidates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Skipped $count aria2c candidates that could not run',
      one: 'Skipped 1 aria2c candidate that could not run',
    );
    return '$_temp0';
  }

  @override
  String trackerSummary(int total, int url, int manual) {
    return 'Merged $total trackers ($url from subscriptions + $manual manual)';
  }

  @override
  String trackerLastUpdated(String time) {
    return 'Last updated: $time';
  }

  @override
  String get refreshTracker => 'Refresh trackers';

  @override
  String get proxyInvalid =>
      'Invalid proxy address. Use host:port or http://host:port';

  @override
  String invalidTracker(String tracker) {
    return 'Invalid tracker: $tracker';
  }

  @override
  String settingsSaveFailed(String error) {
    return 'Save failed: $error';
  }

  @override
  String get aria2Reinstalled => 'aria2 reinstalled';

  @override
  String reinstallFailed(String error) {
    return 'Reinstall failed: $error';
  }

  @override
  String get rpcKeyDisabledMessage => 'RPC key is currently disabled';

  @override
  String get rpcKeyCopied => 'RPC key copied';

  @override
  String get rpcKeyRegenerated =>
      'A new RPC key was generated. Save to apply it.';

  @override
  String get engineNotStartedNoRpc =>
      'The engine is not running; no RPC connection information is available.';

  @override
  String get rpcKeyDisabledLabel => 'RPC key: disabled';

  @override
  String rpcKeyLabel(String secret) {
    return 'RPC key: $secret';
  }

  @override
  String get rpcInfoCopied => 'RPC connection information copied';

  @override
  String get invalidSubscriptionUrl =>
      'Enter a valid http/https subscription URL';

  @override
  String get subscriptionExists => 'This subscription URL already exists';

  @override
  String get validateDownloadDirRequired =>
      'Enter the default download directory';

  @override
  String get validateFileNotFound => 'File does not exist';

  @override
  String get validateSpeedLimit => 'Invalid format, for example 1M or 500K';

  @override
  String get validateRpcPort =>
      'Port must be between 0 and 65535 (0 means automatic)';

  @override
  String get validateProxy => 'Enter host:port or http://host:port';

  @override
  String get downloadLinksLabel => 'Download links';

  @override
  String get downloadLinksHint =>
      'One link per line. Supports HTTP/HTTPS/FTP/Magnet\nLocal .torrent file paths are also accepted';

  @override
  String get chooseTorrentFile => 'Choose torrent file';

  @override
  String get supportedFormatsHint =>
      'Supports HTTP, HTTPS, FTP, magnet links, and .torrent/.metalink files.';

  @override
  String get saveDirectoryLabel => 'Save to';

  @override
  String get saveFileNameOptional => 'File name (optional)';

  @override
  String get saveFileNameHint => 'Only applies to a single link';

  @override
  String get startDownload => 'Start download';

  @override
  String get enterLinkOrTorrent =>
      'Enter download links, or select a .torrent / .metalink file.';

  @override
  String get enterSaveDirectory => 'Enter the save directory.';

  @override
  String get selectFile => 'Select file';

  @override
  String get selectFolder => 'Select folder';

  @override
  String get upOneLevel => 'Parent folder';

  @override
  String get refresh => 'Refresh';

  @override
  String get useThisFolder => 'Use this folder';

  @override
  String get selectThisFolder => 'Select this folder';

  @override
  String get noEntries => 'No items available';

  @override
  String cannotReadFolder(String error) {
    return 'Cannot read folder: $error';
  }

  @override
  String get aria2SourceCustom => 'User specified';

  @override
  String get aria2SourceCache => 'faria2 cache';

  @override
  String get aria2SourceSystem => 'System PATH';

  @override
  String durationDays(int days, String hours, String minutes) {
    return '${days}d $hours:$minutes';
  }

  @override
  String get engineNotStarted => 'Not started';

  @override
  String get enginePreparingSearch => 'Locating aria2c…';

  @override
  String engineDownloadingMissing(String version) {
    return 'aria2c was not found. Downloading aria2 $version for this system…';
  }

  @override
  String engineDownloadingBroken(String version) {
    return 'Existing aria2c cannot run. Downloading aria2 $version for this system…';
  }

  @override
  String engineDownloading(String version) {
    return 'Downloading aria2 $version…';
  }

  @override
  String engineDownloadingReceived(String version, String received) {
    return 'Downloading aria2 $version… ($received)';
  }

  @override
  String engineDownloadingProgress(
    String version,
    String received,
    String total,
  ) {
    return 'Downloading aria2 $version… $received / $total';
  }

  @override
  String get engineExtracting => 'Extracting aria2…';

  @override
  String get engineVerifying => 'Verifying aria2…';

  @override
  String engineInstalled(String version) {
    return 'aria2 $version is ready';
  }

  @override
  String get engineStarting => 'Starting aria2c…';

  @override
  String engineReady(String version) {
    return 'aria2c $version is ready';
  }

  @override
  String get engineStartFailed => 'aria2c failed to start';

  @override
  String get engineStopped => 'Stopped';

  @override
  String get engineExited => 'aria2c exited';

  @override
  String engineExitedUnexpectedly(int code) {
    return 'aria2c exited unexpectedly (code $code).';
  }

  @override
  String engineProbeFailures(String details) {
    return 'The following aria2c binaries were found but cannot run:\n$details';
  }

  @override
  String engineProbeEntry(String path, String source, String detail) {
    return '$path ($source): $detail';
  }

  @override
  String engineGenericError(String error) {
    return 'Error starting aria2c: $error';
  }

  @override
  String get engineCannotRun => 'Cannot run';

  @override
  String engineStartTimeout(int port) {
    return 'aria2c did not become reachable on local RPC port $port in time.';
  }

  @override
  String engineProxyInvalid(String address) {
    return 'Invalid network proxy: $address';
  }

  @override
  String get engineProxyInvalidDetail =>
      'Use host:port or http://host:port; SOCKS and authenticated proxies are not supported.';

  @override
  String aria2Downloading(String version) {
    return 'Downloading aria2 $version…';
  }

  @override
  String aria2DownloadingReceived(String version, String received) {
    return 'Downloading aria2 $version… ($received)';
  }

  @override
  String aria2DownloadingProgress(
    String version,
    String received,
    String total,
  ) {
    return 'Downloading aria2 $version… $received / $total';
  }

  @override
  String get aria2Extracting => 'Extracting aria2…';

  @override
  String get aria2Verifying => 'Verifying aria2…';

  @override
  String aria2Installed(String version) {
    return 'aria2 $version is ready';
  }

  @override
  String aria2ProbeFailed(String detail) {
    return 'The downloaded aria2c cannot run; it may not match this system.\n$detail';
  }

  @override
  String aria2InstalledProbeFailed(String path, String detail) {
    return 'aria2c cannot run after installation: $path\n$detail';
  }

  @override
  String aria2InstallFailed(String url) {
    return 'Failed to install aria2 (source: $url). Check the network connection and try again.';
  }

  @override
  String get aria2ArchiveInvalid => 'Cannot parse the aria2 archive.';

  @override
  String aria2ArchiveMissingBinary(String binary) {
    return '$binary was not found in the archive.';
  }

  @override
  String aria2ArchiveEmptyBinary(String binary) {
    return '$binary in the archive is empty.';
  }

  @override
  String get aria2ChmodFailed => 'Cannot make aria2c executable.';

  @override
  String get rpcClientClosed => 'RPC client is closed';

  @override
  String get rpcTimeout => 'Connecting to aria2 timed out';

  @override
  String rpcConnectionFailed(String message) {
    return 'Cannot connect to aria2: $message';
  }

  @override
  String rpcHttpStatus(int status) {
    return 'aria2 RPC returned HTTP $status';
  }

  @override
  String get rpcInvalidResponse => 'Cannot parse aria2 response';

  @override
  String get rpcInvalidResponseBody => 'aria2 returned an invalid response';

  @override
  String get rpcCallFailed => 'aria2 call failed';

  @override
  String get rpcNoVersion => 'aria2 did not return version information';

  @override
  String get rpcNoTaskStatus => 'aria2 did not return task status';

  @override
  String fileNotFound(String path) {
    return 'File does not exist: $path';
  }

  @override
  String get unsupportedTorrentFile =>
      'Only .torrent and .metalink files are supported';

  @override
  String get engineNotReadyTryAgain =>
      'aria2 is not ready yet. Please try again shortly.';

  @override
  String downloadConnectTimeout(String url) {
    return 'Connection to download server timed out: $url';
  }

  @override
  String downloadHttpFailed(int status, String url) {
    return 'Download failed (HTTP $status): $url';
  }

  @override
  String aria2ProcessStartFailed(String path) {
    return 'Cannot start aria2c: $path';
  }

  @override
  String get unsupportedSystemArch =>
      'This system/architecture is not supported (only Windows x64/x86 and Linux x64/arm64/arm/x86).';

  @override
  String noAria2Asset(String os, String arch) {
    return 'No prebuilt aria2 package is available for $os/$arch.';
  }

  @override
  String exitCodeDetail(int code) {
    return 'Exit code $code';
  }

  @override
  String get trayShow => 'Show';

  @override
  String get trayAddDownload => 'Add download';

  @override
  String get trayPauseAll => 'Pause all';

  @override
  String get trayResumeAll => 'Resume all';

  @override
  String get trayOpenDownloadFolder => 'Open download folder';

  @override
  String get trayQuit => 'Quit';

  @override
  String trayTooltip(String speed, int active, int waiting) {
    return 'faria2 · ↓ $speed · $active active / $waiting waiting';
  }

  @override
  String trayEngineTooltip(String status) {
    return 'faria2 · $status';
  }

  @override
  String get aria2ProcessProxyEnvIgnored =>
      'Ignored system proxy environment variables; the proxy is controlled by the in-app Network proxy setting.';

  @override
  String copyEndpointTooltip(String label) {
    return 'Copy $label address';
  }

  @override
  String endpointCopied(String label) {
    return '$label address copied';
  }

  @override
  String get appearanceSection => 'Appearance';

  @override
  String get fontLabel => 'Font';

  @override
  String get fontSourceDefault => 'Default';

  @override
  String get fontSourceSystem => 'System font';

  @override
  String get fontSourceFile => 'Font file';

  @override
  String get systemFontLabel => 'System font';

  @override
  String get systemFontHint => 'Select a system font';

  @override
  String get noSystemFonts => 'No system fonts were found';

  @override
  String get fontFileLabel => 'Font file';

  @override
  String get fontFileHint => 'Choose a .ttf or .otf file';

  @override
  String get chooseFontFile => 'Choose font file';

  @override
  String get fontFileHelp =>
      'The selected font is copied into the faria2 cache and loaded at runtime.';

  @override
  String get fontPreview => 'Font preview: faria2 download Abc 123 你好';

  @override
  String get selectSystemFontFirst => 'Select a system font first';

  @override
  String get selectFontFileFirst => 'Choose a font file first';

  @override
  String fontFileMissing(String path) {
    return 'Font file does not exist: $path';
  }

  @override
  String fontLoadFailed(String path) {
    return 'Cannot load font: $path';
  }

  @override
  String get redownload => 'Redownload';

  @override
  String get redownloadConfirmTitle => 'Redownload this task?';

  @override
  String redownloadConfirmBody(String name) {
    return 'The existing files for \"$name\" will be deleted, then the download will start again. This cannot be undone.';
  }

  @override
  String get redownloadStarted => 'Redownload started';

  @override
  String get redownloadUnavailable =>
      'This task has no URI or magnet link to redownload.';

  @override
  String get generalTab => 'General';

  @override
  String get aria2Tab => 'aria2';

  @override
  String get checkFormFields => 'Please check the form fields.';

  @override
  String get updateSection => 'Software update';

  @override
  String currentVersion(String version) {
    return 'Current version: $version';
  }

  @override
  String get updateManualHint =>
      'Updates are checked only when you click the button. faria2 never updates automatically.';

  @override
  String get checkForUpdates => 'Check for updates';

  @override
  String get checkingUpdates => 'Checking for updates…';

  @override
  String upToDate(String version) {
    return 'You are up to date (v$version).';
  }

  @override
  String updateAvailable(String version) {
    return 'New version available: v$version';
  }

  @override
  String get downloadAndInstall => 'Download and install';

  @override
  String downloadingUpdate(int percent) {
    return 'Downloading update… $percent%';
  }

  @override
  String get installingUpdate => 'Installing update. faria2 will restart…';

  @override
  String updateGithubStatus(int status) {
    return 'GitHub returned HTTP $status.';
  }

  @override
  String get updateInvalidResponse => 'GitHub returned an invalid response.';

  @override
  String get updateNoAsset => 'No update package is available for this system.';

  @override
  String updateNetworkFailed(String error) {
    return 'Update check failed: $error';
  }

  @override
  String get updateDigestMismatch =>
      'The downloaded update package failed verification.';

  @override
  String get updateArchiveInvalid =>
      'The update package is invalid or unsupported.';

  @override
  String get updateMissingExecutable =>
      'The update package does not contain faria2.';

  @override
  String get updateTargetNotWritable =>
      'The faria2 directory is not writable. Move faria2 to a writable folder and try again.';

  @override
  String updatePrepareFailed(String detail) {
    return 'Failed to prepare the update: $detail';
  }

  @override
  String get updateConfirmTitle => 'Install update?';

  @override
  String updateConfirmBody(String version) {
    return 'faria2 will download and install v$version, then restart. Save your work before continuing.';
  }

  @override
  String get installUpdate => 'Install and restart';

  @override
  String get shortcutsSection => 'Desktop integration';

  @override
  String get shortcutsDescription =>
      'Create shortcuts to launch faria2 from your desktop and application menu.';

  @override
  String get shortcutsHintLinux =>
      'On Linux, faria2 creates an application-menu entry and, when available, a desktop .desktop file.';

  @override
  String get shortcutsHintWindows =>
      'On Windows, faria2 creates both a desktop shortcut and a Start Menu shortcut.';

  @override
  String get createShortcuts => 'Create shortcuts';

  @override
  String get shortcutsCreated => 'Shortcuts created';

  @override
  String shortcutsFailed(String error) {
    return 'Failed to create shortcuts: $error';
  }

  @override
  String get shortcutsUnsupported =>
      'Shortcuts are not supported on this system.';
}

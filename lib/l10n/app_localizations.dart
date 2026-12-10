import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('zh'),
  ];

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @minimize.
  ///
  /// In en, this message translates to:
  /// **'Minimize'**
  String get minimize;

  /// No description provided for @maximize.
  ///
  /// In en, this message translates to:
  /// **'Maximize'**
  String get maximize;

  /// No description provided for @restore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restore;

  /// No description provided for @unknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get unknown;

  /// No description provided for @unknownError.
  ///
  /// In en, this message translates to:
  /// **'Unknown error'**
  String get unknownError;

  /// No description provided for @idle.
  ///
  /// In en, this message translates to:
  /// **'Idle'**
  String get idle;

  /// No description provided for @running.
  ///
  /// In en, this message translates to:
  /// **'Running'**
  String get running;

  /// No description provided for @notFound.
  ///
  /// In en, this message translates to:
  /// **'Not found'**
  String get notFound;

  /// No description provided for @enabled.
  ///
  /// In en, this message translates to:
  /// **'Enabled'**
  String get enabled;

  /// No description provided for @disabled.
  ///
  /// In en, this message translates to:
  /// **'Disabled'**
  String get disabled;

  /// No description provided for @appInitializing.
  ///
  /// In en, this message translates to:
  /// **'Initializing download engine…'**
  String get appInitializing;

  /// No description provided for @appStartupFailed.
  ///
  /// In en, this message translates to:
  /// **'faria2 could not start'**
  String get appStartupFailed;

  /// No description provided for @appUnsupportedPlatform.
  ///
  /// In en, this message translates to:
  /// **'faria2 currently supports Windows and Linux only.'**
  String get appUnsupportedPlatform;

  /// No description provided for @trayUnavailableLog.
  ///
  /// In en, this message translates to:
  /// **'System tray is unavailable; closing the window will quit faria2.'**
  String get trayUnavailableLog;

  /// No description provided for @downloadList.
  ///
  /// In en, this message translates to:
  /// **'Downloads'**
  String get downloadList;

  /// No description provided for @openDownloadFolder.
  ///
  /// In en, this message translates to:
  /// **'Open download folder'**
  String get openDownloadFolder;

  /// No description provided for @pauseAll.
  ///
  /// In en, this message translates to:
  /// **'Pause all'**
  String get pauseAll;

  /// No description provided for @resumeAll.
  ///
  /// In en, this message translates to:
  /// **'Resume all'**
  String get resumeAll;

  /// No description provided for @clearCompleted.
  ///
  /// In en, this message translates to:
  /// **'Clear completed'**
  String get clearCompleted;

  /// No description provided for @newDownload.
  ///
  /// In en, this message translates to:
  /// **'New download'**
  String get newDownload;

  /// No description provided for @noDownloadsTitle.
  ///
  /// In en, this message translates to:
  /// **'No downloads yet'**
  String get noDownloadsTitle;

  /// No description provided for @noDownloadsHint.
  ///
  /// In en, this message translates to:
  /// **'Click \"New download\" to add HTTP/HTTPS/FTP, magnet links, or torrent files.'**
  String get noDownloadsHint;

  /// No description provided for @removeAndDeleteFilesTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove and delete files?'**
  String get removeAndDeleteFilesTitle;

  /// No description provided for @engineNotReady.
  ///
  /// In en, this message translates to:
  /// **'The aria2 engine is not ready yet. Please try again shortly.'**
  String get engineNotReady;

  /// No description provided for @unrecognizedInput.
  ///
  /// In en, this message translates to:
  /// **'Unrecognized link or file: {input}'**
  String unrecognizedInput(String input);

  /// No description provided for @tasksAdded.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Added 1 task} other{Added {count} tasks}}'**
  String tasksAdded(int count);

  /// No description provided for @addFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to add: {error}'**
  String addFailed(String error);

  /// No description provided for @copiedDownloadLink.
  ///
  /// In en, this message translates to:
  /// **'Download link copied'**
  String get copiedDownloadLink;

  /// No description provided for @taskRemoved.
  ///
  /// In en, this message translates to:
  /// **'Task removed'**
  String get taskRemoved;

  /// No description provided for @taskRemovedWithFiles.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Removed the task and deleted 1 file} other{Removed the task and deleted {count} files}}'**
  String taskRemovedWithFiles(int count);

  /// No description provided for @operationFailed.
  ///
  /// In en, this message translates to:
  /// **'Operation failed: {error}'**
  String operationFailed(String error);

  /// No description provided for @pausedAll.
  ///
  /// In en, this message translates to:
  /// **'All tasks paused'**
  String get pausedAll;

  /// No description provided for @resumedAll.
  ///
  /// In en, this message translates to:
  /// **'All tasks resumed'**
  String get resumedAll;

  /// No description provided for @clearedCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed records cleared'**
  String get clearedCompleted;

  /// No description provided for @deleteAllFilesConfirm.
  ///
  /// In en, this message translates to:
  /// **'This will delete all {count} files of \"{name}\". This cannot be undone.'**
  String deleteAllFilesConfirm(int count, String name);

  /// No description provided for @deleteFileConfirm.
  ///
  /// In en, this message translates to:
  /// **'This will delete the downloaded file for \"{name}\". This cannot be undone.'**
  String deleteFileConfirm(String name);

  /// No description provided for @taskStateMetadata.
  ///
  /// In en, this message translates to:
  /// **'Fetching metadata'**
  String get taskStateMetadata;

  /// No description provided for @taskStateDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading'**
  String get taskStateDownloading;

  /// No description provided for @taskStateWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get taskStateWaiting;

  /// No description provided for @taskStatePaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get taskStatePaused;

  /// No description provided for @taskStateComplete.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get taskStateComplete;

  /// No description provided for @taskStateError.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get taskStateError;

  /// No description provided for @taskStateRemoved.
  ///
  /// In en, this message translates to:
  /// **'Removed'**
  String get taskStateRemoved;

  /// No description provided for @taskStateUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown state'**
  String get taskStateUnknown;

  /// No description provided for @moreActions.
  ///
  /// In en, this message translates to:
  /// **'More actions'**
  String get moreActions;

  /// No description provided for @parsingMagnet.
  ///
  /// In en, this message translates to:
  /// **'Resolving magnet link and fetching file list…'**
  String get parsingMagnet;

  /// No description provided for @downloadFailedWithCode.
  ///
  /// In en, this message translates to:
  /// **'Download failed (error code {code})'**
  String downloadFailedWithCode(String code);

  /// No description provided for @completedWithSize.
  ///
  /// In en, this message translates to:
  /// **'Completed · {size}'**
  String completedWithSize(String size);

  /// No description provided for @remainingTime.
  ///
  /// In en, this message translates to:
  /// **'Remaining {time}'**
  String remainingTime(String time);

  /// No description provided for @connections.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 connection} other{{count} connections}}'**
  String connections(int count);

  /// No description provided for @resume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get resume;

  /// No description provided for @pause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pause;

  /// No description provided for @openContainingFolder.
  ///
  /// In en, this message translates to:
  /// **'Open containing folder'**
  String get openContainingFolder;

  /// No description provided for @openFile.
  ///
  /// In en, this message translates to:
  /// **'Open file'**
  String get openFile;

  /// No description provided for @copyDownloadLink.
  ///
  /// In en, this message translates to:
  /// **'Copy download link'**
  String get copyDownloadLink;

  /// No description provided for @removeTask.
  ///
  /// In en, this message translates to:
  /// **'Remove task'**
  String get removeTask;

  /// No description provided for @removeTaskWithFiles.
  ///
  /// In en, this message translates to:
  /// **'Remove and delete files'**
  String get removeTaskWithFiles;

  /// No description provided for @unnamedFile.
  ///
  /// In en, this message translates to:
  /// **'Unnamed file'**
  String get unnamedFile;

  /// No description provided for @activeWaiting.
  ///
  /// In en, this message translates to:
  /// **'Active {active} · Waiting {waiting}'**
  String activeWaiting(int active, int waiting);

  /// No description provided for @closeToTray.
  ///
  /// In en, this message translates to:
  /// **'Close (minimize to tray)'**
  String get closeToTray;

  /// No description provided for @transferSummary.
  ///
  /// In en, this message translates to:
  /// **'↓ {speed} · {count, plural, =1{1 active} other{{count} active}}'**
  String transferSummary(String speed, int count);

  /// No description provided for @engineBootstrapFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Download engine failed to start'**
  String get engineBootstrapFailedTitle;

  /// No description provided for @enginePreparingTitle.
  ///
  /// In en, this message translates to:
  /// **'Preparing download engine'**
  String get enginePreparingTitle;

  /// No description provided for @engineFirstStartHint.
  ///
  /// In en, this message translates to:
  /// **'The aria2 engine will be downloaded to the faria2 cache on first start. Keep your network connection available.'**
  String get engineFirstStartHint;

  /// No description provided for @engineProgressPercent.
  ///
  /// In en, this message translates to:
  /// **'{percent}% completed'**
  String engineProgressPercent(int percent);

  /// No description provided for @engineInstallHint.
  ///
  /// In en, this message translates to:
  /// **'faria2 installs aria2 in its cache directory. If the network is unavailable, you can point to an existing aria2c in Settings.'**
  String get engineInstallHint;

  /// No description provided for @retryStart.
  ///
  /// In en, this message translates to:
  /// **'Retry start'**
  String get retryStart;

  /// No description provided for @reinstallAria2.
  ///
  /// In en, this message translates to:
  /// **'Reinstall aria2'**
  String get reinstallAria2;

  /// No description provided for @openCacheDirectory.
  ///
  /// In en, this message translates to:
  /// **'Open cache directory'**
  String get openCacheDirectory;

  /// No description provided for @viewLog.
  ///
  /// In en, this message translates to:
  /// **'View log'**
  String get viewLog;

  /// No description provided for @cacheDirectory.
  ///
  /// In en, this message translates to:
  /// **'Cache directory: {path}'**
  String cacheDirectory(String path);

  /// No description provided for @downloadSection.
  ///
  /// In en, this message translates to:
  /// **'Downloads'**
  String get downloadSection;

  /// No description provided for @defaultDownloadDir.
  ///
  /// In en, this message translates to:
  /// **'Default download directory'**
  String get defaultDownloadDir;

  /// No description provided for @chooseFolder.
  ///
  /// In en, this message translates to:
  /// **'Choose folder'**
  String get chooseFolder;

  /// No description provided for @interfaceTheme.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get interfaceTheme;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @languageLabel.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageLabel;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get languageSystem;

  /// No description provided for @languageChinese.
  ///
  /// In en, this message translates to:
  /// **'中文'**
  String get languageChinese;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @windowTraySection.
  ///
  /// In en, this message translates to:
  /// **'Window & tray'**
  String get windowTraySection;

  /// No description provided for @startMinimizedTitle.
  ///
  /// In en, this message translates to:
  /// **'Start minimized to tray'**
  String get startMinimizedTitle;

  /// No description provided for @startMinimizedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'The main window is hidden at startup and can be shown from the tray menu; it is shown automatically when the tray is unavailable.'**
  String get startMinimizedSubtitle;

  /// No description provided for @minimizeToTrayTitle.
  ///
  /// In en, this message translates to:
  /// **'Minimize to tray when closing the window'**
  String get minimizeToTrayTitle;

  /// No description provided for @minimizeToTraySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Downloads continue in the background; use the tray menu to reopen the window, pause tasks, or quit.'**
  String get minimizeToTraySubtitle;

  /// No description provided for @trayHint.
  ///
  /// In en, this message translates to:
  /// **'The tray icon depends on desktop support (GNOME needs the AppIndicator extension). When the tray is unavailable, closing the window quits the app.'**
  String get trayHint;

  /// No description provided for @aria2EngineSection.
  ///
  /// In en, this message translates to:
  /// **'aria2 engine'**
  String get aria2EngineSection;

  /// No description provided for @aria2cPathOptional.
  ///
  /// In en, this message translates to:
  /// **'aria2c path (optional)'**
  String get aria2cPathOptional;

  /// No description provided for @aria2cPathHint.
  ///
  /// In en, this message translates to:
  /// **'Leave empty to let faria2 locate or install aria2'**
  String get aria2cPathHint;

  /// No description provided for @chooseAria2c.
  ///
  /// In en, this message translates to:
  /// **'Choose aria2c'**
  String get chooseAria2c;

  /// No description provided for @restartEngine.
  ///
  /// In en, this message translates to:
  /// **'Restart engine'**
  String get restartEngine;

  /// No description provided for @connectionSpeedSection.
  ///
  /// In en, this message translates to:
  /// **'Connections & speed'**
  String get connectionSpeedSection;

  /// No description provided for @maxConcurrentDownloadsLabel.
  ///
  /// In en, this message translates to:
  /// **'Max concurrent downloads'**
  String get maxConcurrentDownloadsLabel;

  /// No description provided for @maxConcurrentDownloadsDescription.
  ///
  /// In en, this message translates to:
  /// **'Number of downloads running at the same time'**
  String get maxConcurrentDownloadsDescription;

  /// No description provided for @maxConnectionsPerServerLabel.
  ///
  /// In en, this message translates to:
  /// **'Connections per server'**
  String get maxConnectionsPerServerLabel;

  /// No description provided for @maxConnectionsPerServerDescription.
  ///
  /// In en, this message translates to:
  /// **'Maximum connections allowed per server'**
  String get maxConnectionsPerServerDescription;

  /// No description provided for @splitLabel.
  ///
  /// In en, this message translates to:
  /// **'Split count'**
  String get splitLabel;

  /// No description provided for @splitDescription.
  ///
  /// In en, this message translates to:
  /// **'Number of segments per file'**
  String get splitDescription;

  /// No description provided for @speedLimitOptional.
  ///
  /// In en, this message translates to:
  /// **'Global speed limit (optional)'**
  String get speedLimitOptional;

  /// No description provided for @speedLimitHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 1M, 500K; leave empty for unlimited'**
  String get speedLimitHint;

  /// No description provided for @rpcPortLabel.
  ///
  /// In en, this message translates to:
  /// **'aria2 RPC port'**
  String get rpcPortLabel;

  /// No description provided for @rpcPortHint.
  ///
  /// In en, this message translates to:
  /// **'Leave empty or 0 to prefer 16800, falling back to a free port when occupied'**
  String get rpcPortHint;

  /// No description provided for @rpcSecretOptional.
  ///
  /// In en, this message translates to:
  /// **'RPC key (optional)'**
  String get rpcSecretOptional;

  /// No description provided for @rpcSecretHint.
  ///
  /// In en, this message translates to:
  /// **'Leave empty to disable the key'**
  String get rpcSecretHint;

  /// No description provided for @rpcSecretHelper.
  ///
  /// In en, this message translates to:
  /// **'aria2 RPC only listens on 127.0.0.1; any local program can call it when the key is empty.'**
  String get rpcSecretHelper;

  /// No description provided for @copyKey.
  ///
  /// In en, this message translates to:
  /// **'Copy key'**
  String get copyKey;

  /// No description provided for @regenerate.
  ///
  /// In en, this message translates to:
  /// **'Regenerate'**
  String get regenerate;

  /// No description provided for @networkProxySection.
  ///
  /// In en, this message translates to:
  /// **'Network proxy'**
  String get networkProxySection;

  /// No description provided for @useProxyTitle.
  ///
  /// In en, this message translates to:
  /// **'Use network proxy'**
  String get useProxyTitle;

  /// No description provided for @useProxySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Both aria2c and faria2 requests go through this proxy'**
  String get useProxySubtitle;

  /// No description provided for @proxyAddressLabel.
  ///
  /// In en, this message translates to:
  /// **'Proxy address'**
  String get proxyAddressLabel;

  /// No description provided for @proxyAddressHint.
  ///
  /// In en, this message translates to:
  /// **'127.0.0.1:7890'**
  String get proxyAddressHint;

  /// No description provided for @proxyAddressHelper.
  ///
  /// In en, this message translates to:
  /// **'Supports host:port or http://host:port; SOCKS and authenticated proxies are not supported.'**
  String get proxyAddressHelper;

  /// No description provided for @defaultSubscriptionLinks.
  ///
  /// In en, this message translates to:
  /// **'Default subscription URLs'**
  String get defaultSubscriptionLinks;

  /// No description provided for @extraSubscriptionLinks.
  ///
  /// In en, this message translates to:
  /// **'Additional subscription URLs'**
  String get extraSubscriptionLinks;

  /// No description provided for @noExtraLinks.
  ///
  /// In en, this message translates to:
  /// **'No additional URLs'**
  String get noExtraLinks;

  /// No description provided for @deleteLink.
  ///
  /// In en, this message translates to:
  /// **'Delete URL'**
  String get deleteLink;

  /// No description provided for @addSubscriptionLink.
  ///
  /// In en, this message translates to:
  /// **'Add subscription URL'**
  String get addSubscriptionLink;

  /// No description provided for @addSubscriptionLinkHint.
  ///
  /// In en, this message translates to:
  /// **'https://example.com/trackers.txt'**
  String get addSubscriptionLinkHint;

  /// No description provided for @addLink.
  ///
  /// In en, this message translates to:
  /// **'Add URL'**
  String get addLink;

  /// No description provided for @manualTracker.
  ///
  /// In en, this message translates to:
  /// **'Manual trackers'**
  String get manualTracker;

  /// No description provided for @manualTrackerHint.
  ///
  /// In en, this message translates to:
  /// **'udp://tracker.example.com:6969/announce\nOne per line'**
  String get manualTrackerHint;

  /// No description provided for @manualTrackerHelp.
  ///
  /// In en, this message translates to:
  /// **'Manual trackers are merged and de-duplicated with subscription results; they never replace or affect subscription results.'**
  String get manualTrackerHelp;

  /// No description provided for @aboutSection.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get aboutSection;

  /// No description provided for @aboutDescription.
  ///
  /// In en, this message translates to:
  /// **'faria2 is a cross-platform downloader based on aria2. It looks for aria2c on startup; if none is found, it downloads aria2 for the current OS, installs it in the faria2 cache, and starts aria2c in local RPC mode.'**
  String get aboutDescription;

  /// No description provided for @cacheConfigDirs.
  ///
  /// In en, this message translates to:
  /// **'Cache: {cache}\nConfig: {support}'**
  String cacheConfigDirs(String cache, String support);

  /// No description provided for @licenseDescription.
  ///
  /// In en, this message translates to:
  /// **'faria2 is released under the MIT License.\naria2 is GPLv2 software, downloaded by faria2 from official release channels at runtime and not distributed with the app.'**
  String get licenseDescription;

  /// No description provided for @openSourceLicenses.
  ///
  /// In en, this message translates to:
  /// **'Open-source licenses'**
  String get openSourceLicenses;

  /// No description provided for @reinstallConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Reinstall aria2?'**
  String get reinstallConfirmTitle;

  /// No description provided for @reinstallConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'The aria2 engine in the default cache directory will be deleted and downloaded again on the next start. A manually specified aria2c path will also be cleared.'**
  String get reinstallConfirmBody;

  /// No description provided for @reinstall.
  ///
  /// In en, this message translates to:
  /// **'Reinstall'**
  String get reinstall;

  /// No description provided for @executable.
  ///
  /// In en, this message translates to:
  /// **'Executable'**
  String get executable;

  /// No description provided for @source.
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get source;

  /// No description provided for @rpcPortInfo.
  ///
  /// In en, this message translates to:
  /// **'RPC port'**
  String get rpcPortInfo;

  /// No description provided for @rpcAuth.
  ///
  /// In en, this message translates to:
  /// **'RPC authentication'**
  String get rpcAuth;

  /// No description provided for @rpcAuthDisabled.
  ///
  /// In en, this message translates to:
  /// **'Disabled (no key)'**
  String get rpcAuthDisabled;

  /// No description provided for @rpcAuthEnabled.
  ///
  /// In en, this message translates to:
  /// **'Enabled'**
  String get rpcAuthEnabled;

  /// No description provided for @copyConnectionInfo.
  ///
  /// In en, this message translates to:
  /// **'Copy connection info'**
  String get copyConnectionInfo;

  /// No description provided for @rpcNoKeyHint.
  ///
  /// In en, this message translates to:
  /// **'External programs can connect directly; RPC listens on 127.0.0.1 only.'**
  String get rpcNoKeyHint;

  /// No description provided for @rpcKeyHint.
  ///
  /// In en, this message translates to:
  /// **'External programs must pass token:<RPC key> as the first JSON-RPC parameter.'**
  String get rpcKeyHint;

  /// No description provided for @engineDirectory.
  ///
  /// In en, this message translates to:
  /// **'Engine directory'**
  String get engineDirectory;

  /// No description provided for @skippedCandidates.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Skipped 1 aria2c candidate that could not run} other{Skipped {count} aria2c candidates that could not run}}'**
  String skippedCandidates(int count);

  /// No description provided for @trackerSummary.
  ///
  /// In en, this message translates to:
  /// **'Merged {total} trackers ({url} from subscriptions + {manual} manual)'**
  String trackerSummary(int total, int url, int manual);

  /// No description provided for @trackerLastUpdated.
  ///
  /// In en, this message translates to:
  /// **'Last updated: {time}'**
  String trackerLastUpdated(String time);

  /// No description provided for @refreshTracker.
  ///
  /// In en, this message translates to:
  /// **'Refresh trackers'**
  String get refreshTracker;

  /// No description provided for @proxyInvalid.
  ///
  /// In en, this message translates to:
  /// **'Invalid proxy address. Use host:port or http://host:port'**
  String get proxyInvalid;

  /// No description provided for @invalidTracker.
  ///
  /// In en, this message translates to:
  /// **'Invalid tracker: {tracker}'**
  String invalidTracker(String tracker);

  /// No description provided for @settingsSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Save failed: {error}'**
  String settingsSaveFailed(String error);

  /// No description provided for @aria2Reinstalled.
  ///
  /// In en, this message translates to:
  /// **'aria2 reinstalled'**
  String get aria2Reinstalled;

  /// No description provided for @reinstallFailed.
  ///
  /// In en, this message translates to:
  /// **'Reinstall failed: {error}'**
  String reinstallFailed(String error);

  /// No description provided for @rpcKeyDisabledMessage.
  ///
  /// In en, this message translates to:
  /// **'RPC key is currently disabled'**
  String get rpcKeyDisabledMessage;

  /// No description provided for @rpcKeyCopied.
  ///
  /// In en, this message translates to:
  /// **'RPC key copied'**
  String get rpcKeyCopied;

  /// No description provided for @rpcKeyRegenerated.
  ///
  /// In en, this message translates to:
  /// **'A new RPC key was generated. Save to apply it.'**
  String get rpcKeyRegenerated;

  /// No description provided for @engineNotStartedNoRpc.
  ///
  /// In en, this message translates to:
  /// **'The engine is not running; no RPC connection information is available.'**
  String get engineNotStartedNoRpc;

  /// No description provided for @rpcKeyDisabledLabel.
  ///
  /// In en, this message translates to:
  /// **'RPC key: disabled'**
  String get rpcKeyDisabledLabel;

  /// No description provided for @rpcKeyLabel.
  ///
  /// In en, this message translates to:
  /// **'RPC key: {secret}'**
  String rpcKeyLabel(String secret);

  /// No description provided for @rpcInfoCopied.
  ///
  /// In en, this message translates to:
  /// **'RPC connection information copied'**
  String get rpcInfoCopied;

  /// No description provided for @invalidSubscriptionUrl.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid http/https subscription URL'**
  String get invalidSubscriptionUrl;

  /// No description provided for @subscriptionExists.
  ///
  /// In en, this message translates to:
  /// **'This subscription URL already exists'**
  String get subscriptionExists;

  /// No description provided for @validateDownloadDirRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the default download directory'**
  String get validateDownloadDirRequired;

  /// No description provided for @validateFileNotFound.
  ///
  /// In en, this message translates to:
  /// **'File does not exist'**
  String get validateFileNotFound;

  /// No description provided for @validateSpeedLimit.
  ///
  /// In en, this message translates to:
  /// **'Invalid format, for example 1M or 500K'**
  String get validateSpeedLimit;

  /// No description provided for @validateRpcPort.
  ///
  /// In en, this message translates to:
  /// **'Port must be between 0 and 65535 (0 means automatic)'**
  String get validateRpcPort;

  /// No description provided for @validateProxy.
  ///
  /// In en, this message translates to:
  /// **'Enter host:port or http://host:port'**
  String get validateProxy;

  /// No description provided for @downloadLinksLabel.
  ///
  /// In en, this message translates to:
  /// **'Download links'**
  String get downloadLinksLabel;

  /// No description provided for @downloadLinksHint.
  ///
  /// In en, this message translates to:
  /// **'One link per line. Supports HTTP/HTTPS/FTP/Magnet\nLocal .torrent file paths are also accepted'**
  String get downloadLinksHint;

  /// No description provided for @chooseTorrentFile.
  ///
  /// In en, this message translates to:
  /// **'Choose torrent file'**
  String get chooseTorrentFile;

  /// No description provided for @supportedFormatsHint.
  ///
  /// In en, this message translates to:
  /// **'Supports HTTP, HTTPS, FTP, magnet links, and .torrent/.metalink files.'**
  String get supportedFormatsHint;

  /// No description provided for @saveDirectoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Save to'**
  String get saveDirectoryLabel;

  /// No description provided for @saveFileNameOptional.
  ///
  /// In en, this message translates to:
  /// **'File name (optional)'**
  String get saveFileNameOptional;

  /// No description provided for @saveFileNameHint.
  ///
  /// In en, this message translates to:
  /// **'Only applies to a single link'**
  String get saveFileNameHint;

  /// No description provided for @startDownload.
  ///
  /// In en, this message translates to:
  /// **'Start download'**
  String get startDownload;

  /// No description provided for @enterLinkOrTorrent.
  ///
  /// In en, this message translates to:
  /// **'Enter download links, or select a .torrent / .metalink file.'**
  String get enterLinkOrTorrent;

  /// No description provided for @enterSaveDirectory.
  ///
  /// In en, this message translates to:
  /// **'Enter the save directory.'**
  String get enterSaveDirectory;

  /// No description provided for @selectFile.
  ///
  /// In en, this message translates to:
  /// **'Select file'**
  String get selectFile;

  /// No description provided for @selectFolder.
  ///
  /// In en, this message translates to:
  /// **'Select folder'**
  String get selectFolder;

  /// No description provided for @upOneLevel.
  ///
  /// In en, this message translates to:
  /// **'Parent folder'**
  String get upOneLevel;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @useThisFolder.
  ///
  /// In en, this message translates to:
  /// **'Use this folder'**
  String get useThisFolder;

  /// No description provided for @selectThisFolder.
  ///
  /// In en, this message translates to:
  /// **'Select this folder'**
  String get selectThisFolder;

  /// No description provided for @noEntries.
  ///
  /// In en, this message translates to:
  /// **'No items available'**
  String get noEntries;

  /// No description provided for @cannotReadFolder.
  ///
  /// In en, this message translates to:
  /// **'Cannot read folder: {error}'**
  String cannotReadFolder(String error);

  /// No description provided for @aria2SourceCustom.
  ///
  /// In en, this message translates to:
  /// **'User specified'**
  String get aria2SourceCustom;

  /// No description provided for @aria2SourceCache.
  ///
  /// In en, this message translates to:
  /// **'faria2 cache'**
  String get aria2SourceCache;

  /// No description provided for @aria2SourceSystem.
  ///
  /// In en, this message translates to:
  /// **'System PATH'**
  String get aria2SourceSystem;

  /// No description provided for @durationDays.
  ///
  /// In en, this message translates to:
  /// **'{days}d {hours}:{minutes}'**
  String durationDays(int days, String hours, String minutes);

  /// No description provided for @engineNotStarted.
  ///
  /// In en, this message translates to:
  /// **'Not started'**
  String get engineNotStarted;

  /// No description provided for @enginePreparingSearch.
  ///
  /// In en, this message translates to:
  /// **'Locating aria2c…'**
  String get enginePreparingSearch;

  /// No description provided for @engineDownloadingMissing.
  ///
  /// In en, this message translates to:
  /// **'aria2c was not found. Downloading aria2 {version} for this system…'**
  String engineDownloadingMissing(String version);

  /// No description provided for @engineDownloadingBroken.
  ///
  /// In en, this message translates to:
  /// **'Existing aria2c cannot run. Downloading aria2 {version} for this system…'**
  String engineDownloadingBroken(String version);

  /// No description provided for @engineDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading aria2 {version}…'**
  String engineDownloading(String version);

  /// No description provided for @engineDownloadingReceived.
  ///
  /// In en, this message translates to:
  /// **'Downloading aria2 {version}… ({received})'**
  String engineDownloadingReceived(String version, String received);

  /// No description provided for @engineDownloadingProgress.
  ///
  /// In en, this message translates to:
  /// **'Downloading aria2 {version}… {received} / {total}'**
  String engineDownloadingProgress(
    String version,
    String received,
    String total,
  );

  /// No description provided for @engineExtracting.
  ///
  /// In en, this message translates to:
  /// **'Extracting aria2…'**
  String get engineExtracting;

  /// No description provided for @engineVerifying.
  ///
  /// In en, this message translates to:
  /// **'Verifying aria2…'**
  String get engineVerifying;

  /// No description provided for @engineInstalled.
  ///
  /// In en, this message translates to:
  /// **'aria2 {version} is ready'**
  String engineInstalled(String version);

  /// No description provided for @engineStarting.
  ///
  /// In en, this message translates to:
  /// **'Starting aria2c…'**
  String get engineStarting;

  /// No description provided for @engineReady.
  ///
  /// In en, this message translates to:
  /// **'aria2c {version} is ready'**
  String engineReady(String version);

  /// No description provided for @engineStartFailed.
  ///
  /// In en, this message translates to:
  /// **'aria2c failed to start'**
  String get engineStartFailed;

  /// No description provided for @engineStopped.
  ///
  /// In en, this message translates to:
  /// **'Stopped'**
  String get engineStopped;

  /// No description provided for @engineExited.
  ///
  /// In en, this message translates to:
  /// **'aria2c exited'**
  String get engineExited;

  /// No description provided for @engineExitedUnexpectedly.
  ///
  /// In en, this message translates to:
  /// **'aria2c exited unexpectedly (code {code}).'**
  String engineExitedUnexpectedly(int code);

  /// No description provided for @engineProbeFailures.
  ///
  /// In en, this message translates to:
  /// **'The following aria2c binaries were found but cannot run:\n{details}'**
  String engineProbeFailures(String details);

  /// No description provided for @engineProbeEntry.
  ///
  /// In en, this message translates to:
  /// **'{path} ({source}): {detail}'**
  String engineProbeEntry(String path, String source, String detail);

  /// No description provided for @engineGenericError.
  ///
  /// In en, this message translates to:
  /// **'Error starting aria2c: {error}'**
  String engineGenericError(String error);

  /// No description provided for @engineCannotRun.
  ///
  /// In en, this message translates to:
  /// **'Cannot run'**
  String get engineCannotRun;

  /// No description provided for @engineStartTimeout.
  ///
  /// In en, this message translates to:
  /// **'aria2c did not become reachable on local RPC port {port} in time.'**
  String engineStartTimeout(int port);

  /// No description provided for @engineProxyInvalid.
  ///
  /// In en, this message translates to:
  /// **'Invalid network proxy: {address}'**
  String engineProxyInvalid(String address);

  /// No description provided for @engineProxyInvalidDetail.
  ///
  /// In en, this message translates to:
  /// **'Use host:port or http://host:port; SOCKS and authenticated proxies are not supported.'**
  String get engineProxyInvalidDetail;

  /// No description provided for @aria2Downloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading aria2 {version}…'**
  String aria2Downloading(String version);

  /// No description provided for @aria2DownloadingReceived.
  ///
  /// In en, this message translates to:
  /// **'Downloading aria2 {version}… ({received})'**
  String aria2DownloadingReceived(String version, String received);

  /// No description provided for @aria2DownloadingProgress.
  ///
  /// In en, this message translates to:
  /// **'Downloading aria2 {version}… {received} / {total}'**
  String aria2DownloadingProgress(
    String version,
    String received,
    String total,
  );

  /// No description provided for @aria2Extracting.
  ///
  /// In en, this message translates to:
  /// **'Extracting aria2…'**
  String get aria2Extracting;

  /// No description provided for @aria2Verifying.
  ///
  /// In en, this message translates to:
  /// **'Verifying aria2…'**
  String get aria2Verifying;

  /// No description provided for @aria2Installed.
  ///
  /// In en, this message translates to:
  /// **'aria2 {version} is ready'**
  String aria2Installed(String version);

  /// No description provided for @aria2ProbeFailed.
  ///
  /// In en, this message translates to:
  /// **'The downloaded aria2c cannot run; it may not match this system.\n{detail}'**
  String aria2ProbeFailed(String detail);

  /// No description provided for @aria2InstalledProbeFailed.
  ///
  /// In en, this message translates to:
  /// **'aria2c cannot run after installation: {path}\n{detail}'**
  String aria2InstalledProbeFailed(String path, String detail);

  /// No description provided for @aria2InstallFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to install aria2 (source: {url}). Check the network connection and try again.'**
  String aria2InstallFailed(String url);

  /// No description provided for @aria2ArchiveInvalid.
  ///
  /// In en, this message translates to:
  /// **'Cannot parse the aria2 archive.'**
  String get aria2ArchiveInvalid;

  /// No description provided for @aria2ArchiveMissingBinary.
  ///
  /// In en, this message translates to:
  /// **'{binary} was not found in the archive.'**
  String aria2ArchiveMissingBinary(String binary);

  /// No description provided for @aria2ArchiveEmptyBinary.
  ///
  /// In en, this message translates to:
  /// **'{binary} in the archive is empty.'**
  String aria2ArchiveEmptyBinary(String binary);

  /// No description provided for @aria2ChmodFailed.
  ///
  /// In en, this message translates to:
  /// **'Cannot make aria2c executable.'**
  String get aria2ChmodFailed;

  /// No description provided for @rpcClientClosed.
  ///
  /// In en, this message translates to:
  /// **'RPC client is closed'**
  String get rpcClientClosed;

  /// No description provided for @rpcTimeout.
  ///
  /// In en, this message translates to:
  /// **'Connecting to aria2 timed out'**
  String get rpcTimeout;

  /// No description provided for @rpcConnectionFailed.
  ///
  /// In en, this message translates to:
  /// **'Cannot connect to aria2: {message}'**
  String rpcConnectionFailed(String message);

  /// No description provided for @rpcHttpStatus.
  ///
  /// In en, this message translates to:
  /// **'aria2 RPC returned HTTP {status}'**
  String rpcHttpStatus(int status);

  /// No description provided for @rpcInvalidResponse.
  ///
  /// In en, this message translates to:
  /// **'Cannot parse aria2 response'**
  String get rpcInvalidResponse;

  /// No description provided for @rpcInvalidResponseBody.
  ///
  /// In en, this message translates to:
  /// **'aria2 returned an invalid response'**
  String get rpcInvalidResponseBody;

  /// No description provided for @rpcCallFailed.
  ///
  /// In en, this message translates to:
  /// **'aria2 call failed'**
  String get rpcCallFailed;

  /// No description provided for @rpcNoVersion.
  ///
  /// In en, this message translates to:
  /// **'aria2 did not return version information'**
  String get rpcNoVersion;

  /// No description provided for @rpcNoTaskStatus.
  ///
  /// In en, this message translates to:
  /// **'aria2 did not return task status'**
  String get rpcNoTaskStatus;

  /// No description provided for @fileNotFound.
  ///
  /// In en, this message translates to:
  /// **'File does not exist: {path}'**
  String fileNotFound(String path);

  /// No description provided for @unsupportedTorrentFile.
  ///
  /// In en, this message translates to:
  /// **'Only .torrent and .metalink files are supported'**
  String get unsupportedTorrentFile;

  /// No description provided for @engineNotReadyTryAgain.
  ///
  /// In en, this message translates to:
  /// **'aria2 is not ready yet. Please try again shortly.'**
  String get engineNotReadyTryAgain;

  /// No description provided for @downloadConnectTimeout.
  ///
  /// In en, this message translates to:
  /// **'Connection to download server timed out: {url}'**
  String downloadConnectTimeout(String url);

  /// No description provided for @downloadHttpFailed.
  ///
  /// In en, this message translates to:
  /// **'Download failed (HTTP {status}): {url}'**
  String downloadHttpFailed(int status, String url);

  /// No description provided for @aria2ProcessStartFailed.
  ///
  /// In en, this message translates to:
  /// **'Cannot start aria2c: {path}'**
  String aria2ProcessStartFailed(String path);

  /// No description provided for @unsupportedSystemArch.
  ///
  /// In en, this message translates to:
  /// **'This system/architecture is not supported (only Windows x64/x86 and Linux x64/arm64/arm/x86).'**
  String get unsupportedSystemArch;

  /// No description provided for @noAria2Asset.
  ///
  /// In en, this message translates to:
  /// **'No prebuilt aria2 package is available for {os}/{arch}.'**
  String noAria2Asset(String os, String arch);

  /// No description provided for @exitCodeDetail.
  ///
  /// In en, this message translates to:
  /// **'Exit code {code}'**
  String exitCodeDetail(int code);

  /// No description provided for @trayShow.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get trayShow;

  /// No description provided for @trayAddDownload.
  ///
  /// In en, this message translates to:
  /// **'Add download'**
  String get trayAddDownload;

  /// No description provided for @trayPauseAll.
  ///
  /// In en, this message translates to:
  /// **'Pause all'**
  String get trayPauseAll;

  /// No description provided for @trayResumeAll.
  ///
  /// In en, this message translates to:
  /// **'Resume all'**
  String get trayResumeAll;

  /// No description provided for @trayOpenDownloadFolder.
  ///
  /// In en, this message translates to:
  /// **'Open download folder'**
  String get trayOpenDownloadFolder;

  /// No description provided for @trayQuit.
  ///
  /// In en, this message translates to:
  /// **'Quit'**
  String get trayQuit;

  /// No description provided for @trayTooltip.
  ///
  /// In en, this message translates to:
  /// **'faria2 · ↓ {speed} · {active} active / {waiting} waiting'**
  String trayTooltip(String speed, int active, int waiting);

  /// No description provided for @trayEngineTooltip.
  ///
  /// In en, this message translates to:
  /// **'faria2 · {status}'**
  String trayEngineTooltip(String status);

  /// No description provided for @aria2ProcessProxyEnvIgnored.
  ///
  /// In en, this message translates to:
  /// **'Ignored system proxy environment variables; the proxy is controlled by the in-app Network proxy setting.'**
  String get aria2ProcessProxyEnvIgnored;

  /// No description provided for @copyEndpointTooltip.
  ///
  /// In en, this message translates to:
  /// **'Copy {label} address'**
  String copyEndpointTooltip(String label);

  /// No description provided for @endpointCopied.
  ///
  /// In en, this message translates to:
  /// **'{label} address copied'**
  String endpointCopied(String label);

  /// No description provided for @appearanceSection.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearanceSection;

  /// No description provided for @fontLabel.
  ///
  /// In en, this message translates to:
  /// **'Font'**
  String get fontLabel;

  /// No description provided for @fontSourceDefault.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get fontSourceDefault;

  /// No description provided for @fontSourceSystem.
  ///
  /// In en, this message translates to:
  /// **'System font'**
  String get fontSourceSystem;

  /// No description provided for @fontSourceFile.
  ///
  /// In en, this message translates to:
  /// **'Font file'**
  String get fontSourceFile;

  /// No description provided for @systemFontLabel.
  ///
  /// In en, this message translates to:
  /// **'System font'**
  String get systemFontLabel;

  /// No description provided for @systemFontHint.
  ///
  /// In en, this message translates to:
  /// **'Select a system font'**
  String get systemFontHint;

  /// No description provided for @noSystemFonts.
  ///
  /// In en, this message translates to:
  /// **'No system fonts were found'**
  String get noSystemFonts;

  /// No description provided for @fontFileLabel.
  ///
  /// In en, this message translates to:
  /// **'Font file'**
  String get fontFileLabel;

  /// No description provided for @fontFileHint.
  ///
  /// In en, this message translates to:
  /// **'Choose a .ttf or .otf file'**
  String get fontFileHint;

  /// No description provided for @chooseFontFile.
  ///
  /// In en, this message translates to:
  /// **'Choose font file'**
  String get chooseFontFile;

  /// No description provided for @fontFileHelp.
  ///
  /// In en, this message translates to:
  /// **'The selected font is copied into the faria2 cache and loaded at runtime.'**
  String get fontFileHelp;

  /// No description provided for @fontPreview.
  ///
  /// In en, this message translates to:
  /// **'Font preview: faria2 download Abc 123 你好'**
  String get fontPreview;

  /// No description provided for @selectSystemFontFirst.
  ///
  /// In en, this message translates to:
  /// **'Select a system font first'**
  String get selectSystemFontFirst;

  /// No description provided for @selectFontFileFirst.
  ///
  /// In en, this message translates to:
  /// **'Choose a font file first'**
  String get selectFontFileFirst;

  /// No description provided for @fontFileMissing.
  ///
  /// In en, this message translates to:
  /// **'Font file does not exist: {path}'**
  String fontFileMissing(String path);

  /// No description provided for @fontLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Cannot load font: {path}'**
  String fontLoadFailed(String path);

  /// No description provided for @redownload.
  ///
  /// In en, this message translates to:
  /// **'Redownload'**
  String get redownload;

  /// No description provided for @redownloadConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Redownload this task?'**
  String get redownloadConfirmTitle;

  /// No description provided for @redownloadConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'The existing files for \"{name}\" will be deleted, then the download will start again. This cannot be undone.'**
  String redownloadConfirmBody(String name);

  /// No description provided for @redownloadStarted.
  ///
  /// In en, this message translates to:
  /// **'Redownload started'**
  String get redownloadStarted;

  /// No description provided for @redownloadUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This task has no URI or magnet link to redownload.'**
  String get redownloadUnavailable;

  /// No description provided for @generalTab.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get generalTab;

  /// No description provided for @aria2Tab.
  ///
  /// In en, this message translates to:
  /// **'aria2'**
  String get aria2Tab;

  /// No description provided for @checkFormFields.
  ///
  /// In en, this message translates to:
  /// **'Please check the form fields.'**
  String get checkFormFields;

  /// No description provided for @updateSection.
  ///
  /// In en, this message translates to:
  /// **'Software update'**
  String get updateSection;

  /// No description provided for @currentVersion.
  ///
  /// In en, this message translates to:
  /// **'Current version: {version}'**
  String currentVersion(String version);

  /// No description provided for @updateManualHint.
  ///
  /// In en, this message translates to:
  /// **'Updates are checked only when you click the button. faria2 never updates automatically.'**
  String get updateManualHint;

  /// No description provided for @checkForUpdates.
  ///
  /// In en, this message translates to:
  /// **'Check for updates'**
  String get checkForUpdates;

  /// No description provided for @checkingUpdates.
  ///
  /// In en, this message translates to:
  /// **'Checking for updates…'**
  String get checkingUpdates;

  /// No description provided for @upToDate.
  ///
  /// In en, this message translates to:
  /// **'You are up to date (v{version}).'**
  String upToDate(String version);

  /// No description provided for @updateAvailable.
  ///
  /// In en, this message translates to:
  /// **'New version available: v{version}'**
  String updateAvailable(String version);

  /// No description provided for @downloadAndInstall.
  ///
  /// In en, this message translates to:
  /// **'Download and install'**
  String get downloadAndInstall;

  /// No description provided for @downloadingUpdate.
  ///
  /// In en, this message translates to:
  /// **'Downloading update… {percent}%'**
  String downloadingUpdate(int percent);

  /// No description provided for @installingUpdate.
  ///
  /// In en, this message translates to:
  /// **'Installing update. faria2 will restart…'**
  String get installingUpdate;

  /// No description provided for @updateGithubStatus.
  ///
  /// In en, this message translates to:
  /// **'GitHub returned HTTP {status}.'**
  String updateGithubStatus(int status);

  /// No description provided for @updateInvalidResponse.
  ///
  /// In en, this message translates to:
  /// **'GitHub returned an invalid response.'**
  String get updateInvalidResponse;

  /// No description provided for @updateNoAsset.
  ///
  /// In en, this message translates to:
  /// **'No update package is available for this system.'**
  String get updateNoAsset;

  /// No description provided for @updateNetworkFailed.
  ///
  /// In en, this message translates to:
  /// **'Update check failed: {error}'**
  String updateNetworkFailed(String error);

  /// No description provided for @updateDigestMismatch.
  ///
  /// In en, this message translates to:
  /// **'The downloaded update package failed verification.'**
  String get updateDigestMismatch;

  /// No description provided for @updateArchiveInvalid.
  ///
  /// In en, this message translates to:
  /// **'The update package is invalid or unsupported.'**
  String get updateArchiveInvalid;

  /// No description provided for @updateMissingExecutable.
  ///
  /// In en, this message translates to:
  /// **'The update package does not contain faria2.'**
  String get updateMissingExecutable;

  /// No description provided for @updateTargetNotWritable.
  ///
  /// In en, this message translates to:
  /// **'The faria2 directory is not writable. Move faria2 to a writable folder and try again.'**
  String get updateTargetNotWritable;

  /// No description provided for @updatePrepareFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to prepare the update: {detail}'**
  String updatePrepareFailed(String detail);

  /// No description provided for @updateConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Install update?'**
  String get updateConfirmTitle;

  /// No description provided for @updateConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'faria2 will download and install v{version}, then restart. Save your work before continuing.'**
  String updateConfirmBody(String version);

  /// No description provided for @installUpdate.
  ///
  /// In en, this message translates to:
  /// **'Install and restart'**
  String get installUpdate;

  /// No description provided for @shortcutsSection.
  ///
  /// In en, this message translates to:
  /// **'Desktop integration'**
  String get shortcutsSection;

  /// No description provided for @shortcutsDescription.
  ///
  /// In en, this message translates to:
  /// **'Create shortcuts to launch faria2 from your desktop and application menu.'**
  String get shortcutsDescription;

  /// No description provided for @shortcutsHintLinux.
  ///
  /// In en, this message translates to:
  /// **'On Linux, faria2 creates an application-menu entry and, when available, a desktop .desktop file.'**
  String get shortcutsHintLinux;

  /// No description provided for @shortcutsHintWindows.
  ///
  /// In en, this message translates to:
  /// **'On Windows, faria2 creates both a desktop shortcut and a Start Menu shortcut.'**
  String get shortcutsHintWindows;

  /// No description provided for @createShortcuts.
  ///
  /// In en, this message translates to:
  /// **'Create shortcuts'**
  String get createShortcuts;

  /// No description provided for @shortcutsCreated.
  ///
  /// In en, this message translates to:
  /// **'Shortcuts created'**
  String get shortcutsCreated;

  /// No description provided for @shortcutsFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to create shortcuts: {error}'**
  String shortcutsFailed(String error);

  /// No description provided for @shortcutsUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Shortcuts are not supported on this system.'**
  String get shortcutsUnsupported;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}

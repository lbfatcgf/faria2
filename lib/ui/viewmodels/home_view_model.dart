import 'dart:io';

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/services.dart';

import '../../core/app_paths.dart';
import '../../core/app_settings.dart';
import '../../core/download_manager.dart';
import '../../core/engine_controller.dart';
import '../../core/localization.dart';
import '../../core/models/download_task.dart';
import '../../core/platform_launcher.dart';
import '../../core/tracker_service.dart';
import 'add_download_view_model.dart';
import 'task_action.dart';
import 'view_model.dart';

/// View model for the download-list screen.
///
/// It mirrors the shared [EngineController] and [DownloadManager] state, owns
/// the dialog guard and turns every user intent into a domain call.
class HomeViewModel extends ViewModel {
  HomeViewModel({
    required this.engine,
    required this.downloads,
    required this.paths,
    required this.onSettingsChanged,
    this.addDownloadRequests,
    this.trackerService,
  }) {
    engine.addListener(_handleDomainChange);
    downloads.addListener(_handleDomainChange);
    addDownloadRequests?.addListener(_handleAddDownloadRequest);
  }

  final EngineController engine;
  final DownloadManager downloads;
  final AppPaths paths;
  final Future<void> Function(AppSettings) onSettingsChanged;

  /// Tray "添加下载" requests; incrementing the notifier opens the add dialog.
  final ValueListenable<int>? addDownloadRequests;

  /// Shared tracker state shown in the settings page.
  final TrackerService? trackerService;

  bool _addDialogOpen = false;
  bool _addDownloadRequestPending = false;

  List<DownloadTask> get tasks => downloads.tasks;
  bool get ready => engine.isReady;
  String? get lastError => downloads.lastError;

  void _handleDomainChange() => notifyChanged();

  void _handleAddDownloadRequest() {
    if (!engine.isReady) {
      showMessage(appL10n.engineNotReady);
      return;
    }
    _addDownloadRequestPending = true;
    notifyChanged();
  }

  /// Returns true exactly once for each pending tray request.
  bool takeAddDownloadRequest() {
    final pending = _addDownloadRequestPending;
    _addDownloadRequestPending = false;
    return pending;
  }

  /// Reserves the add dialog; repeated calls are ignored while it is open.
  bool beginAddDialog() {
    if (_addDialogOpen) {
      return false;
    }
    _addDialogOpen = true;
    return true;
  }

  void endAddDialog() {
    _addDialogOpen = false;
  }

  Future<void> addDownloads(
    AddDownloadRequest request, {
    required String fallbackDir,
  }) async {
    final requestedDir = request.dir?.trim() ?? '';
    final dir = requestedDir.isEmpty ? fallbackDir : requestedDir;
    final urls = <String>[];
    final files = <String>[];
    for (final input in request.inputs) {
      if (_looksLikeSupportedUri(input)) {
        urls.add(input);
      } else if (File(input).existsSync()) {
        files.add(input);
      } else {
        showMessage(appL10n.unrecognizedInput(input));
        return;
      }
    }
    try {
      final gids = <String>[];
      if (urls.isNotEmpty) {
        gids.addAll(
          await downloads.addUris(
            urls: urls,
            dir: dir,
            out: urls.length == 1 ? request.out : null,
          ),
        );
      }
      for (final file in files) {
        gids.addAll(await downloads.addLocalFile(file, dir: dir));
      }
      showMessage(appL10n.tasksAdded(gids.length));
    } on Object catch (error) {
      showMessage(appL10n.addFailed('$error'));
    }
  }

  bool _looksLikeSupportedUri(String input) {
    final uri = Uri.tryParse(input);
    if (uri == null) {
      return false;
    }
    final scheme = uri.scheme.toLowerCase();
    return scheme == 'http' ||
        scheme == 'https' ||
        scheme == 'ftp' ||
        scheme == 'sftp' ||
        scheme == 'magnet';
  }

  Future<void> handleTaskAction(DownloadTask task, TaskAction action) async {
    try {
      switch (action) {
        case TaskAction.togglePause:
          if (task.canResume) {
            await downloads.resume(task);
          } else {
            await downloads.pause(task);
          }
        case TaskAction.openFolder:
          await PlatformLauncher.reveal(task.contentPath);
        case TaskAction.openFile:
          await PlatformLauncher.openFile(task.contentPath);
        case TaskAction.copyLink:
          final uri = task.firstUri;
          if (uri != null) {
            await Clipboard.setData(ClipboardData(text: uri));
            showMessage(appL10n.copiedDownloadLink);
          }
        case TaskAction.redownload:
          await redownloadTask(task);
        case TaskAction.remove:
          await downloads.remove(task);
          showMessage(appL10n.taskRemoved);
        case TaskAction.removeWithFiles:
          await removeTask(task, deleteFiles: true);
      }
    } on Object catch (error) {
      showMessage(appL10n.operationFailed('$error'));
    }
  }

  Future<void> redownloadTask(DownloadTask task) async {
    try {
      await downloads.redownload(task);
      showMessage(appL10n.redownloadStarted);
    } on Object catch (error) {
      showMessage(appL10n.operationFailed('$error'));
    }
  }

  /// The confirmation text used before replacing a task with a fresh download.
  String redownloadMessage(DownloadTask task) {
    return appL10n.redownloadConfirmBody(task.displayName);
  }

  Future<void> removeTask(DownloadTask task, {bool deleteFiles = false}) async {
    try {
      final deleted = await downloads.remove(task, deleteFiles: deleteFiles);
      showMessage(
        deleteFiles
            ? appL10n.taskRemovedWithFiles(deleted)
            : appL10n.taskRemoved,
      );
    } on Object catch (error) {
      showMessage(appL10n.operationFailed('$error'));
    }
  }

  /// The confirmation text used before deleting a task and its files.
  String deleteFilesMessage(DownloadTask task) {
    final fileCount = task.files.where((file) => file.path.isNotEmpty).length;
    return fileCount > 1
        ? appL10n.deleteAllFilesConfirm(fileCount, task.displayName)
        : appL10n.deleteFileConfirm(task.displayName);
  }

  Future<void> runAction(
    Future<void> Function() action,
    String successMessage,
  ) async {
    try {
      await action();
      showMessage(successMessage);
    } on Object catch (error) {
      showMessage(appL10n.operationFailed('$error'));
    }
  }

  Future<void> pauseAll() => runAction(downloads.pauseAll, appL10n.pausedAll);

  Future<void> resumeAll() =>
      runAction(downloads.resumeAll, appL10n.resumedAll);

  Future<void> clearCompleted() =>
      runAction(downloads.clearCompleted, appL10n.clearedCompleted);

  Future<void> openDirectory(String path) async {
    try {
      await PlatformLauncher.openDirectory(path);
    } on Object catch (error) {
      showMessage(appL10n.operationFailed('$error'));
    }
  }

  @override
  void dispose() {
    engine.removeListener(_handleDomainChange);
    downloads.removeListener(_handleDomainChange);
    addDownloadRequests?.removeListener(_handleAddDownloadRequest);
    super.dispose();
  }
}

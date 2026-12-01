import 'dart:async';

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_paths.dart';
import '../core/app_settings.dart';
import '../core/download_manager.dart';
import '../core/engine_controller.dart';
import '../core/models/download_task.dart';
import '../core/tracker_service.dart';
import '../l10n/app_localizations.dart';
import 'add_download_dialog.dart';
import 'settings_page.dart';
import 'view_messages.dart';
import 'viewmodels/add_download_view_model.dart';
import 'viewmodels/home_view_model.dart';
import 'viewmodels/task_action.dart';
import 'widgets/engine_panel.dart';
import 'widgets/status_bar.dart';
import 'widgets/task_tile.dart';

/// Main screen with the download list, engine bootstrap panel and actions.
class HomePage extends StatelessWidget {
  const HomePage({
    super.key,
    required this.engine,
    required this.downloads,
    required this.paths,
    required this.settings,
    required this.onSettingsChanged,
    this.addDownloadRequests,
    this.trackerService,
  });

  final EngineController engine;
  final DownloadManager downloads;
  final AppPaths paths;
  final AppSettings settings;
  final Future<void> Function(AppSettings) onSettingsChanged;

  /// Tray "添加下载" requests; incrementing the notifier opens the add dialog.
  final ValueListenable<int>? addDownloadRequests;

  /// Shared tracker state shown in the settings page.
  final TrackerService? trackerService;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<HomeViewModel>(
      create: (_) => HomeViewModel(
        engine: engine,
        downloads: downloads,
        paths: paths,
        onSettingsChanged: onSettingsChanged,
        addDownloadRequests: addDownloadRequests,
        trackerService: trackerService,
      ),
      child: _HomeView(settings: settings),
    );
  }
}

class _HomeView extends StatelessWidget {
  const _HomeView({required this.settings});

  final AppSettings settings;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final viewModel = context.watch<HomeViewModel>();
    drainViewModelMessages(context, viewModel);
    if (viewModel.takeAddDownloadRequest()) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) {
          unawaited(_startAddDownload(context, viewModel));
        }
      });
    }
    final engine = viewModel.engine;
    final downloads = viewModel.downloads;
    final tasks = viewModel.tasks;
    final ready = viewModel.ready;
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 20,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              l10n.downloadList,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            if (tasks.isNotEmpty) ...<Widget>[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${tasks.length}',
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              ),
            ],
          ],
        ),
        actions: <Widget>[
          IconButton(
            tooltip: l10n.openDownloadFolder,
            onPressed: () =>
                unawaited(viewModel.openDirectory(settings.downloadDir)),
            icon: const Icon(Icons.folder_open),
          ),
          IconButton(
            tooltip: l10n.pauseAll,
            onPressed: ready && tasks.any((task) => task.canPause)
                ? () => unawaited(viewModel.pauseAll())
                : null,
            icon: const Icon(Icons.pause),
          ),
          IconButton(
            tooltip: l10n.resumeAll,
            onPressed: ready && tasks.any((task) => task.canResume)
                ? () => unawaited(viewModel.resumeAll())
                : null,
            icon: const Icon(Icons.play_arrow),
          ),
          IconButton(
            tooltip: l10n.clearCompleted,
            onPressed: ready && tasks.any((task) => task.isComplete)
                ? () => unawaited(viewModel.clearCompleted())
                : null,
            icon: const Icon(Icons.cleaning_services_outlined),
          ),
          const SizedBox(width: 4),
          IconButton(
            tooltip: l10n.settings,
            onPressed: () => unawaited(_openSettings(context, viewModel)),
            icon: const Icon(Icons.settings_outlined),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ready
          ? _buildReadyBody(context, viewModel, tasks)
          : EnginePanel(
              engine: engine,
              paths: viewModel.paths,
              onRetry: () => unawaited(engine.start()),
              onReinstall: () => unawaited(engine.reinstall()),
              onOpenSettings: () =>
                  unawaited(_openSettings(context, viewModel)),
            ),
      bottomNavigationBar: StatusBar(engine: engine, downloads: downloads),
      floatingActionButton: ready
          ? FloatingActionButton.extended(
              onPressed: () => unawaited(_startAddDownload(context, viewModel)),
              icon: const Icon(Icons.add),
              label: Text(l10n.newDownload),
            )
          : null,
    );
  }

  Widget _buildReadyBody(
    BuildContext context,
    HomeViewModel viewModel,
    List<DownloadTask> tasks,
  ) {
    final error = viewModel.lastError;
    return Column(
      children: <Widget>[
        if (error != null) _errorBanner(context, viewModel, error),
        Expanded(
          child: tasks.isEmpty
              ? _emptyState(context, viewModel)
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 96),
                  itemCount: tasks.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final task = tasks[index];
                    return TaskTile(
                      key: ValueKey<String>(task.gid),
                      task: task,
                      onAction: (action) => unawaited(
                        _handleTaskAction(context, viewModel, task, action),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _errorBanner(
    BuildContext context,
    HomeViewModel viewModel,
    String message,
  ) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: scheme.errorContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: <Widget>[
          Icon(Icons.warning_amber_rounded, color: scheme.onErrorContainer),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: scheme.onErrorContainer),
            ),
          ),
          TextButton(
            onPressed: viewModel.downloads.refresh,
            child: Text(AppLocalizations.of(context).retry),
          ),
        ],
      ),
    );
  }

  Widget _emptyState(BuildContext context, HomeViewModel viewModel) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(
            Icons.inbox_outlined,
            size: 64,
            color: scheme.onSurfaceVariant.withValues(alpha: 0.6),
          ),
          const SizedBox(height: 14),
          Text(
            l10n.noDownloadsTitle,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 6),
          Text(
            l10n.noDownloadsHint,
            textAlign: TextAlign.center,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 22),
          FilledButton.icon(
            onPressed: () => unawaited(_startAddDownload(context, viewModel)),
            icon: const Icon(Icons.add),
            label: Text(l10n.newDownload),
          ),
        ],
      ),
    );
  }

  Future<void> _startAddDownload(
    BuildContext context,
    HomeViewModel viewModel,
  ) async {
    if (!viewModel.beginAddDialog()) {
      return;
    }
    try {
      final request = await showDialog<AddDownloadRequest>(
        context: context,
        builder: (context) =>
            AddDownloadDialog(defaultDir: settings.downloadDir),
      );
      if (request == null || viewModel.isDisposed) {
        return;
      }
      await viewModel.addDownloads(request, fallbackDir: settings.downloadDir);
    } finally {
      viewModel.endAddDialog();
    }
  }

  Future<void> _handleTaskAction(
    BuildContext context,
    HomeViewModel viewModel,
    DownloadTask task,
    TaskAction action,
  ) async {
    if (action == TaskAction.redownload) {
      final confirmed = await _confirmRedownload(context, viewModel, task);
      if (!confirmed) {
        return;
      }
      await viewModel.redownloadTask(task);
      return;
    }
    if (action == TaskAction.removeWithFiles) {
      final confirmed = await _confirmDeleteFiles(context, viewModel, task);
      if (!confirmed) {
        return;
      }
      await viewModel.removeTask(task, deleteFiles: true);
      return;
    }
    await viewModel.handleTaskAction(task, action);
  }

  Future<bool> _confirmRedownload(
    BuildContext context,
    HomeViewModel viewModel,
    DownloadTask task,
  ) async {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.redownloadConfirmTitle),
        content: Text(viewModel.redownloadMessage(task)),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(AppLocalizations.of(context).cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: scheme.error),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(AppLocalizations.of(context).redownload),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  Future<bool> _confirmDeleteFiles(
    BuildContext context,
    HomeViewModel viewModel,
    DownloadTask task,
  ) async {
    final scheme = Theme.of(context).colorScheme;
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.of(context).removeAndDeleteFilesTitle),
        content: Text(viewModel.deleteFilesMessage(task)),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(AppLocalizations.of(context).cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: scheme.error),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(AppLocalizations.of(context).delete),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  Future<void> _openSettings(
    BuildContext context,
    HomeViewModel viewModel,
  ) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => SettingsPage(
          initial: settings,
          paths: viewModel.paths,
          engine: viewModel.engine,
          trackerService: viewModel.trackerService,
          onSaved: viewModel.onSettingsChanged,
        ),
      ),
    );
  }
}

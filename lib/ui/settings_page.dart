import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../core/app_paths.dart';
import '../core/app_settings.dart';
import '../core/app_version.dart';
import '../core/engine_controller.dart';
import '../core/platform_launcher.dart';
import '../core/tracker_service.dart';
import '../l10n/app_localizations.dart';
import 'view_messages.dart';
import 'viewmodels/settings_view_model.dart';
import 'widgets/path_picker_dialog.dart';

/// Settings form; saves through [onSaved] and then closes itself.
class SettingsPage extends StatelessWidget {
  const SettingsPage({
    super.key,
    required this.initial,
    required this.paths,
    required this.engine,
    required this.onSaved,
    this.trackerService,
  });

  final AppSettings initial;
  final AppPaths paths;
  final EngineController engine;
  final Future<void> Function(AppSettings) onSaved;

  /// Shared tracker state used for the status line and manual refresh.
  final TrackerService? trackerService;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<SettingsViewModel>(
      create: (_) => SettingsViewModel(
        initial: initial,
        paths: paths,
        engine: engine,
        onSaved: onSaved,
        trackerService: trackerService,
      ),
      child: const _SettingsView(),
    );
  }
}

class _SettingsView extends StatelessWidget {
  const _SettingsView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final viewModel = context.watch<SettingsViewModel>();
    drainViewModelMessages(context, viewModel);
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.settings),
          actions: <Widget>[
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: TextButton.icon(
                onPressed: viewModel.saving
                    ? null
                    : () => unawaited(_save(context, viewModel)),
                icon: viewModel.saving
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.save_outlined),
                label: Text(l10n.save),
              ),
            ),
          ],
          bottom: TabBar(
            tabs: <Widget>[
              Tab(text: l10n.generalTab),
              Tab(text: l10n.aria2Tab),
            ],
          ),
        ),
        body: Form(
          key: viewModel.formKey,
          child: TabBarView(
            children: <Widget>[
              _generalTab(context, viewModel, l10n),
              _aria2Tab(context, viewModel, l10n),
            ],
          ),
        ),
      ),
    );
  }

  Widget _generalTab(
    BuildContext context,
    SettingsViewModel viewModel,
    AppLocalizations l10n,
  ) {
    return ListView(
      key: const PageStorageKey<String>('settings-general'),
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: <Widget>[
        _section(context, l10n.downloadSection, <Widget>[
          TextFormField(
            controller: viewModel.downloadDir,
            decoration: InputDecoration(
              labelText: l10n.defaultDownloadDir,
              prefixIcon: const Icon(Icons.folder_outlined),
              suffixIcon: IconButton(
                tooltip: l10n.chooseFolder,
                onPressed: () => unawaited(_pickDirectory(context, viewModel)),
                icon: const Icon(Icons.folder_open),
              ),
            ),
            validator: viewModel.validateDownloadDir,
          ),
        ]),
        const SizedBox(height: 16),
        _section(context, l10n.appearanceSection, <Widget>[
          Text(
            l10n.interfaceTheme,
            style: Theme.of(context).textTheme.labelLarge,
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SegmentedButton<AppThemeMode>(
              segments: <ButtonSegment<AppThemeMode>>[
                ButtonSegment<AppThemeMode>(
                  value: AppThemeMode.system,
                  label: Text(l10n.themeSystem),
                  icon: const Icon(Icons.brightness_auto_outlined),
                ),
                ButtonSegment<AppThemeMode>(
                  value: AppThemeMode.light,
                  label: Text(l10n.themeLight),
                  icon: const Icon(Icons.light_mode_outlined),
                ),
                ButtonSegment<AppThemeMode>(
                  value: AppThemeMode.dark,
                  label: Text(l10n.themeDark),
                  icon: const Icon(Icons.dark_mode_outlined),
                ),
              ],
              selected: <AppThemeMode>{viewModel.themeMode},
              onSelectionChanged: (selection) =>
                  viewModel.setThemeMode(selection.first),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            l10n.languageLabel,
            style: Theme.of(context).textTheme.labelLarge,
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SegmentedButton<AppLanguage>(
              segments: <ButtonSegment<AppLanguage>>[
                ButtonSegment<AppLanguage>(
                  value: AppLanguage.system,
                  label: Text(l10n.languageSystem),
                  icon: const Icon(Icons.language),
                ),
                ButtonSegment<AppLanguage>(
                  value: AppLanguage.chinese,
                  label: Text(l10n.languageChinese),
                ),
                ButtonSegment<AppLanguage>(
                  value: AppLanguage.english,
                  label: Text(l10n.languageEnglish),
                ),
              ],
              selected: <AppLanguage>{viewModel.language},
              onSelectionChanged: (selection) =>
                  viewModel.setLanguage(selection.first),
            ),
          ),
          const SizedBox(height: 18),
          Text(l10n.fontLabel, style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SegmentedButton<AppFontSource>(
              segments: <ButtonSegment<AppFontSource>>[
                ButtonSegment<AppFontSource>(
                  value: AppFontSource.defaultFont,
                  label: Text(l10n.fontSourceDefault),
                ),
                ButtonSegment<AppFontSource>(
                  value: AppFontSource.system,
                  label: Text(l10n.fontSourceSystem),
                  icon: const Icon(Icons.font_download_outlined),
                ),
                ButtonSegment<AppFontSource>(
                  value: AppFontSource.file,
                  label: Text(l10n.fontSourceFile),
                  icon: const Icon(Icons.file_open_outlined),
                ),
              ],
              selected: <AppFontSource>{viewModel.fontSource},
              onSelectionChanged: (selection) =>
                  viewModel.setFontSource(selection.first),
            ),
          ),
          if (viewModel.fontSource == AppFontSource.system) ...<Widget>[
            const SizedBox(height: 12),
            if (viewModel.fontListLoading)
              const LinearProgressIndicator()
            else if (viewModel.systemFonts.isEmpty)
              Text(
                l10n.noSystemFonts,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              )
            else
              DropdownButtonFormField<String>(
                key: ValueKey<String>('font-family-${viewModel.fontFamily}'),
                initialValue:
                    viewModel.systemFonts.contains(viewModel.fontFamily)
                    ? viewModel.fontFamily
                    : null,
                items: <DropdownMenuItem<String>>[
                  for (final font in viewModel.systemFonts)
                    DropdownMenuItem<String>(
                      value: font,
                      child: Text(
                        font,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: viewModel.setSystemFont,
                isExpanded: true,
                menuMaxHeight: 360,
                decoration: InputDecoration(
                  labelText: l10n.systemFontLabel,
                  hintText: l10n.systemFontHint,
                  prefixIcon: const Icon(Icons.font_download_outlined),
                ),
              ),
          ],
          if (viewModel.fontSource == AppFontSource.file) ...<Widget>[
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  child: TextField(
                    controller: viewModel.fontFile,
                    readOnly: true,
                    decoration: InputDecoration(
                      labelText: l10n.fontFileLabel,
                      hintText: l10n.fontFileHint,
                      prefixIcon: const Icon(Icons.font_download_outlined),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: OutlinedButton.icon(
                    onPressed: () =>
                        unawaited(_pickFontFile(context, viewModel)),
                    icon: const Icon(Icons.folder_open),
                    label: Text(l10n.chooseFontFile),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              l10n.fontFileHelp,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Theme.of(
                context,
              ).colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              l10n.fontPreview,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontFamily: viewModel.previewFontFamily,
              ),
            ),
          ),
        ]),
        const SizedBox(height: 16),
        _section(context, l10n.windowTraySection, <Widget>[
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: viewModel.startMinimized,
            onChanged: viewModel.setStartMinimized,
            title: Text(l10n.startMinimizedTitle),
            subtitle: Text(l10n.startMinimizedSubtitle),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: viewModel.minimizeToTray,
            onChanged: viewModel.setMinimizeToTray,
            title: Text(l10n.minimizeToTrayTitle),
            subtitle: Text(l10n.minimizeToTraySubtitle),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.trayHint,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ]),
        const SizedBox(height: 16),
        _section(context, l10n.shortcutsSection, <Widget>[
          Text(
            l10n.shortcutsDescription,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            Platform.isWindows
                ? l10n.shortcutsHintWindows
                : l10n.shortcutsHintLinux,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: viewModel.creatingShortcuts
                ? null
                : () => unawaited(viewModel.createShortcuts()),
            icon: viewModel.creatingShortcuts
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.add_to_home_screen),
            label: Text(l10n.createShortcuts),
          ),
        ]),
        const SizedBox(height: 16),
        _section(context, l10n.updateSection, <Widget>[
          _updateContent(context, viewModel, l10n),
        ]),
        const SizedBox(height: 16),
        _section(context, l10n.aboutSection, <Widget>[
          Text(
            'faria2 $appVersion',
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 6),
          Text(
            l10n.aboutDescription,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 10),
          SelectableText(
            l10n.cacheConfigDirs(
              viewModel.paths.cacheDir.path,
              viewModel.paths.supportDir.path,
            ),
            style: Theme.of(context).textTheme.labelSmall,
          ),
          const SizedBox(height: 8),
          Text(
            l10n.licenseDescription,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () => showLicensePage(
              context: context,
              applicationName: 'faria2',
              applicationVersion: appVersion,
              applicationLegalese: 'MIT License',
            ),
            icon: const Icon(Icons.article_outlined, size: 18),
            label: Text(l10n.openSourceLicenses),
          ),
        ]),
      ],
    );
  }

  Widget _aria2Tab(
    BuildContext context,
    SettingsViewModel viewModel,
    AppLocalizations l10n,
  ) {
    return ListView(
      key: const PageStorageKey<String>('settings-aria2'),
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: <Widget>[
        _section(context, l10n.aria2EngineSection, <Widget>[
          _engineStatus(context, viewModel),
          const SizedBox(height: 18),
          TextFormField(
            controller: viewModel.aria2Path,
            decoration: InputDecoration(
              labelText: l10n.aria2cPathOptional,
              hintText: l10n.aria2cPathHint,
              prefixIcon: const Icon(Icons.terminal_outlined),
              suffixIcon: IconButton(
                tooltip: l10n.chooseAria2c,
                onPressed: () =>
                    unawaited(_pickAria2Binary(context, viewModel)),
                icon: const Icon(Icons.folder_open),
              ),
            ),
            validator: viewModel.validateAria2Path,
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              OutlinedButton.icon(
                onPressed: () => unawaited(viewModel.restartEngine()),
                icon: const Icon(Icons.restart_alt),
                label: Text(l10n.restartEngine),
              ),
              OutlinedButton.icon(
                onPressed: () =>
                    unawaited(_confirmReinstall(context, viewModel)),
                icon: const Icon(Icons.replay),
                label: Text(l10n.reinstallAria2),
              ),
              OutlinedButton.icon(
                onPressed: () => unawaited(
                  PlatformLauncher.openDirectory(viewModel.paths.cacheDir.path),
                ),
                icon: const Icon(Icons.folder_open),
                label: Text(l10n.openCacheDirectory),
              ),
              OutlinedButton.icon(
                onPressed: () => unawaited(
                  PlatformLauncher.openFile(viewModel.paths.aria2LogFile.path),
                ),
                icon: const Icon(Icons.description_outlined),
                label: Text(l10n.viewLog),
              ),
            ],
          ),
        ]),
        const SizedBox(height: 16),
        _section(context, l10n.connectionSpeedSection, <Widget>[
          _slider(
            context,
            label: l10n.maxConcurrentDownloadsLabel,
            description: l10n.maxConcurrentDownloadsDescription,
            value: viewModel.maxConcurrentDownloads,
            min: 1,
            max: 16,
            onChanged: viewModel.setMaxConcurrentDownloads,
          ),
          _slider(
            context,
            label: l10n.maxConnectionsPerServerLabel,
            description: l10n.maxConnectionsPerServerDescription,
            value: viewModel.maxConnectionPerServer,
            min: 1,
            max: 16,
            onChanged: viewModel.setMaxConnectionPerServer,
          ),
          _slider(
            context,
            label: l10n.splitLabel,
            description: l10n.splitDescription,
            value: viewModel.split,
            min: 1,
            max: 16,
            onChanged: viewModel.setSplit,
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: viewModel.speedLimit,
            decoration: InputDecoration(
              labelText: l10n.speedLimitOptional,
              hintText: l10n.speedLimitHint,
              prefixIcon: const Icon(Icons.speed_outlined),
            ),
            validator: viewModel.validateSpeedLimit,
          ),
          const SizedBox(height: 18),
          TextFormField(
            controller: viewModel.rpcPort,
            keyboardType: TextInputType.number,
            inputFormatters: <TextInputFormatter>[
              FilteringTextInputFormatter.digitsOnly,
            ],
            decoration: InputDecoration(
              labelText: l10n.rpcPortLabel,
              hintText: l10n.rpcPortHint,
              prefixIcon: const Icon(Icons.settings_ethernet),
            ),
            validator: viewModel.validateRpcPort,
          ),
          const SizedBox(height: 18),
          TextFormField(
            controller: viewModel.rpcSecret,
            decoration: InputDecoration(
              labelText: l10n.rpcSecretOptional,
              hintText: l10n.rpcSecretHint,
              helperText: l10n.rpcSecretHelper,
              helperMaxLines: 2,
              prefixIcon: const Icon(Icons.key_outlined),
              suffixIcon: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  IconButton(
                    tooltip: l10n.copyKey,
                    onPressed: () => unawaited(viewModel.copyRpcSecret()),
                    icon: const Icon(Icons.copy, size: 18),
                  ),
                  IconButton(
                    tooltip: l10n.regenerate,
                    onPressed: viewModel.regenerateRpcSecret,
                    icon: const Icon(Icons.autorenew, size: 18),
                  ),
                ],
              ),
            ),
          ),
        ]),
        const SizedBox(height: 16),
        _section(context, l10n.networkProxySection, <Widget>[
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: viewModel.useProxy,
            onChanged: viewModel.setUseProxy,
            title: Text(l10n.useProxyTitle),
            subtitle: Text(l10n.useProxySubtitle),
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: viewModel.proxyUrl,
            enabled: viewModel.useProxy,
            decoration: InputDecoration(
              labelText: l10n.proxyAddressLabel,
              hintText: l10n.proxyAddressHint,
              helperText: l10n.proxyAddressHelper,
              helperMaxLines: 2,
              prefixIcon: const Icon(Icons.router_outlined),
            ),
            validator: viewModel.validateProxyUrl,
          ),
        ]),
        const SizedBox(height: 16),
        _section(context, 'BitTorrent Tracker', <Widget>[
          _trackerStatus(context, viewModel),
          const SizedBox(height: 12),
          Text(
            l10n.defaultSubscriptionLinks,
            style: Theme.of(context).textTheme.labelLarge,
          ),
          const SizedBox(height: 6),
          for (final url in TrackerService.defaultUrls)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: SelectableText(
                url,
                style: Theme.of(context).textTheme.labelSmall,
              ),
            ),
          const SizedBox(height: 12),
          Text(
            l10n.extraSubscriptionLinks,
            style: Theme.of(context).textTheme.labelLarge,
          ),
          const SizedBox(height: 6),
          if (viewModel.trackerUrls.isEmpty)
            Text(
              l10n.noExtraLinks,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          for (final url in viewModel.trackerUrls)
            Row(
              children: <Widget>[
                Expanded(
                  child: SelectableText(
                    url,
                    maxLines: 1,
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                ),
                IconButton(
                  tooltip: l10n.deleteLink,
                  visualDensity: VisualDensity.compact,
                  onPressed: () => viewModel.removeTrackerUrl(url),
                  icon: const Icon(Icons.close, size: 16),
                ),
              ],
            ),
          TextFormField(
            controller: viewModel.newTrackerUrl,
            decoration: InputDecoration(
              labelText: l10n.addSubscriptionLink,
              hintText: l10n.addSubscriptionLinkHint,
              suffixIcon: IconButton(
                tooltip: l10n.addLink,
                onPressed: viewModel.addTrackerUrl,
                icon: const Icon(Icons.add),
              ),
            ),
            onFieldSubmitted: (_) => viewModel.addTrackerUrl(),
          ),
          const SizedBox(height: 16),
          Text(
            l10n.manualTracker,
            style: Theme.of(context).textTheme.labelLarge,
          ),
          const SizedBox(height: 6),
          TextFormField(
            controller: viewModel.manualTrackers,
            minLines: 3,
            maxLines: 6,
            decoration: InputDecoration(
              hintText: l10n.manualTrackerHint,
              alignLabelWithHint: true,
            ),
            validator: viewModel.validateManualTrackers,
          ),
          const SizedBox(height: 6),
          Text(
            l10n.manualTrackerHelp,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ]),
        const SizedBox(height: 16),
      ],
    );
  }

  Future<void> _save(BuildContext context, SettingsViewModel viewModel) async {
    final saved = await viewModel.save();
    if (saved && context.mounted) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _pickDirectory(
    BuildContext context,
    SettingsViewModel viewModel,
  ) async {
    final path = await showDialog<String>(
      context: context,
      builder: (context) =>
          PathPickerDialog(initialPath: viewModel.downloadDir.text.trim()),
    );
    if (path != null && !viewModel.isDisposed) {
      viewModel.setDownloadDir(path);
    }
  }

  Future<void> _pickAria2Binary(
    BuildContext context,
    SettingsViewModel viewModel,
  ) async {
    final path = await showDialog<String>(
      context: context,
      builder: (context) => PathPickerDialog(
        initialPath: viewModel.aria2Path.text.trim().isEmpty
            ? viewModel.paths.cacheDir.path
            : viewModel.aria2Path.text.trim(),
        selectFile: true,
      ),
    );
    if (path != null && !viewModel.isDisposed) {
      viewModel.setAria2Path(path);
    }
  }

  Future<void> _pickFontFile(
    BuildContext context,
    SettingsViewModel viewModel,
  ) async {
    final path = await showDialog<String>(
      context: context,
      builder: (context) => PathPickerDialog(
        initialPath: viewModel.fontPath.isEmpty
            ? viewModel.paths.cacheDir.path
            : viewModel.fontPath,
        selectFile: true,
        fileExtensions: const <String>['.ttf', '.otf'],
      ),
    );
    if (path != null && !viewModel.isDisposed) {
      await viewModel.setFontFile(path);
    }
  }

  Widget _updateContent(
    BuildContext context,
    SettingsViewModel viewModel,
    AppLocalizations l10n,
  ) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final state = viewModel.updateState;
    final release = viewModel.availableUpdate;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          l10n.currentVersion(appVersion),
          style: theme.textTheme.bodyMedium,
        ),
        const SizedBox(height: 4),
        Text(
          l10n.updateManualHint,
          style: theme.textTheme.labelSmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            if (state == UpdateCheckState.available)
              FilledButton.icon(
                onPressed: () =>
                    unawaited(_confirmInstallUpdate(context, viewModel)),
                icon: const Icon(Icons.system_update_alt),
                label: Text(l10n.downloadAndInstall),
              )
            else
              OutlinedButton.icon(
                onPressed: viewModel.updateBusy
                    ? null
                    : () => unawaited(viewModel.checkForUpdates()),
                icon: const Icon(Icons.refresh),
                label: Text(l10n.checkForUpdates),
              ),
            if (state == UpdateCheckState.available)
              TextButton.icon(
                onPressed: viewModel.updateBusy
                    ? null
                    : () => unawaited(viewModel.checkForUpdates()),
                icon: const Icon(Icons.refresh, size: 16),
                label: Text(l10n.checkForUpdates),
              ),
          ],
        ),
        const SizedBox(height: 10),
        if (state == UpdateCheckState.checking)
          Row(
            children: <Widget>[
              const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              const SizedBox(width: 8),
              Expanded(child: Text(l10n.checkingUpdates)),
            ],
          ),
        if (state == UpdateCheckState.downloading) ...<Widget>[
          LinearProgressIndicator(value: viewModel.updateProgress),
          const SizedBox(height: 8),
          Text(
            l10n.downloadingUpdate((viewModel.updateProgress * 100).round()),
          ),
        ],
        if (state == UpdateCheckState.upToDate) Text(l10n.upToDate(appVersion)),
        if (state == UpdateCheckState.available && release != null)
          Text(l10n.updateAvailable(release.version)),
        if (state == UpdateCheckState.installing) Text(l10n.installingUpdate),
        if (state == UpdateCheckState.error)
          Text(
            viewModel.updateError ?? l10n.unknownError,
            style: TextStyle(color: scheme.error),
          ),
      ],
    );
  }

  Future<void> _confirmInstallUpdate(
    BuildContext context,
    SettingsViewModel viewModel,
  ) async {
    final release = viewModel.availableUpdate;
    if (release == null) {
      return;
    }
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.updateConfirmTitle),
        content: Text(l10n.updateConfirmBody(release.version)),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.installUpdate),
          ),
        ],
      ),
    );
    if (confirmed == true && !viewModel.isDisposed) {
      await viewModel.installUpdate();
    }
  }

  Future<void> _confirmReinstall(
    BuildContext context,
    SettingsViewModel viewModel,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.of(context).reinstallConfirmTitle),
        content: Text(AppLocalizations.of(context).reinstallConfirmBody),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(AppLocalizations.of(context).cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(AppLocalizations.of(context).reinstall),
          ),
        ],
      ),
    );
    if (confirmed == true && !viewModel.isDisposed) {
      await viewModel.reinstall();
    }
  }

  Widget _trackerStatus(BuildContext context, SettingsViewModel viewModel) {
    if (viewModel.trackerService == null) {
      return const SizedBox.shrink();
    }
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final updated = viewModel.trackerLastUpdated;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            if (viewModel.isLoadingTrackers)
              const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            else
              Icon(Icons.public, size: 16, color: scheme.primary),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                l10n.trackerSummary(
                  viewModel.trackerCount,
                  viewModel.urlTrackerCount,
                  viewModel.manualTrackerCount,
                ),
                style: theme.textTheme.labelMedium,
              ),
            ),
          ],
        ),
        if (updated != null) ...<Widget>[
          const SizedBox(height: 4),
          Text(
            l10n.trackerLastUpdated(
              updated.toLocal().toString().split('.').first,
            ),
            style: theme.textTheme.labelSmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
        if (viewModel.trackerError != null) ...<Widget>[
          const SizedBox(height: 4),
          Text(
            viewModel.trackerError!,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelSmall?.copyWith(color: scheme.error),
          ),
        ],
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: viewModel.isLoadingTrackers
              ? null
              : () => unawaited(viewModel.refreshTrackers()),
          icon: const Icon(Icons.refresh, size: 16),
          label: Text(l10n.refreshTracker),
        ),
      ],
    );
  }

  Widget _engineStatus(BuildContext context, SettingsViewModel viewModel) {
    final l10n = AppLocalizations.of(context);
    final engine = viewModel.engine;
    final scheme = Theme.of(context).colorScheme;
    final location = engine.location;
    final running = engine.isReady;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: running ? const Color(0xFF2E9E63) : scheme.outline,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                running ? l10n.running : engine.status,
                style: Theme.of(context).textTheme.labelLarge,
              ),
              const Spacer(),
              if (engine.aria2Version != null)
                Text(
                  'aria2 ${engine.aria2Version}',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          _infoRow(context, l10n.executable, location?.path ?? l10n.notFound),
          _infoRow(context, l10n.source, location?.sourceLabel ?? '-'),
          _infoRow(
            context,
            l10n.rpcPortInfo,
            engine.rpcPort == 0 ? '-' : '${engine.rpcPort}',
          ),
          _infoRow(
            context,
            l10n.rpcAuth,
            engine.settings.rpcSecret.isEmpty
                ? l10n.rpcAuthDisabled
                : l10n.rpcAuthEnabled,
          ),
          _endpointRow(
            context,
            viewModel,
            'WebSocket',
            engine.rpcPort == 0
                ? null
                : 'ws://127.0.0.1:${engine.rpcPort}/jsonrpc',
          ),
          _endpointRow(
            context,
            viewModel,
            'HTTP',
            engine.rpcPort == 0
                ? null
                : 'http://127.0.0.1:${engine.rpcPort}/jsonrpc',
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton.icon(
              onPressed: () => unawaited(viewModel.copyRpcInfo()),
              icon: const Icon(Icons.link, size: 16),
              label: Text(l10n.copyConnectionInfo),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            engine.settings.rpcSecret.isEmpty
                ? l10n.rpcNoKeyHint
                : l10n.rpcKeyHint,
            style: Theme.of(
              context,
            ).textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
          _infoRow(
            context,
            l10n.engineDirectory,
            viewModel.paths.engineRoot.path,
          ),
          if (engine.skippedCandidates.isNotEmpty) ...<Widget>[
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: scheme.errorContainer.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Icon(
                        Icons.warning_amber_rounded,
                        size: 16,
                        color: scheme.error,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          l10n.skippedCandidates(
                            engine.skippedCandidates.length,
                          ),
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(color: scheme.onErrorContainer),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  for (final item in engine.skippedCandidates)
                    Text(
                      item,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: scheme.onErrorContainer,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _endpointRow(
    BuildContext context,
    SettingsViewModel viewModel,
    String label,
    String? value,
  ) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 1),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(
            width: 88,
            child: Text(
              label,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: SelectableText(
              value ?? '-',
              maxLines: 2,
              style: Theme.of(context).textTheme.labelSmall,
            ),
          ),
          if (value != null)
            IconButton(
              tooltip: l10n.copyEndpointTooltip(label),
              visualDensity: VisualDensity.compact,
              onPressed: () => unawaited(
                viewModel.copyText(value, l10n.endpointCopied(label)),
              ),
              icon: const Icon(Icons.copy, size: 15),
            ),
        ],
      ),
    );
  }

  Widget _infoRow(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(
            width: 88,
            child: Text(
              label,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: SelectableText(
              value,
              maxLines: 3,
              style: Theme.of(context).textTheme.labelSmall,
            ),
          ),
        ],
      ),
    );
  }

  Widget _slider(
    BuildContext context, {
    required String label,
    required String description,
    required int value,
    required int min,
    required int max,
    required ValueChanged<int> onChanged,
  }) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Text(label, style: theme.textTheme.labelLarge),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '$value',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.onPrimaryContainer,
                  ),
                ),
              ),
            ],
          ),
          Slider(
            value: value.toDouble(),
            min: min.toDouble(),
            max: max.toDouble(),
            divisions: max - min,
            label: '$value',
            onChanged: (next) => onChanged(next.round()),
          ),
          Text(
            description,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _section(BuildContext context, String title, List<Widget> children) {
    final theme = Theme.of(context);
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(title, style: theme.textTheme.titleMedium),
            const SizedBox(height: 16),
            ...children,
          ],
        ),
      ),
    );
  }
}

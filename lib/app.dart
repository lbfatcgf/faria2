import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/localization.dart';
import 'l10n/app_localizations.dart';
import 'ui/home_page.dart';
import 'ui/theme.dart';
import 'ui/viewmodels/app_view_model.dart';
import 'ui/window/window_shell.dart';

/// Root widget: provides the application view model and renders its state.
class Faria2App extends StatelessWidget {
  const Faria2App({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<AppViewModel>(
      create: (_) => AppViewModel(),
      child: const _Faria2AppView(),
    );
  }
}

class _Faria2AppView extends StatelessWidget {
  const _Faria2AppView();

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<AppViewModel>();
    return MaterialApp(
      title: 'faria2',
      debugShowCheckedModeBanner: false,
      theme: buildFaria2Theme(
        Brightness.light,
        fontFamily: viewModel.fontFamily,
      ),
      darkTheme: buildFaria2Theme(
        Brightness.dark,
        fontFamily: viewModel.fontFamily,
      ),
      themeMode: viewModel.themeMode,
      locale: viewModel.locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) {
        // Keep view models and core services in sync with the active locale.
        setAppLocalizations(AppLocalizations.of(context));
        return WindowShell(
          downloads: viewModel.downloads,
          engine: viewModel.engine,
          trayAvailable: viewModel.trayReady,
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: _buildHome(viewModel),
    );
  }

  Widget _buildHome(AppViewModel viewModel) {
    final error = viewModel.fatalError;
    if (error != null) {
      return _FatalErrorPage(error: error, onRetry: viewModel.retry);
    }
    final engine = viewModel.engine;
    final downloads = viewModel.downloads;
    final paths = viewModel.paths;
    final settings = viewModel.settings;
    if (engine == null ||
        downloads == null ||
        paths == null ||
        settings == null) {
      return const _SplashScreen();
    }
    return HomePage(
      engine: engine,
      downloads: downloads,
      paths: paths,
      settings: settings,
      onSettingsChanged: viewModel.applySettings,
      addDownloadRequests: viewModel.addDownloadRequests,
      trackerService: viewModel.trackerService,
    );
  }
}

class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              Icons.download_for_offline_outlined,
              size: 64,
              color: scheme.primary,
            ),
            const SizedBox(height: 20),
            Text('faria2', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(
              l10n.appInitializing,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 24),
            const SizedBox(width: 220, child: LinearProgressIndicator()),
          ],
        ),
      ),
    );
  }
}

class _FatalErrorPage extends StatelessWidget {
  const _FatalErrorPage({required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Icon(Icons.error_outline, size: 56, color: scheme.error),
                const SizedBox(height: 16),
                Text(
                  l10n.appStartupFailed,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                SelectableText(
                  '$error',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh),
                  label: Text(l10n.retry),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

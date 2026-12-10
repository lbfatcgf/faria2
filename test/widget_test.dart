import 'dart:io';

import 'package:faria2/core/app_paths.dart';
import 'package:faria2/core/app_settings.dart';
import 'package:faria2/core/download_manager.dart';
import 'package:faria2/core/engine_controller.dart';
import 'package:faria2/core/models/download_task.dart';
import 'package:faria2/l10n/app_localizations.dart';
import 'package:faria2/ui/home_page.dart';
import 'package:faria2/ui/settings_page.dart';
import 'package:faria2/ui/theme.dart';
import 'package:faria2/ui/widgets/status_bar.dart';
import 'package:faria2/ui/widgets/task_tile.dart';
import 'package:faria2/ui/window/window_resize_handles.dart';
import 'package:faria2/ui/window/window_shell.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Finder _settingsScrollable(String key) => find
    .descendant(
      of: find.byKey(PageStorageKey<String>(key)),
      matching: find.byType(Scrollable),
    )
    .first;

Widget _localizedApp({
  required Widget home,
  Locale locale = const Locale('zh'),
  Widget Function(BuildContext context, Widget? child)? builder,
}) {
  return MaterialApp(
    theme: buildFaria2Theme(Brightness.light),
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    builder: builder,
    home: home,
  );
}

void main() {
  testWidgets('status bar shows the engine state', (tester) async {
    final paths = AppPaths(
      cacheDir: Directory('/tmp/faria2-test/cache'),
      supportDir: Directory('/tmp/faria2-test/support'),
      downloadsDir: Directory('/tmp/faria2-test/downloads'),
    );
    final engine = EngineController(
      paths: paths,
      settings: AppSettings.defaults('/tmp/faria2-test/downloads'),
    );
    final downloads = DownloadManager();
    addTearDown(engine.dispose);
    addTearDown(downloads.dispose);

    await tester.pumpWidget(
      _localizedApp(
        home: Scaffold(
          bottomNavigationBar: StatusBar(engine: engine, downloads: downloads),
        ),
      ),
    );

    expect(find.textContaining('尚未启动'), findsOneWidget);
    expect(find.textContaining('0 B/s'), findsWidgets);
  });

  testWidgets('task tile renders name, state and progress', (tester) async {
    final task = DownloadTask.fromJson(<String, dynamic>{
      'gid': 'gid-1',
      'status': 'active',
      'totalLength': '2048',
      'completedLength': '1024',
      'downloadSpeed': '1024',
      'uploadSpeed': '0',
      'connections': '2',
      'dir': '/tmp',
      'files': <dynamic>[
        <String, dynamic>{
          'index': '1',
          'path': '/tmp/example.bin',
          'length': '2048',
          'completedLength': '1024',
          'selected': 'true',
        },
      ],
    });

    await tester.pumpWidget(
      _localizedApp(
        home: Scaffold(
          body: TaskTile(task: task, onAction: (action) {}),
        ),
      ),
    );

    expect(find.text('example.bin'), findsOneWidget);
    expect(find.text('下载中'), findsOneWidget);
    expect(
      find.text('1.0 KiB / 2.0 KiB · 1.0 KiB/s · 剩余 00:00:01 · 2 连接'),
      findsOneWidget,
    );
    final indicator = tester.widget<LinearProgressIndicator>(
      find.byType(LinearProgressIndicator),
    );
    expect(indicator.value, closeTo(0.5, 0.0001));
  });

  testWidgets('completed task offers the redownload action', (tester) async {
    final task = DownloadTask.fromJson(<String, dynamic>{
      'gid': 'done-1',
      'status': 'complete',
      'totalLength': '2048',
      'completedLength': '2048',
      'downloadSpeed': '0',
      'uploadSpeed': '0',
      'connections': '0',
      'dir': '/tmp',
      'files': <dynamic>[
        <String, dynamic>{
          'index': '1',
          'path': '/tmp/example.bin',
          'length': '2048',
          'completedLength': '2048',
          'selected': 'true',
          'uris': <dynamic>[
            <String, dynamic>{'uri': 'https://example.com/example.bin'},
          ],
        },
      ],
    });

    await tester.pumpWidget(
      _localizedApp(
        home: Scaffold(
          body: TaskTile(task: task, onAction: (action) {}),
        ),
      ),
    );

    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();

    expect(find.text('重新下载'), findsOneWidget);
  });

  testWidgets('home page shows the engine bootstrap panel when idle', (
    tester,
  ) async {
    final paths = AppPaths(
      cacheDir: Directory('/tmp/faria2-test/cache'),
      supportDir: Directory('/tmp/faria2-test/support'),
      downloadsDir: Directory('/tmp/faria2-test/downloads'),
    );
    final settings = AppSettings.defaults(paths.downloadsDir.path);
    final engine = EngineController(paths: paths, settings: settings);
    final downloads = DownloadManager();
    addTearDown(engine.dispose);
    addTearDown(downloads.dispose);

    await tester.pumpWidget(
      _localizedApp(
        home: HomePage(
          engine: engine,
          downloads: downloads,
          paths: paths,
          settings: settings,
          onSettingsChanged: (next) async {},
        ),
      ),
    );

    expect(find.text('下载列表'), findsOneWidget);
    expect(find.text('正在准备下载引擎'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsNothing);
    expect(find.textContaining('缓存目录'), findsWidgets);
  });

  testWidgets(
    'tray add-download request is ignored before the engine is ready',
    (tester) async {
      final paths = AppPaths(
        cacheDir: Directory('/tmp/faria2-test/cache'),
        supportDir: Directory('/tmp/faria2-test/support'),
        downloadsDir: Directory('/tmp/faria2-test/downloads'),
      );
      final settings = AppSettings.defaults(paths.downloadsDir.path);
      final engine = EngineController(paths: paths, settings: settings);
      final downloads = DownloadManager();
      final requests = ValueNotifier<int>(0);
      addTearDown(engine.dispose);
      addTearDown(downloads.dispose);
      addTearDown(requests.dispose);

      await tester.pumpWidget(
        _localizedApp(
          home: HomePage(
            engine: engine,
            downloads: downloads,
            paths: paths,
            settings: settings,
            onSettingsChanged: (next) async {},
            addDownloadRequests: requests,
          ),
        ),
      );

      requests.value++;
      // The stateless view drains the view-model message queue and presents
      // the snack bar after the frame, so two pumps are required.
      await tester.pump();
      await tester.pump();

      expect(find.text('aria2 引擎尚未就绪，请稍后再试'), findsOneWidget);
    },
  );

  testWidgets('settings page renders the main sections', (tester) async {
    final paths = AppPaths(
      cacheDir: Directory('/tmp/faria2-test/cache'),
      supportDir: Directory('/tmp/faria2-test/support'),
      downloadsDir: Directory('/tmp/faria2-test/downloads'),
    );
    final settings = AppSettings.defaults(paths.downloadsDir.path);
    final engine = EngineController(paths: paths, settings: settings);
    addTearDown(engine.dispose);

    await tester.pumpWidget(
      _localizedApp(
        home: SettingsPage(
          initial: settings,
          paths: paths,
          engine: engine,
          onSaved: (next) async {},
        ),
      ),
    );

    expect(find.text('设置'), findsOneWidget);
    expect(find.text('下载'), findsOneWidget);
    expect(find.text('默认下载目录'), findsOneWidget);
    expect(find.text('常规'), findsOneWidget);
    expect(find.text('aria2'), findsOneWidget);

    final generalScroll = _settingsScrollable('settings-general');
    await tester.scrollUntilVisible(
      find.text('外观'),
      300,
      scrollable: generalScroll,
    );
    expect(find.text('外观'), findsOneWidget);
    expect(find.text('字体'), findsOneWidget);
    expect(find.text('默认字体'), findsOneWidget);
    expect(find.text('系统字体'), findsOneWidget);
    expect(find.text('字体文件'), findsOneWidget);
    expect(find.textContaining('字体预览'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('窗口与托盘'),
      300,
      scrollable: generalScroll,
    );
    expect(find.text('窗口与托盘'), findsOneWidget);
    expect(find.text('启动时最小化到系统托盘'), findsOneWidget);
    expect(find.text('关闭窗口时最小化到系统托盘'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('桌面集成'),
      300,
      scrollable: generalScroll,
    );
    expect(find.text('桌面集成'), findsOneWidget);
    expect(find.text('创建快捷方式'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('软件更新'),
      300,
      scrollable: generalScroll,
    );
    expect(find.text('软件更新'), findsOneWidget);
    expect(find.textContaining('当前版本'), findsOneWidget);
    expect(find.text('检查更新'), findsOneWidget);
    expect(find.textContaining('不会自动更新'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('关于'),
      300,
      scrollable: generalScroll,
    );
    expect(find.text('关于'), findsOneWidget);
    expect(find.text('faria2 1.0.7'), findsOneWidget);
    expect(find.textContaining('faria2 以 MIT 许可证发布'), findsOneWidget);
    expect(find.text('开源许可'), findsOneWidget);

    await tester.tap(find.text('aria2'));
    await tester.pumpAndSettle();
    final aria2Scroll = _settingsScrollable('settings-aria2');

    await tester.scrollUntilVisible(
      find.text('aria2 引擎'),
      300,
      scrollable: aria2Scroll,
    );
    expect(find.text('aria2 引擎'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('复制连接信息'),
      300,
      scrollable: aria2Scroll,
    );
    expect(find.text('复制连接信息'), findsOneWidget);
    expect(find.text('WebSocket'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('连接与速度'),
      300,
      scrollable: aria2Scroll,
    );
    expect(find.text('连接与速度'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('网络代理'),
      300,
      scrollable: aria2Scroll,
    );
    expect(find.text('使用网络代理'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('BitTorrent Tracker'),
      300,
      scrollable: aria2Scroll,
    );
    expect(find.text('手动 Tracker'), findsOneWidget);
  });

  testWidgets('settings page saves an empty RPC secret', (tester) async {
    final paths = AppPaths(
      cacheDir: Directory('/tmp/faria2-test/cache'),
      supportDir: Directory('/tmp/faria2-test/support'),
      downloadsDir: Directory('/tmp/faria2-test/downloads'),
    );
    final settings = AppSettings.defaults(
      paths.downloadsDir.path,
    ).copyWith(rpcSecret: 'old-secret');
    final engine = EngineController(paths: paths, settings: settings);
    addTearDown(engine.dispose);
    AppSettings? saved;

    await tester.pumpWidget(
      _localizedApp(
        home: SettingsPage(
          initial: settings,
          paths: paths,
          engine: engine,
          onSaved: (next) async {
            saved = next;
          },
        ),
      ),
    );

    final secretField = find.byWidgetPredicate(
      (widget) =>
          widget is TextField && widget.decoration?.labelText == 'RPC 密钥（可选）',
    );
    await tester.tap(find.text('aria2'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      secretField,
      300,
      scrollable: _settingsScrollable('settings-aria2'),
    );
    expect(secretField, findsOneWidget);

    await tester.enterText(secretField, '');
    await tester.tap(find.text('保存'));
    await tester.pumpAndSettle();

    expect(saved, isNotNull);
    expect(saved!.rpcSecret, isEmpty);
  });

  testWidgets('settings page renders in English', (tester) async {
    final paths = AppPaths(
      cacheDir: Directory('/tmp/faria2-test/cache'),
      supportDir: Directory('/tmp/faria2-test/support'),
      downloadsDir: Directory('/tmp/faria2-test/downloads'),
    );
    final settings = AppSettings.defaults(paths.downloadsDir.path);
    final engine = EngineController(paths: paths, settings: settings);
    addTearDown(engine.dispose);

    await tester.pumpWidget(
      _localizedApp(
        locale: const Locale('en'),
        home: SettingsPage(
          initial: settings,
          paths: paths,
          engine: engine,
          onSaved: (next) async {},
        ),
      ),
    );

    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Downloads'), findsOneWidget);
    expect(find.text('Default download directory'), findsOneWidget);
    expect(find.text('Language'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);
  });

  testWidgets('settings page saves the selected language', (tester) async {
    final paths = AppPaths(
      cacheDir: Directory('/tmp/faria2-test/cache'),
      supportDir: Directory('/tmp/faria2-test/support'),
      downloadsDir: Directory('/tmp/faria2-test/downloads'),
    );
    final settings = AppSettings.defaults(paths.downloadsDir.path);
    final engine = EngineController(paths: paths, settings: settings);
    addTearDown(engine.dispose);
    AppSettings? saved;

    await tester.pumpWidget(
      _localizedApp(
        home: SettingsPage(
          initial: settings,
          paths: paths,
          engine: engine,
          onSaved: (next) async {
            saved = next;
          },
        ),
      ),
    );

    await tester.scrollUntilVisible(
      find.text('English'),
      300,
      scrollable: _settingsScrollable('settings-general'),
    );
    await tester.tap(find.text('English'));
    await tester.pump();
    await tester.tap(find.text('保存'));
    await tester.pumpAndSettle();

    expect(saved, isNotNull);
    expect(saved!.language, AppLanguage.english);
  });

  testWidgets('window shell renders the custom title bar', (tester) async {
    await tester.pumpWidget(
      _localizedApp(
        builder: (context, child) =>
            WindowShell(child: child ?? const SizedBox.shrink()),
        home: const Scaffold(body: Center(child: Text('content'))),
      ),
    );

    expect(find.text('faria2'), findsOneWidget);
    expect(find.text('content'), findsOneWidget);
    expect(find.byType(WindowResizeHandles), findsOneWidget);
  });
}

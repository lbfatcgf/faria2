import 'dart:io';

import 'package:faria2/core/shortcut_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('desktop entry uses the executable, icon and window class', () {
    final entry = ShortcutService.buildDesktopEntry(
      executable: '/opt/faria2/faria2',
      iconPath: '/home/user/.local/share/faria2/icons/faria2.png',
    );
    expect(entry, contains('Exec="/opt/faria2/faria2" %U'));
    expect(entry, contains('TryExec=/opt/faria2/faria2'));
    expect(entry, contains('Path=/opt/faria2'));
    expect(
      entry,
      contains('Icon=/home/user/.local/share/faria2/icons/faria2.png'),
    );
    expect(entry, contains('StartupWMClass=com.faria2.faria2'));
    expect(entry, contains('Categories=Network;FileTransfer;'));
  });

  test('creates a menu entry and desktop entry on Linux', () async {
    if (!Platform.isLinux) {
      return;
    }
    final root = await Directory.systemTemp.createTemp('faria2_shortcuts');
    addTearDown(() => root.delete(recursive: true));
    final support = Directory(p.join(root.path, 'support'));
    final applications = Directory(p.join(root.path, 'applications'));
    final desktop = Directory(p.join(root.path, 'desktop'));
    await support.create();
    await applications.create();
    await desktop.create();

    final service = ShortcutService(
      supportDir: support,
      executablePath: '/opt/faria2/faria2',
      applicationsDirectory: applications,
      desktopDirectory: desktop,
      environment: <String, String>{'HOME': root.path},
    );
    final paths = await service.createShortcuts();

    expect(paths, hasLength(2));
    final menuFile = File(p.join(applications.path, 'faria2.desktop'));
    final desktopFile = File(p.join(desktop.path, 'faria2.desktop'));
    expect(await menuFile.exists(), isTrue);
    expect(await desktopFile.exists(), isTrue);
    expect(
      await menuFile.readAsString(),
      contains('Exec="/opt/faria2/faria2" %U'),
    );
    expect(
      await File(p.join(support.path, 'icons', 'faria2.png')).exists(),
      isTrue,
    );
  });
}

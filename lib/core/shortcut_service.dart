import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;

import 'localization.dart';

/// Raised when desktop shortcuts cannot be created.
class ShortcutException implements Exception {
  ShortcutException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Creates desktop integration entries for the current executable.
class ShortcutService {
  ShortcutService({
    required this.supportDir,
    String? executablePath,
    Directory? applicationsDirectory,
    Directory? desktopDirectory,
    Map<String, String>? environment,
  }) : executablePath = executablePath ?? Platform.resolvedExecutable,
       _applicationsDirectory = applicationsDirectory,
       _desktopDirectory = desktopDirectory,
       _environment = environment ?? Platform.environment;

  final Directory supportDir;
  final String executablePath;
  final Directory? _applicationsDirectory;
  final Directory? _desktopDirectory;
  final Map<String, String> _environment;

  /// Builds the Linux .desktop entry. Exposed for tests.
  static String buildDesktopEntry({
    required String executable,
    required String iconPath,
  }) {
    final exec = _desktopQuote(executable);
    final workingDirectory = File(executable).parent.path;
    return '''[Desktop Entry]
Type=Application
Version=1.0
Name=faria2
GenericName=Download Manager
Comment=faria2 download manager
Comment[zh_CN]=faria2 下载管理器
Exec=$exec %U
TryExec=$executable
Path=$workingDirectory
Icon=$iconPath
Terminal=false
Categories=Network;FileTransfer;
StartupNotify=true
StartupWMClass=com.faria2.faria2
''';
  }

  Future<List<String>> createShortcuts() async {
    if (Platform.isLinux) {
      return _createLinux();
    }
    if (Platform.isWindows) {
      return _createWindows();
    }
    throw ShortcutException(appL10n.shortcutsUnsupported);
  }

  Future<List<String>> _createLinux() async {
    final icon = await _writeIcon('assets/icons/app_icon.png', 'faria2.png');
    final applications = _applicationsDirectory ?? _linuxApplicationsDirectory;
    await applications.create(recursive: true);
    final entry = buildDesktopEntry(
      executable: executablePath,
      iconPath: icon.path,
    );
    final created = <String>[];
    final menuFile = File(p.join(applications.path, 'faria2.desktop'));
    await menuFile.writeAsString(entry, flush: true);
    await _makeExecutable(menuFile);
    created.add(menuFile.path);

    final desktop = _desktopDirectory ?? await _linuxDesktopDirectory();
    if (desktop != null) {
      await desktop.create(recursive: true);
      final desktopFile = File(p.join(desktop.path, 'faria2.desktop'));
      await desktopFile.writeAsString(entry, flush: true);
      await _makeExecutable(desktopFile);
      // GNOME may require the desktop file to be marked as trusted.
      try {
        await Process.run('gio', <String>[
          'set',
          desktopFile.path,
          'metadata::trusted',
          'true',
        ]);
      } on Object {
        // Cosmetic on desktops that do not use this metadata.
      }
      created.add(desktopFile.path);
    }
    return created;
  }

  Future<List<String>> _createWindows() async {
    final icon = await _writeIcon('assets/icons/app_icon.ico', 'faria2.ico');
    final executable = File(executablePath);
    final workingDirectory = executable.parent.path;
    final script = File(p.join(supportDir.path, 'shortcuts.ps1'));
    final content =
        '''\$ErrorActionPreference = 'Stop'
\$exe = ${_psQuote(executable.path)}
\$work = ${_psQuote(workingDirectory)}
\$icon = ${_psQuote(icon.path)}
\$desktop = [Environment]::GetFolderPath('Desktop')
\$programs = [Environment]::GetFolderPath('Programs')
if (-not (Test-Path -LiteralPath \$programs)) { New-Item -ItemType Directory -Path \$programs -Force | Out-Null }
\$shell = New-Object -ComObject WScript.Shell
function New-Faria2Shortcut(\$path) {
  \$shortcut = \$shell.CreateShortcut(\$path)
  \$shortcut.TargetPath = \$exe
  \$shortcut.WorkingDirectory = \$work
  \$shortcut.IconLocation = \$icon
  \$shortcut.Description = 'faria2'
  \$shortcut.Save()
  Write-Output \$path
}
New-Faria2Shortcut (Join-Path \$desktop 'faria2.lnk')
New-Faria2Shortcut (Join-Path \$programs 'faria2.lnk')
''';
    await script.writeAsString(content, flush: true);
    final result = await Process.run('powershell.exe', <String>[
      '-NoProfile',
      '-ExecutionPolicy',
      'Bypass',
      '-File',
      script.path,
    ]);
    try {
      await script.delete();
    } on Object {
      // Keep going; the shortcuts are what matter.
    }
    if (result.exitCode != 0) {
      throw ShortcutException(
        appL10n.shortcutsFailed('${result.stderr}'.trim()),
      );
    }
    final paths = <String>[];
    for (final line in '${result.stdout}'.split(RegExp(r'[\r\n]+'))) {
      final value = line.trim();
      if (value.isNotEmpty) {
        paths.add(value);
      }
    }
    return paths;
  }

  Future<File> _writeIcon(String asset, String fileName) async {
    final directory = Directory(p.join(supportDir.path, 'icons'));
    await directory.create(recursive: true);
    final file = File(p.join(directory.path, fileName));
    final data = await rootBundle.load(asset);
    await file.writeAsBytes(
      data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
      flush: true,
    );
    return file;
  }

  Future<void> _makeExecutable(File file) async {
    if (Platform.isWindows) {
      return;
    }
    final result = await Process.run('chmod', <String>['755', file.path]);
    if (result.exitCode != 0) {
      throw ShortcutException(
        appL10n.shortcutsFailed('${result.stderr}'.trim()),
      );
    }
  }

  Directory get _linuxApplicationsDirectory {
    final dataHome =
        _environment['XDG_DATA_HOME'] ??
        p.join(_homeDirectory, '.local', 'share');
    return Directory(p.join(dataHome, 'applications'));
  }

  Future<Directory?> _linuxDesktopDirectory() async {
    try {
      final result = await Process.run('xdg-user-dir', <String>['DESKTOP']);
      if (result.exitCode == 0) {
        final path = '${result.stdout}'.trim();
        if (path.isNotEmpty && await Directory(path).exists()) {
          return Directory(path);
        }
      }
    } on Object {
      // Fall back to the conventional folder below.
    }
    final fallback = Directory(p.join(_homeDirectory, 'Desktop'));
    return await fallback.exists() ? fallback : null;
  }

  String get _homeDirectory {
    final home = _environment['HOME'];
    if (home != null && home.isNotEmpty) {
      return home;
    }
    return Directory.current.path;
  }

  static String _desktopQuote(String value) {
    final escaped = value
        .replaceAll(r'\', r'\\')
        .replaceAll('"', r'\"')
        .replaceAll('`', r'\`')
        .replaceAll(r'$', r'\$');
    return '"$escaped"';
  }

  static String _psQuote(String value) => "'${value.replaceAll("'", "''")}'";
}

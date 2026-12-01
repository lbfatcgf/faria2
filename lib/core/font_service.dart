import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:system_fonts/system_fonts.dart';

import 'app_settings.dart';

/// Loads the selected application font.
///
/// System fonts are discovered through the [system_fonts] package. Custom font
/// files are copied into the faria2 cache and registered with [FontLoader].
class FontService {
  FontService({required this.cacheDir});

  final Directory cacheDir;
  final SystemFonts _systemFonts = SystemFonts();

  static bool _systemFontsScanned = false;
  static List<String> _systemFontList = const <String>[];
  static final Set<String> _loadedFamilies = <String>{};
  static final Map<String, String> _customAliases = <String, String>{};

  /// Family names available on the host system, sorted case-insensitively.
  List<String> get systemFonts {
    _scanSystemFonts();
    return _systemFontList;
  }

  /// Resolves and loads the font selected in [settings].
  Future<String?> resolve(AppSettings settings) {
    return switch (settings.fontSource) {
      AppFontSource.defaultFont => Future<String?>.value(null),
      AppFontSource.system => loadSystemFont(settings.fontFamily),
      AppFontSource.file => loadFontFile(settings.fontPath),
    };
  }

  /// Loads a font family reported by [systemFonts].
  Future<String?> loadSystemFont(String family) async {
    final name = family.trim();
    if (name.isEmpty) {
      return null;
    }
    if (_loadedFamilies.contains(name)) {
      return name;
    }
    _scanSystemFonts();
    final path = _systemFonts.getFontMap()[name];
    if (path == null) {
      return null;
    }
    return _registerFont(name, path);
  }

  /// Loads a custom .ttf/.otf file as a stable font family alias.
  Future<String?> loadFontFile(String path) async {
    final original = path.trim();
    if (original.isEmpty) {
      return null;
    }
    final source = File(original);
    if (!await source.exists()) {
      return null;
    }
    final extension = p.extension(original).toLowerCase();
    if (extension != '.ttf' && extension != '.otf') {
      return null;
    }
    try {
      final directory = Directory(p.join(cacheDir.path, 'fonts'));
      await directory.create(recursive: true);
      final alias = _customAliases.putIfAbsent(
        original,
        () => 'faria2_custom_${_fnv1a(p.normalize(p.absolute(original)))}',
      );
      final target = File(p.join(directory.path, '$alias$extension'));
      final sourceLength = await source.length();
      if (!await target.exists() || await target.length() != sourceLength) {
        await source.copy(target.path);
      }
      return await _registerFont(alias, target.path);
    } on Object {
      return null;
    }
  }

  void _scanSystemFonts() {
    if (_systemFontsScanned) {
      return;
    }
    _systemFontsScanned = true;
    for (final root in _fontRoots()) {
      final directory = Directory(root);
      if (!directory.existsSync()) {
        continue;
      }
      _addDirectoryRecursively(directory);
    }
    final names =
        _systemFonts
            .getFontList()
            .map((name) => name.trim())
            .where((name) => name.isNotEmpty)
            .toSet()
            .toList()
          ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    _systemFontList = List<String>.unmodifiable(names);
  }

  void _addDirectoryRecursively(Directory directory) {
    try {
      _systemFonts.addAdditionalFontDirectory(directory.path);
    } on Object {
      return;
    }
    List<FileSystemEntity> entries;
    try {
      entries = directory.listSync(followLinks: false);
    } on Object {
      return;
    }
    for (final entry in entries) {
      if (entry is Directory) {
        _addDirectoryRecursively(entry);
      }
    }
  }

  List<String> _fontRoots() {
    if (Platform.isWindows) {
      final roots = <String>[];
      final windir = Platform.environment['WINDIR'];
      if (windir != null && windir.isNotEmpty) {
        roots.add(p.join(windir, 'Fonts'));
      }
      final home = Platform.environment['USERPROFILE'];
      if (home != null && home.isNotEmpty) {
        roots.add(
          p.join(home, 'AppData', 'Local', 'Microsoft', 'Windows', 'Fonts'),
        );
      }
      return roots;
    }
    if (Platform.isLinux) {
      final roots = <String>['/usr/share/fonts', '/usr/local/share/fonts'];
      final home = Platform.environment['HOME'];
      if (home != null && home.isNotEmpty) {
        roots.add(p.join(home, '.local', 'share', 'fonts'));
      }
      return roots;
    }
    if (Platform.isMacOS) {
      final roots = <String>['/Library/Fonts', '/System/Library/Fonts'];
      final home = Platform.environment['HOME'];
      if (home != null && home.isNotEmpty) {
        roots.add(p.join(home, 'Library', 'Fonts'));
      }
      return roots;
    }
    return const <String>[];
  }

  Future<String?> _registerFont(String family, String path) async {
    if (_loadedFamilies.contains(family)) {
      return family;
    }
    try {
      final file = File(path);
      if (!await file.exists()) {
        return null;
      }
      final bytes = await file.readAsBytes();
      final data = ByteData.view(
        bytes.buffer,
        bytes.offsetInBytes,
        bytes.lengthInBytes,
      );
      final loader = FontLoader(family)..addFont(Future<ByteData>.value(data));
      await loader.load();
      _loadedFamilies.add(family);
      return family;
    } on Object {
      return null;
    }
  }

  String _fnv1a(String value) {
    var hash = 0x811c9dc5;
    for (final unit in value.codeUnits) {
      hash ^= unit;
      hash = (hash * 0x01000193) & 0xFFFFFFFF;
    }
    return hash.toRadixString(16).padLeft(8, '0');
  }
}

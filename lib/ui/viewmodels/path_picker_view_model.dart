import 'dart:async';
import 'dart:io';

import 'package:path/path.dart' as p;

import '../../core/localization.dart';
import 'view_model.dart';

/// View model for the path picker dialog: directory navigation and listing.
class PathPickerViewModel extends ViewModel {
  PathPickerViewModel({
    required this.initialPath,
    this.selectFile = false,
    this.fileExtensions = const <String>[],
  }) {
    _directory = _initialDirectory();
    unawaited(refresh());
  }

  final String initialPath;
  final bool selectFile;

  /// Optional lowercase extension filter, e.g. `['.torrent', '.metalink']`.
  final List<String> fileExtensions;

  late Directory _directory;
  List<FileSystemEntity> _entries = const <FileSystemEntity>[];
  bool _loading = true;
  String? _error;
  int _generation = 0;

  Directory get directory => _directory;
  List<FileSystemEntity> get entries => _entries;
  bool get isLoading => _loading;
  String? get error => _error;
  bool get isRoot => _directory.parent.path == _directory.path;

  Directory _initialDirectory() {
    final initial = initialPath.trim();
    if (initial.isNotEmpty) {
      final type = FileSystemEntity.typeSync(initial);
      if (type == FileSystemEntityType.directory) {
        return Directory(initial);
      }
      if (type == FileSystemEntityType.file) {
        return File(initial).parent;
      }
    }
    final home =
        Platform.environment['HOME'] ??
        Platform.environment['USERPROFILE'] ??
        '';
    if (home.isNotEmpty) {
      final dir = Directory(home);
      if (dir.existsSync()) {
        return dir;
      }
    }
    return Directory.current;
  }

  /// Navigates to [target] and reloads its entries.
  Future<void> open(Directory target) async {
    _directory = target;
    _entries = const <FileSystemEntity>[];
    await refresh();
  }

  /// Navigates to the parent directory.
  Future<void> goUp() => open(_directory.parent);

  /// Reloads the current directory.
  Future<void> refresh() async {
    final generation = ++_generation;
    final directory = _directory;
    _loading = true;
    _error = null;
    notifyChanged();
    try {
      final entries = await directory.list(followLinks: false).toList();
      if (isDisposed || generation != _generation) {
        return;
      }
      _entries = _visible(entries);
      _loading = false;
      notifyChanged();
    } on Object catch (error) {
      if (isDisposed || generation != _generation) {
        return;
      }
      _entries = const <FileSystemEntity>[];
      _error = appL10n.cannotReadFolder('$error');
      _loading = false;
      notifyChanged();
    }
  }

  List<FileSystemEntity> _visible(List<FileSystemEntity> entries) {
    final visible = entries.where((entity) {
      final name = p.basename(entity.path);
      if (name.startsWith('.')) {
        return false;
      }
      if (entity is Directory) {
        return true;
      }
      if (!selectFile) {
        return false;
      }
      if (fileExtensions.isEmpty) {
        return true;
      }
      final lower = name.toLowerCase();
      return fileExtensions.any((extension) => lower.endsWith(extension));
    }).toList();
    visible.sort((a, b) {
      final aDir = a is Directory;
      final bDir = b is Directory;
      if (aDir != bDir) {
        return aDir ? -1 : 1;
      }
      return p
          .basename(a.path)
          .toLowerCase()
          .compareTo(p.basename(b.path).toLowerCase());
    });
    return List<FileSystemEntity>.unmodifiable(visible);
  }
}

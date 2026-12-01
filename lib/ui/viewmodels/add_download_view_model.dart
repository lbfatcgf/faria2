import 'package:flutter/material.dart';

import '../../core/localization.dart';
import 'view_model.dart';

/// Values collected by the add-download dialog.
class AddDownloadRequest {
  const AddDownloadRequest({required this.inputs, this.dir, this.out});

  final List<String> inputs;
  final String? dir;
  final String? out;
}

/// View model for the add-download dialog.
class AddDownloadViewModel extends ViewModel {
  AddDownloadViewModel({required this.defaultDir})
    : links = TextEditingController(),
      dir = TextEditingController(text: defaultDir),
      out = TextEditingController();

  /// Directory used for the file picker and as the initial download target.
  final String defaultDir;

  final TextEditingController links;
  final TextEditingController dir;
  final TextEditingController out;

  String? _error;

  String? get error => _error;

  /// Appends a path chosen in the file picker to the links field.
  void addPickedPath(String path) {
    final current = links.text.trim();
    links.text = current.isEmpty ? path : '$current\n$path';
    notifyChanged();
  }

  /// Validates the form and returns the request, or null when invalid.
  AddDownloadRequest? submit() {
    final inputs = links.text
        .split(RegExp(r'[\r\n]+'))
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();
    if (inputs.isEmpty) {
      _setError(appL10n.enterLinkOrTorrent);
      return null;
    }
    final directory = dir.text.trim();
    if (directory.isEmpty) {
      _setError(appL10n.enterSaveDirectory);
      return null;
    }
    final output = out.text.trim();
    return AddDownloadRequest(
      inputs: inputs,
      dir: directory,
      out: output.isEmpty ? null : output,
    );
  }

  void _setError(String message) {
    _error = message;
    notifyChanged();
  }

  @override
  void dispose() {
    links.dispose();
    dir.dispose();
    out.dispose();
    super.dispose();
  }
}

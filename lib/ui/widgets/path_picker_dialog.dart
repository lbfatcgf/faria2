import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../viewmodels/path_picker_view_model.dart';

/// Simple cross-platform file/folder picker built on dart:io so that no
/// platform plugin is required.
class PathPickerDialog extends StatelessWidget {
  const PathPickerDialog({
    super.key,
    required this.initialPath,
    this.selectFile = false,
    this.fileExtensions = const <String>[],
  });

  final String initialPath;
  final bool selectFile;

  /// Optional lowercase extension filter, e.g. `['.torrent', '.metalink']`.
  final List<String> fileExtensions;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<PathPickerViewModel>(
      create: (_) => PathPickerViewModel(
        initialPath: initialPath,
        selectFile: selectFile,
        fileExtensions: fileExtensions,
      ),
      child: const _PathPickerView(),
    );
  }
}

class _PathPickerView extends StatelessWidget {
  const _PathPickerView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final viewModel = context.watch<PathPickerViewModel>();
    final scheme = Theme.of(context).colorScheme;
    return AlertDialog(
      title: Text(viewModel.selectFile ? l10n.selectFile : l10n.selectFolder),
      content: SizedBox(
        width: 560,
        height: 420,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                IconButton(
                  tooltip: l10n.upOneLevel,
                  onPressed: viewModel.isRoot
                      ? null
                      : () => unawaited(viewModel.goUp()),
                  icon: const Icon(Icons.arrow_upward),
                ),
                IconButton(
                  tooltip: l10n.refresh,
                  onPressed: () => unawaited(viewModel.refresh()),
                  icon: const Icon(Icons.refresh),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Tooltip(
                    message: viewModel.directory.path,
                    child: Text(
                      viewModel.directory.path,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                ),
              ],
            ),
            const Divider(height: 16),
            Expanded(child: _body(context, viewModel, scheme)),
          ],
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(viewModel.directory.path),
          child: Text(
            viewModel.selectFile ? l10n.useThisFolder : l10n.selectThisFolder,
          ),
        ),
      ],
    );
  }

  Widget _body(
    BuildContext context,
    PathPickerViewModel viewModel,
    ColorScheme scheme,
  ) {
    if (viewModel.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    final error = viewModel.error;
    if (error != null) {
      return Center(
        child: Text(error, style: TextStyle(color: scheme.error)),
      );
    }
    final entries = viewModel.entries;
    if (entries.isEmpty) {
      return Center(
        child: Text(
          AppLocalizations.of(context).noEntries,
          style: TextStyle(color: scheme.onSurfaceVariant),
        ),
      );
    }
    return ListView.builder(
      itemCount: entries.length,
      itemBuilder: (context, index) {
        final entity = entries[index];
        final isDirectory = entity is Directory;
        final name = p.basename(entity.path);
        return ListTile(
          dense: true,
          leading: Icon(
            isDirectory ? Icons.folder_outlined : Icons.description_outlined,
            color: isDirectory ? scheme.primary : null,
          ),
          title: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis),
          onTap: () {
            if (isDirectory) {
              unawaited(viewModel.open(Directory(entity.path)));
            } else {
              Navigator.of(context).pop(entity.path);
            }
          },
        );
      },
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import 'viewmodels/add_download_view_model.dart';
import 'widgets/path_picker_dialog.dart';

/// Dialog for adding one or more links (one per line) or torrent files.
class AddDownloadDialog extends StatelessWidget {
  const AddDownloadDialog({super.key, required this.defaultDir});

  final String defaultDir;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<AddDownloadViewModel>(
      create: (_) => AddDownloadViewModel(defaultDir: defaultDir),
      child: const _AddDownloadView(),
    );
  }
}

class _AddDownloadView extends StatelessWidget {
  const _AddDownloadView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final viewModel = context.watch<AddDownloadViewModel>();
    final scheme = Theme.of(context).colorScheme;
    return AlertDialog(
      title: Text(l10n.newDownload),
      content: SizedBox(
        width: 560,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              TextField(
                controller: viewModel.links,
                minLines: 4,
                maxLines: 8,
                autofocus: true,
                decoration: InputDecoration(
                  labelText: l10n.downloadLinksLabel,
                  hintText: l10n.downloadLinksHint,
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: <Widget>[
                  OutlinedButton.icon(
                    onPressed: () => _pickTorrent(context, viewModel),
                    icon: const Icon(Icons.attach_file, size: 18),
                    label: Text(l10n.chooseTorrentFile),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      l10n.supportedFormatsHint,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                controller: viewModel.dir,
                decoration: InputDecoration(
                  labelText: l10n.saveDirectoryLabel,
                  prefixIcon: const Icon(Icons.folder_outlined),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: viewModel.out,
                decoration: InputDecoration(
                  labelText: l10n.saveFileNameOptional,
                  hintText: l10n.saveFileNameHint,
                ),
              ),
              if (viewModel.error != null) ...<Widget>[
                const SizedBox(height: 14),
                Text(viewModel.error!, style: TextStyle(color: scheme.error)),
              ],
            ],
          ),
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton.icon(
          onPressed: () => _submit(context, viewModel),
          icon: const Icon(Icons.download),
          label: Text(l10n.startDownload),
        ),
      ],
    );
  }

  Future<void> _pickTorrent(
    BuildContext context,
    AddDownloadViewModel viewModel,
  ) async {
    final path = await showDialog<String>(
      context: context,
      builder: (context) => PathPickerDialog(
        initialPath: viewModel.defaultDir,
        selectFile: true,
        fileExtensions: const <String>['.torrent', '.metalink', '.meta4'],
      ),
    );
    if (path != null && !viewModel.isDisposed) {
      viewModel.addPickedPath(path);
    }
  }

  void _submit(BuildContext context, AddDownloadViewModel viewModel) {
    final request = viewModel.submit();
    if (request != null) {
      Navigator.of(context).pop(request);
    }
  }
}

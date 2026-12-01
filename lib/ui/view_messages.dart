import 'package:flutter/material.dart';

import 'viewmodels/view_model.dart';

/// Presents messages queued by [viewModel] as snack bars after the frame.
///
/// Call this while building a stateless view. Draining the queue is cheap and
/// consumes each message exactly once even when the view rebuilds repeatedly.
void drainViewModelMessages(BuildContext context, ViewModel viewModel) {
  final messages = viewModel.takeMessages();
  if (messages.isEmpty) {
    return;
  }
  WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!context.mounted) {
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    for (final message in messages) {
      messenger.showSnackBar(SnackBar(content: Text(message)));
    }
  });
}

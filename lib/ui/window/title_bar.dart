import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/download_manager.dart';
import '../../core/engine_controller.dart';
import '../../core/formatting.dart';
import '../../l10n/app_localizations.dart';
import '../viewmodels/window_view_model.dart';

/// Custom frameless title bar with drag, double-click maximize and window
/// controls. It replaces the native decoration on Windows and Linux.
class AppTitleBar extends StatelessWidget {
  const AppTitleBar({
    super.key,
    this.downloads,
    this.engine,
    this.trayAvailable = false,
  });

  final DownloadManager? downloads;
  final EngineController? engine;
  final bool trayAvailable;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final window = context.watch<WindowViewModel>();
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final closeTooltip = trayAvailable ? l10n.closeToTray : l10n.close;
    return SizedBox(
      height: 44,
      child: Material(
        color: scheme.surface,
        child: Container(
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: scheme.outlineVariant)),
          ),
          child: Row(
            children: <Widget>[
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onPanStart: (_) => unawaited(window.startDragging()),
                  onDoubleTap: () => unawaited(window.toggleMaximize()),
                  child: Row(
                    children: <Widget>[
                      const SizedBox(width: 12),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(5),
                        child: Image.asset(
                          'assets/icons/tray_icon.png',
                          width: 20,
                          height: 20,
                          filterQuality: FilterQuality.medium,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'faria2',
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 10),
                      _EngineStateBadge(engine: engine),
                      const Spacer(),
                      _TransferSummary(downloads: downloads, engine: engine),
                      const SizedBox(width: 8),
                    ],
                  ),
                ),
              ),
              _WindowButton(
                icon: Icons.remove,
                tooltip: l10n.minimize,
                onPressed: () => unawaited(window.minimize()),
              ),
              _WindowButton(
                icon: window.maximized ? Icons.filter_none : Icons.crop_square,
                tooltip: window.maximized ? l10n.restore : l10n.maximize,
                onPressed: () => unawaited(window.toggleMaximize()),
              ),
              _WindowButton(
                icon: Icons.close,
                tooltip: closeTooltip,
                hoverColor: scheme.error,
                hoverIconColor: scheme.onError,
                onPressed: () => unawaited(window.close()),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EngineStateBadge extends StatelessWidget {
  const _EngineStateBadge({this.engine});

  final EngineController? engine;

  @override
  Widget build(BuildContext context) {
    final engine = this.engine;
    if (engine == null) {
      return const SizedBox.shrink();
    }
    return ListenableBuilder(
      listenable: engine,
      builder: (context, _) {
        final scheme = Theme.of(context).colorScheme;
        final ready = engine.isReady;
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: ready ? const Color(0xFF2E9E63) : scheme.outline,
              ),
            ),
            const SizedBox(width: 5),
            Text(
              ready
                  ? 'aria2 ${engine.aria2Version ?? ''}'.trim()
                  : engine.status,
              style: Theme.of(
                context,
              ).textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ],
        );
      },
    );
  }
}

class _TransferSummary extends StatelessWidget {
  const _TransferSummary({this.downloads, this.engine});

  final DownloadManager? downloads;
  final EngineController? engine;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final downloads = this.downloads;
    if (downloads == null) {
      return const SizedBox.shrink();
    }
    final scheme = Theme.of(context).colorScheme;
    return ListenableBuilder(
      listenable: Listenable.merge(<Listenable>[?engine, downloads]),
      builder: (context, _) {
        if (engine?.isReady != true) {
          return const SizedBox.shrink();
        }
        final stat = downloads.globalStat;
        final label = stat.numActive > 0
            ? l10n.transferSummary(
                formatSpeed(stat.downloadSpeed),
                stat.numActive,
              )
            : l10n.idle;
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              stat.numActive > 0
                  ? Icons.downloading
                  : Icons.pause_circle_outline,
              size: 14,
              color: stat.numActive > 0 ? scheme.primary : scheme.outline,
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: Theme.of(
                context,
              ).textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ],
        );
      },
    );
  }
}

class _WindowButton extends StatelessWidget {
  const _WindowButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.hoverColor,
    this.hoverIconColor,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
  final Color? hoverColor;
  final Color? hoverIconColor;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    // The title bar lives outside the Navigator/Overlay, so it must not use
    // Tooltip (which requires an Overlay ancestor). Semantics exposes the
    // label to assistive technologies instead.
    return Semantics(
      button: true,
      label: tooltip,
      child: IconButton(
        onPressed: onPressed,
        icon: Icon(icon, size: 16),
        padding: EdgeInsets.zero,
        visualDensity: VisualDensity.standard,
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll<Size>(Size(46, 44)),
          maximumSize: const WidgetStatePropertyAll<Size>(Size(46, 44)),
          padding: const WidgetStatePropertyAll<EdgeInsetsGeometry>(
            EdgeInsets.zero,
          ),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          shape: const WidgetStatePropertyAll<OutlinedBorder>(
            RoundedRectangleBorder(),
          ),
          foregroundColor: WidgetStateProperty.resolveWith<Color>((states) {
            if (states.contains(WidgetState.hovered) &&
                hoverIconColor != null) {
              return hoverIconColor!;
            }
            return scheme.onSurfaceVariant;
          }),
          backgroundColor: WidgetStateProperty.resolveWith<Color>((states) {
            if (states.contains(WidgetState.hovered)) {
              return hoverColor ?? scheme.surfaceContainerHighest;
            }
            return Colors.transparent;
          }),
          overlayColor: const WidgetStatePropertyAll<Color>(Colors.transparent),
        ),
      ),
    );
  }
}

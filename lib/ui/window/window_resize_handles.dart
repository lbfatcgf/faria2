import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:window_manager/window_manager.dart';

import '../viewmodels/window_view_model.dart';

/// Lets the user resize the frameless window by dragging its edges/corners.
class WindowResizeHandles extends StatelessWidget {
  const WindowResizeHandles({super.key});

  static const double _edge = 5;
  static const double _corner = 14;

  @override
  Widget build(BuildContext context) {
    final window = context.watch<WindowViewModel>();
    if (window.maximized) {
      return const SizedBox.shrink();
    }
    return Stack(
      children: <Widget>[
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          height: _edge,
          child: _handle(window, ResizeEdge.top, SystemMouseCursors.resizeUp),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          height: _edge,
          child: _handle(
            window,
            ResizeEdge.bottom,
            SystemMouseCursors.resizeDown,
          ),
        ),
        Positioned(
          left: 0,
          top: 0,
          bottom: 0,
          width: _edge,
          child: _handle(
            window,
            ResizeEdge.left,
            SystemMouseCursors.resizeLeft,
          ),
        ),
        Positioned(
          right: 0,
          top: 0,
          bottom: 0,
          width: _edge,
          child: _handle(
            window,
            ResizeEdge.right,
            SystemMouseCursors.resizeRight,
          ),
        ),
        Positioned(
          left: 0,
          top: 0,
          width: _corner,
          height: _corner,
          child: _handle(
            window,
            ResizeEdge.topLeft,
            SystemMouseCursors.resizeUpLeft,
          ),
        ),
        Positioned(
          right: 0,
          top: 0,
          width: _corner,
          height: _corner,
          child: _handle(
            window,
            ResizeEdge.topRight,
            SystemMouseCursors.resizeUpRight,
          ),
        ),
        Positioned(
          left: 0,
          bottom: 0,
          width: _corner,
          height: _corner,
          child: _handle(
            window,
            ResizeEdge.bottomLeft,
            SystemMouseCursors.resizeDownLeft,
          ),
        ),
        Positioned(
          right: 0,
          bottom: 0,
          width: _corner,
          height: _corner,
          child: _handle(
            window,
            ResizeEdge.bottomRight,
            SystemMouseCursors.resizeDownRight,
          ),
        ),
      ],
    );
  }

  Widget _handle(WindowViewModel window, ResizeEdge edge, MouseCursor cursor) {
    return MouseRegion(
      cursor: cursor,
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onPanStart: (details) => unawaited(window.startResizing(edge)),
        child: const SizedBox.expand(),
      ),
    );
  }
}

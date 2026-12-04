import 'package:flutter/material.dart';

/// Wraps [body] with an optional [fab] pinned to the bottom-right corner inside
/// the scaffold body so SnackBars do not shift the FAB upward.
Widget buildBodyWithPinnedFab({
  required Widget body,
  Widget? fab,
  double right = 16,
  double bottom = 16,
}) {
  if (fab == null) return body;
  return Stack(
    children: [
      Positioned.fill(child: body),
      Positioned(
        right: right,
        bottom: bottom,
        child: SafeArea(
          top: false,
          left: false,
          child: fab,
        ),
      ),
    ],
  );
}

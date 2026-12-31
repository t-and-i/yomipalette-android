import 'package:flutter/widgets.dart';

/// AppBar handles the top inset. Keep scrollable content clear of side
/// cutouts and the navigation bar, without counting a fixed footer twice.
EdgeInsets screenPadding(BuildContext context, {bool hasBottomBar = false}) {
  final insets = MediaQuery.paddingOf(context);
  return const EdgeInsets.all(16) +
      insets.copyWith(top: 0, bottom: hasBottomBar ? 0 : insets.bottom);
}

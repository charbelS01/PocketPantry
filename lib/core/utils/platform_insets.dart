import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Space to keep free at the top of the screen.
///
/// On phones this is the status bar / notch. On macOS the window has a
/// transparent title bar (see `macos/Runner/MainFlutterWindow.swift`), so we
/// leave room for the red/yellow/green window buttons.
double topInset(BuildContext context) {
  final systemTop = MediaQuery.paddingOf(context).top;
  final isMacApp = !kIsWeb && defaultTargetPlatform == TargetPlatform.macOS;
  return systemTop + (isMacApp ? 22 : 0);
}

import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';

import 'glass_palette.dart';
import 'tokens.dart';

/// Builds the light and dark [ThemeData] from the [GlassPalette] tokens.
///
/// The font is the platform's system font (SF Pro on Apple devices,
/// Segoe UI on Windows, Roboto on Android), so the app feels native everywhere.
abstract final class AppTheme {
  static ThemeData light() => _build(GlassPalette.light, Brightness.light);

  static ThemeData dark() => _build(GlassPalette.dark, Brightness.dark);

  static ThemeData _build(GlassPalette p, Brightness brightness) {
    final scheme = ColorScheme.fromSeed(
      seedColor: p.accent,
      brightness: brightness,
      primary: p.accent,
      onPrimary: p.onAccent,
      error: p.expired,
      surface: p.background,
      onSurface: p.textPrimary,
    );

    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: p.background,
      splashFactory: NoSplash.splashFactory, // glass reacts with scale + light
      extensions: [p],
    );

    final text = base.textTheme.apply(
      bodyColor: p.textPrimary,
      displayColor: p.textPrimary,
    );

    return base.copyWith(
      textTheme: text.copyWith(
        // Large title, like iOS navigation bars.
        displaySmall: text.displaySmall?.copyWith(
          fontSize: 34,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.6,
          height: 1.1,
        ),
        headlineSmall: text.headlineSmall?.copyWith(
          fontSize: 26,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.4,
        ),
        titleMedium: text.titleMedium?.copyWith(
          fontSize: 17,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.2,
        ),
        bodyLarge: text.bodyLarge?.copyWith(fontSize: 16, height: 1.4),
        bodyMedium: text.bodyMedium?.copyWith(
          fontSize: 15,
          height: 1.4,
          color: p.textSecondary,
        ),
        labelLarge: text.labelLarge?.copyWith(
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
        labelMedium: text.labelMedium?.copyWith(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.2,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        hintStyle: TextStyle(color: p.textTertiary),
        errorStyle: TextStyle(color: p.expired, fontSize: 13),
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: p.accent,
        selectionColor: p.accent.withValues(alpha: 0.25),
        selectionHandleColor: p.accent,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: p.accent),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: brightness == Brightness.light
            ? const Color(0xFFF7F9FC)
            : const Color(0xFF141A28),
        // Light header instead of a solid colour block: calmer, more Apple.
        headerBackgroundColor: Colors.transparent,
        headerForegroundColor: p.textPrimary,
        dividerColor: p.hairline,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Radii.sheet),
        ),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: p.textPrimary.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(10),
        ),
        textStyle: TextStyle(color: p.background, fontSize: 13),
      ),
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: Colors.transparent,
        elevation: 0,
        behavior: SnackBarBehavior.floating,
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          // One consistent, Apple-like slide on every platform.
          TargetPlatform.android: CupertinoPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.windows: CupertinoPageTransitionsBuilder(),
          TargetPlatform.linux: CupertinoPageTransitionsBuilder(),
        },
      ),
    );
  }
}

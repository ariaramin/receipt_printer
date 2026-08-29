import 'package:flutter/material.dart';

abstract final class GalleryTheme {
  /// Authentic Flutter brand colors and high-craft developer tool theme.
  static ThemeData get light {
    const colors = ColorScheme.light(
      primary: Color(0xff02569b), // Flutter Navy/Primary Blue
      onPrimary: Colors.white,
      primaryContainer: Color(0xffe1f0ff),
      onPrimaryContainer: Color(0xff001d36),
      secondary: Color(0xff0175c2), // Flutter Light Blue
      onSecondary: Colors.white,
      secondaryContainer: Color(0xffd4edff),
      onSecondaryContainer: Color(0xff001e38),
      tertiary: Color(0xff13b9fd), // Flutter Cyan / Dash
      onTertiary: Colors.white,
      tertiaryContainer: Color(0xffc5f0ff),
      onTertiaryContainer: Color(0xff001f2a),
      surface: Color(0xffffffff),
      onSurface: Color(0xff0f172a), // Slate 900
      surfaceContainerLow: Color(0xfff8fafc), // Slate 50
      surfaceContainer: Color(0xfff1f5f9), // Slate 100
      surfaceContainerHighest: Color(0xffe2e8f0), // Slate 200
      outline: Color(0xff94a3b8), // Slate 400
      outlineVariant: Color(0xffcbd5e1), // Slate 300
      onSurfaceVariant: Color(0xff475569), // Slate 600
    );

    final base = ThemeData(
      useMaterial3: true,
      colorScheme: colors,
      fontFamily: 'sans-serif',
    );

    return base.copyWith(
      scaffoldBackgroundColor: colors.surfaceContainerLow,
      textTheme: base.textTheme
          .copyWith(
            headlineSmall: const TextStyle(
              fontFamily: 'sans-serif',
              fontSize: 24,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.6,
              color: Color(0xff0f172a),
            ),
            titleMedium: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Color(0xff0f172a),
            ),
            bodySmall: const TextStyle(
              fontSize: 11.5,
              color: Color(0xff475569),
            ),
          )
          .apply(
            fontFamily: 'sans-serif',
            bodyColor: colors.onSurface,
            displayColor: colors.onSurface,
          ),
      dividerTheme: const DividerThemeData(
        space: 1,
        thickness: 1,
        color: Color(0xffe2e8f0),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size(36, 36),
          foregroundColor: const Color(0xff334155),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: const Color(0xff02569b),
          foregroundColor: Colors.white,
          minimumSize: const Size(36, 36),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
          textStyle: const TextStyle(
            fontFamily: 'sans-serif',
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(36, 36),
          foregroundColor: const Color(0xff02569b),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        isDense: true,
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 10,
          vertical: 10,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: Color(0xffcbd5e1)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: Color(0xffe2e8f0)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: Color(0xff02569b), width: 1.5),
        ),
      ),
    );
  }
}

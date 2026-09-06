import 'package:flutter/material.dart';
import 'app_typography.dart';

class AppTheme {
  const AppTheme._();

  static final typographyLight = AppTypography.regular(
    color: const Color(0xFF1E1E1E),
  );

  static final typographyDark = AppTypography.regular(
    color: const Color(0xFFF5F5F5),
  );

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      extensions: [typographyLight],
      textTheme: TextTheme(
        displayLarge: typographyLight.display,
        headlineLarge: typographyLight.h1,
        headlineMedium: typographyLight.h2,
        headlineSmall: typographyLight.h3,
        titleMedium: typographyLight.h4,
        bodyLarge: typographyLight.bodyL,
        bodyMedium: typographyLight.bodyMd,
        bodySmall: typographyLight.bodyS,
        labelLarge: typographyLight.labelLg,
        labelMedium: typographyLight.labelMd,
        labelSmall: typographyLight.labelSm,
      ),
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      extensions: [typographyDark],
      textTheme: TextTheme(
        displayLarge: typographyDark.display,
        headlineLarge: typographyDark.h1,
        headlineMedium: typographyDark.h2,
        headlineSmall: typographyDark.h3,
        titleMedium: typographyDark.h4,
        bodyLarge: typographyDark.bodyL,
        bodyMedium: typographyDark.bodyMd,
        bodySmall: typographyDark.bodyS,
        labelLarge: typographyDark.labelLg,
        labelMedium: typographyDark.labelMd,
        labelSmall: typographyDark.labelSm,
      ),
    );
  }
}

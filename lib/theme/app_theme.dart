import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'app_typography.dart';

class AppTheme {
  const AppTheme._();

  static const colorsLight = AppColors.light;
  static const colorsDark = AppColors.dark;

  static final typographyLight = AppTypography.regular(colorsLight);
  static final typographyDark = AppTypography.regular(colorsDark);

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: colorsLight.bgPrimary,
      colorScheme: ColorScheme.light(
        surface: colorsLight.bgPrimary,
        surfaceContainer: colorsLight.bgSecondary,
        onSurface: colorsLight.contentPrimary,
        onSurfaceVariant: colorsLight.contentSecondary,
      ),
      extensions: [colorsLight, typographyLight],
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
      scaffoldBackgroundColor: colorsDark.bgPrimary,
      colorScheme: ColorScheme.dark(
        surface: colorsDark.bgPrimary,
        surfaceContainer: colorsDark.bgSecondary,
        onSurface: colorsDark.contentPrimary,
        onSurfaceVariant: colorsDark.contentSecondary,
      ),
      extensions: [colorsDark, typographyDark],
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

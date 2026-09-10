import 'package:flutter/material.dart';
import 'app_colors.dart';

@immutable
class AppTypography extends ThemeExtension<AppTypography> {
  static const String displayFont = 'Inter';
  static const String headingFont = 'GoogleSans';
  static const String bodyFont = 'Inter';
  static const String labelFont = 'GoogleSans';

  // Headings
  final TextStyle display;
  final TextStyle h1;
  final TextStyle h2;
  final TextStyle h3;
  final TextStyle h4;

  // Body
  final TextStyle bodyLgMedium;
  final TextStyle bodyL;
  final TextStyle bodyMdMedium;
  final TextStyle bodyMd;
  final TextStyle bodySmMedium;
  final TextStyle bodyS;

  // Labels
  final TextStyle labelLg;
  final TextStyle labelMd;
  final TextStyle labelSm;

  const AppTypography({
    required this.display,
    required this.h1,
    required this.h2,
    required this.h3,
    required this.h4,
    required this.bodyLgMedium,
    required this.bodyL,
    required this.bodyMdMedium,
    required this.bodyMd,
    required this.bodySmMedium,
    required this.bodyS,
    required this.labelLg,
    required this.labelMd,
    required this.labelSm,
  });

  factory AppTypography.regular(AppColors colors) {
    return AppTypography(
      // Headings -> contentPrimary
      display: TextStyle(
        fontFamily: displayFont,
        fontSize: 64,
        height: 1.5,
        letterSpacing: -0.64,
        fontWeight: FontWeight.w500,
        color: colors.contentPrimary,
        fontFeatures: const [FontFeature.proportionalFigures(),],
      ),
      h1: TextStyle(
        fontFamily: headingFont,
        fontSize: 32,
        height: 1.2,
        letterSpacing: -1.28,
        fontWeight: FontWeight.w500,
        color: colors.contentPrimary,
      ),
      h2: TextStyle(
        fontFamily: headingFont,
        fontSize: 24,
        height: 1.2,
        letterSpacing: -0.96,
        fontWeight: FontWeight.w500,
        color: colors.contentPrimary,
      ),
      h3: TextStyle(
        fontFamily: headingFont,
        fontSize: 20,
        height: 1.2,
        letterSpacing: -0.80,
        fontWeight: FontWeight.w500,
        color: colors.contentPrimary,
      ),
      h4: TextStyle(
        fontFamily: headingFont,
        fontSize: 16,
        height: 1.2,
        letterSpacing: -0.48,
        fontWeight: FontWeight.w500,
        color: colors.contentPrimary,
      ),

      // Body -> contentSecondary
      bodyLgMedium: TextStyle(
        fontFamily: bodyFont,
        fontSize: 16,
        height: 1.5,
        letterSpacing: 0,
        fontWeight: FontWeight.w500,
        color: colors.contentSecondary,
      ),
      bodyL: TextStyle(
        fontFamily: bodyFont,
        fontSize: 16,
        height: 1.5,
        letterSpacing: 0,
        fontWeight: FontWeight.w400,
        color: colors.contentSecondary,
      ),
      bodyMdMedium: TextStyle(
        fontFamily: bodyFont,
        fontSize: 14,
        height: 1.5,
        letterSpacing: 0,
        fontWeight: FontWeight.w500,
        color: colors.contentSecondary,
      ),
      bodyMd: TextStyle(
        fontFamily: bodyFont,
        fontSize: 14,
        height: 1.5,
        letterSpacing: 0,
        fontWeight: FontWeight.w400,
        color: colors.contentSecondary,
      ),
      bodySmMedium: TextStyle(
        fontFamily: bodyFont,
        fontSize: 12,
        height: 1.5,
        letterSpacing: 0,
        fontWeight: FontWeight.w500,
        color: colors.contentSecondary,
      ),
      bodyS: TextStyle(
        fontFamily: bodyFont,
        fontSize: 12,
        height: 1.5,
        letterSpacing: 0,
        fontWeight: FontWeight.w400,
        color: colors.contentSecondary,
      ),

      // Labels -> contentTertiary
      labelLg: TextStyle(
        fontFamily: labelFont,
        fontSize: 16,
        height: 1.2,
        letterSpacing: -0.16,
        fontWeight: FontWeight.w500,
        color: colors.contentTertiary,
      ),
      labelMd: TextStyle(
        fontFamily: labelFont,
        fontSize: 14,
        height: 1.2,
        letterSpacing: -0.14,
        fontWeight: FontWeight.w500,
        color: colors.contentTertiary,
      ),
      labelSm: TextStyle(
        fontFamily: labelFont,
        fontSize: 12,
        height: 1.2,
        letterSpacing: -0.12,
        fontWeight: FontWeight.w500,
        color: colors.contentTertiary,
      ),
    );
  }

  @override
  AppTypography copyWith({
    TextStyle? display,
    TextStyle? h1,
    TextStyle? h2,
    TextStyle? h3,
    TextStyle? h4,
    TextStyle? bodyLgMedium,
    TextStyle? bodyL,
    TextStyle? bodyMdMedium,
    TextStyle? bodyMd,
    TextStyle? bodySmMedium,
    TextStyle? bodyS,
    TextStyle? labelLg,
    TextStyle? labelMd,
    TextStyle? labelSm,
  }) {
    return AppTypography(
      display: display ?? this.display,
      h1: h1 ?? this.h1,
      h2: h2 ?? this.h2,
      h3: h3 ?? this.h3,
      h4: h4 ?? this.h4,
      bodyLgMedium: bodyLgMedium ?? this.bodyLgMedium,
      bodyL: bodyL ?? this.bodyL,
      bodyMdMedium: bodyMdMedium ?? this.bodyMdMedium,
      bodyMd: bodyMd ?? this.bodyMd,
      bodySmMedium: bodySmMedium ?? this.bodySmMedium,
      bodyS: bodyS ?? this.bodyS,
      labelLg: labelLg ?? this.labelLg,
      labelMd: labelMd ?? this.labelMd,
      labelSm: labelSm ?? this.labelSm,
    );
  }

  @override
  AppTypography lerp(ThemeExtension<AppTypography>? other, double t) {
    if (other is! AppTypography) return this;
    return AppTypography(
      display: TextStyle.lerp(display, other.display, t) ?? display,
      h1: TextStyle.lerp(h1, other.h1, t) ?? h1,
      h2: TextStyle.lerp(h2, other.h2, t) ?? h2,
      h3: TextStyle.lerp(h3, other.h3, t) ?? h3,
      h4: TextStyle.lerp(h4, other.h4, t) ?? h4,
      bodyLgMedium: TextStyle.lerp(bodyLgMedium, other.bodyLgMedium, t) ?? bodyLgMedium,
      bodyL: TextStyle.lerp(bodyL, other.bodyL, t) ?? bodyL,
      bodyMdMedium: TextStyle.lerp(bodyMdMedium, other.bodyMdMedium, t) ?? bodyMdMedium,
      bodyMd: TextStyle.lerp(bodyMd, other.bodyMd, t) ?? bodyMd,
      bodySmMedium: TextStyle.lerp(bodySmMedium, other.bodySmMedium, t) ?? bodySmMedium,
      bodyS: TextStyle.lerp(bodyS, other.bodyS, t) ?? bodyS,
      labelLg: TextStyle.lerp(labelLg, other.labelLg, t) ?? labelLg,
      labelMd: TextStyle.lerp(labelMd, other.labelMd, t) ?? labelMd,
      labelSm: TextStyle.lerp(labelSm, other.labelSm, t) ?? labelSm,
    );
  }
}

extension TypographyContext on BuildContext {
  AppTypography get typography =>
      Theme.of(this).extension<AppTypography>() ?? AppTypography.regular(AppColors.dark);
}

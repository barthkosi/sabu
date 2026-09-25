import 'package:flutter/material.dart';

@immutable
class AppColors extends ThemeExtension<AppColors> {
  // Background
  final Color bgPrimary;
  final Color bgSecondary;
  final Color bgTertiary;
  final Color bgInverse;
  final Color bgDestructive;

  // Content
  final Color contentPrimary;
  final Color contentSecondary;
  final Color contentTertiary;
  final Color contentInverse;

  const AppColors({
    required this.bgPrimary,
    required this.bgSecondary,
    required this.bgTertiary,
    required this.bgInverse,
    required this.bgDestructive,
    required this.contentPrimary,
    required this.contentSecondary,
    required this.contentTertiary,
    required this.contentInverse,
  });

  /// Dark mode palette directly matching the Notion Color Guide
  static const dark = AppColors(
    bgPrimary: Color(0xFF141414),
    bgSecondary: Color(0xFF1D1D1D),
    bgTertiary: Color(0x0AFFFFFF),
    bgInverse: Color(0xFFFFFFFF),
    bgDestructive: Color(0xFFD91A23),
    contentPrimary: Color(0xFFFFFFFF),
    contentSecondary: Color(0xCCFFFFFF),
    contentTertiary: Color(0x80FFFFFF),
    contentInverse: Color(0xFF141414),
  );

  /// Light mode palette currently mirroring dark values for customization
  static const light = AppColors(
    bgPrimary: Color(0xFF141414),
    bgSecondary: Color(0xFF1D1D1D),
    bgTertiary: Color(0x0AFFFFFF),
    bgInverse: Color(0xFFFFFFFF),
    bgDestructive: Color(0xFFD91A23),
    contentPrimary: Color(0xFFFFFFFF),
    contentSecondary: Color(0xCCFFFFFF),
    contentTertiary: Color(0x80FFFFFF),
    contentInverse: Color(0xFF141414),
  );

  @override
  AppColors copyWith({
    Color? bgPrimary,
    Color? bgSecondary,
    Color? bgTertiary,
    Color? bgInverse,
    Color? bgDestructive,
    Color? contentPrimary,
    Color? contentSecondary,
    Color? contentTertiary,
    Color? contentInverse,
  }) {
    return AppColors(
      bgPrimary: bgPrimary ?? this.bgPrimary,
      bgSecondary: bgSecondary ?? this.bgSecondary,
      bgTertiary: bgTertiary ?? this.bgTertiary,
      bgInverse: bgInverse ?? this.bgInverse,
      bgDestructive: bgDestructive ?? this.bgDestructive,
      contentPrimary: contentPrimary ?? this.contentPrimary,
      contentSecondary: contentSecondary ?? this.contentSecondary,
      contentTertiary: contentTertiary ?? this.contentTertiary,
      contentInverse: contentInverse ?? this.contentInverse,
    );
  }

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      bgPrimary: Color.lerp(bgPrimary, other.bgPrimary, t) ?? bgPrimary,
      bgSecondary: Color.lerp(bgSecondary, other.bgSecondary, t) ?? bgSecondary,
      bgTertiary: Color.lerp(bgTertiary, other.bgTertiary, t) ?? bgTertiary,
      bgInverse: Color.lerp(bgInverse, other.bgInverse, t) ?? bgInverse,
      bgDestructive: Color.lerp(bgDestructive, other.bgDestructive, t) ?? bgDestructive,
      contentPrimary: Color.lerp(contentPrimary, other.contentPrimary, t) ?? contentPrimary,
      contentSecondary: Color.lerp(contentSecondary, other.contentSecondary, t) ?? contentSecondary,
      contentTertiary: Color.lerp(contentTertiary, other.contentTertiary, t) ?? contentTertiary,
      contentInverse: Color.lerp(contentInverse, other.contentInverse, t) ?? contentInverse,
    );
  }
}

extension ColorsContext on BuildContext {
  AppColors get colors =>
      Theme.of(this).extension<AppColors>() ?? AppColors.dark;
}

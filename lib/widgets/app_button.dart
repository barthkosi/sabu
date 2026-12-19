import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

enum AppButtonVariant { primary, secondary, destructive }

enum AppButtonWidth { hug, fill }

class AppButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final Widget? icon;
  final AppButtonVariant variant;
  final AppButtonWidth width;
  final bool showLabel;

  const AppButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.variant = AppButtonVariant.primary,
    this.width = AppButtonWidth.hug,
    this.showLabel = true,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.typography;

    final (Color background, Color content) = switch (variant) {
      AppButtonVariant.primary => (colors.bgInverse, colors.contentInverse),
      AppButtonVariant.secondary => (colors.bgTertiary, colors.contentPrimary),
      AppButtonVariant.destructive => (
        colors.bgDestructive,
        colors.contentPrimary,
      ),
    };

    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 44,
        width: width == AppButtonWidth.fill ? double.infinity : null,
        padding: EdgeInsets.symmetric(
          horizontal: 24,
          vertical: showLabel ? 12 : 10,
        ),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisSize: width == AppButtonWidth.fill
              ? MainAxisSize.max
              : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: icon != null && showLabel ? 8 : 0,
          children: [
            if (icon != null) SizedBox(width: 24, height: 24, child: icon),
            if (showLabel)
              Text(label, style: type.labelMd.copyWith(color: content)),
          ],
        ),
      ),
    );
  }
}

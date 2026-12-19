import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

const sheetHandleColor = Color(0x14FFFFFF);

const toggleTrackOff = Color(0xFF262626);

const toggleTrackOn = Color(0xFF34C759);

class SheetHandle extends StatelessWidget {
  const SheetHandle({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 52,
        height: 6,
        decoration: BoxDecoration(
          color: sheetHandleColor,
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}

class TrialToggle extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;

  const TrialToggle({super.key, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final knob = context.colors.bgInverse;
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: SizedBox(
        width: 64,
        height: 28,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: value ? toggleTrackOn : toggleTrackOff,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Padding(
            padding: const EdgeInsets.all(2),
            child: AnimatedAlign(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOut,
              alignment: value ? Alignment.centerRight : Alignment.centerLeft,
              child: Container(
                width: 38,
                height: 24,
                decoration: BoxDecoration(
                  color: knob,
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class FieldShell extends StatelessWidget {
  final Widget child;
  final bool showChevron;
  final VoidCallback? onTap;

  const FieldShell({
    super.key,
    required this.child,
    this.showChevron = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: colors.bgTertiary,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          spacing: showChevron ? 8 : 0,
          children: [
            Expanded(child: child),
            if (showChevron)
              SvgPicture.asset(
                'assets/icons/chevron-down.svg',
                width: 20,
                height: 20,
                colorFilter: ColorFilter.mode(
                  colors.contentPrimary,
                  BlendMode.srcIn,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class ServiceRow extends StatelessWidget {
  final String name;
  final String iconAsset;
  final String? iconFile;
  final BoxFit iconFit;
  final String? date;
  final String? price;
  final String? cycle;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  const ServiceRow({
    super.key,
    required this.name,
    required this.iconAsset,
    this.iconFile,
    this.iconFit = BoxFit.contain,
    this.date,
    this.price,
    this.cycle,
    this.onTap,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.typography;
    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: colors.bgSecondary,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          spacing: 8,
          children: [
            Expanded(
              child: Row(
                spacing: 8,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      color: colors.bgPrimary,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: iconFile == null
                        ? Image.asset(iconAsset, fit: iconFit)
                        : Image.file(File(iconFile!), fit: BoxFit.cover),
                  ),
                  Expanded(
                    child: Column(
                      spacing: 4,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: type.labelMd.copyWith(
                            color: colors.contentPrimary,
                          ),
                        ),
                        if (date != null) Text(date!, style: type.labelSm),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (price != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Column(
                  spacing: 4,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      price!,
                      style: type.labelMd.copyWith(
                        color: colors.contentPrimary,
                      ),
                    ),
                    if (cycle != null) Text(cycle!, style: type.labelSm),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class IconButtonBase extends StatelessWidget {
  final VoidCallback onTap;
  final String svgAsset;
  final Color backgroundColor;
  final Color? iconColor;

  const IconButtonBase({
    super.key,
    required this.onTap,
    required this.svgAsset,
    required this.backgroundColor,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        padding: const EdgeInsets.all(8),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(12),
        ),
        child: SvgPicture.asset(
          svgAsset,
          width: 24,
          height: 24,
          colorFilter: iconColor != null
              ? ColorFilter.mode(iconColor!, BlendMode.srcIn)
              : null,
        ),
      ),
    );
  }
}
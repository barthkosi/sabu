import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../theme/app_colors.dart';

class IconButtonBase extends StatefulWidget {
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
  State<IconButtonBase> createState() => _IconButtonBaseState();
}

class _IconButtonBaseState extends State<IconButtonBase> {
  var _pressed = false;

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Listener(
      onPointerDown: (_) => _setPressed(true),
      onPointerUp: (_) => _setPressed(false),
      onPointerCancel: (_) => _setPressed(false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _pressed ? 0.92 : 1,
          duration: const Duration(milliseconds: 140),
          curve: Curves.easeOut,
          child: Stack(
            children: [
              Container(
                width: 40,
                height: 40,
                padding: const EdgeInsets.all(8),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: widget.backgroundColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: SvgPicture.asset(
                  widget.svgAsset,
                  width: 24,
                  height: 24,
                  colorFilter: widget.iconColor != null
                      ? ColorFilter.mode(widget.iconColor!, BlendMode.srcIn)
                      : null,
                ),
              ),
              if (_pressed)
                Positioned.fill(
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: colors.bgPrimary.withValues(alpha: 0.22),
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

enum AppButtonVariant { primary, secondary, destructive }

enum AppButtonWidth { hug, fill }

class AppButton extends StatefulWidget {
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
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton> {
  var _pressed = false;

  void _setPressed(bool value) {
    if (_pressed == value || widget.onTap == null) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.typography;

    final (Color background, Color content) = switch (widget.variant) {
      AppButtonVariant.primary => (colors.bgInverse, colors.contentInverse),
      AppButtonVariant.secondary => (colors.bgTertiary, colors.contentPrimary),
      AppButtonVariant.destructive => (
        colors.bgDestructive,
        colors.contentPrimary,
      ),
    };

    return Listener(
      onPointerDown: widget.onTap == null ? null : (_) => _setPressed(true),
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
                height: 44,
                width: widget.width == AppButtonWidth.fill
                    ? double.infinity
                    : null,
                padding: EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: widget.showLabel ? 12 : 10,
                ),
                decoration: BoxDecoration(
                  color: background,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: widget.width == AppButtonWidth.fill
                      ? MainAxisSize.max
                      : MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: widget.icon != null && widget.showLabel ? 8 : 0,
                  children: [
                    if (widget.icon != null)
                      SizedBox(width: 24, height: 24, child: widget.icon),
                    if (widget.showLabel)
                      Text(
                        widget.label,
                        style: type.labelMd.copyWith(color: content),
                      ),
                  ],
                ),
              ),
              if (_pressed)
                Positioned.fill(
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: colors.bgPrimary.withValues(alpha: 0.22),
                        borderRadius: BorderRadius.circular(999),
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

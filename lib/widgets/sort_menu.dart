import 'package:flutter/material.dart';
import '../models/subscription.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

class SortMenu extends StatelessWidget {
  final ValueChanged<SubscriptionSort> onSelect;

  const SortMenu({super.key, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.typography;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.bgSecondary,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.bgTertiary),
      ),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: IntrinsicWidth(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 4,
            children: [
              _SortOption(
                label: 'Due Date',
                style: type.labelMd.copyWith(color: colors.contentPrimary),
                onTap: () => onSelect(SubscriptionSort.dueDate),
              ),
              _SortOption(
                label: 'Alphabetical',
                style: type.labelMd.copyWith(color: colors.contentPrimary),
                onTap: () => onSelect(SubscriptionSort.alphabetical),
              ),
              _SortOption(
                label: 'Price',
                style: type.labelMd.copyWith(color: colors.contentPrimary),
                onTap: () => onSelect(SubscriptionSort.price),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SortOption extends StatelessWidget {
  final String label;
  final TextStyle style;
  final VoidCallback onTap;

  const _SortOption({
    required this.label,
    required this.style,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      key: Key('sort-$label'),
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Align(
          alignment: Alignment.centerLeft,
          child: Text(label, style: style),
        ),
      ),
    );
  }
}

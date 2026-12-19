import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import '../models/subscription.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import 'app_button.dart';
import 'sheet_chrome.dart';

class EditLine {
  final String label;
  final String value;

  const EditLine(this.label, this.value);
}

bool _sameDay(DateTime? a, DateTime? b) {
  if (a == null || b == null) return a == b;
  return a.year == b.year && a.month == b.month && a.day == b.day;
}

bool _sameList(List<String> a, List<String> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

List<EditLine> editsBetween(Subscription before, Subscription after) {
  final lines = <EditLine>[];
  if (before.price != after.price ||
      before.currencyCode != after.currencyCode) {
    lines.add(EditLine('Price', formatMoney(after.price, after.currencyCode)));
  }
  if (before.category != after.category) {
    lines.add(EditLine('Category', after.category ?? ''));
  }
  if (before.cycle != after.cycle) {
    lines.add(EditLine('Frequency', after.cycle));
  }
  if (!_sameDay(before.billingDate, after.billingDate)) {
    lines.add(
      EditLine(
        'Start Date',
        after.billingDate == null ? '' : formatListDate(after.billingDate!),
      ),
    );
  }
  if (before.freeTrial != after.freeTrial) {
    lines.add(EditLine('Free Trial?', after.freeTrial ? 'Yes' : 'No'));
  }
  if (!_sameDay(before.trialStart, after.trialStart)) {
    lines.add(
      EditLine(
        'Trial Start',
        after.trialStart == null ? '' : formatListDate(after.trialStart!),
      ),
    );
  }
  if (!_sameDay(before.trialEnd, after.trialEnd)) {
    lines.add(
      EditLine(
        'Trial End',
        after.trialEnd == null ? '' : formatListDate(after.trialEnd!),
      ),
    );
  }
  if (!_sameList(before.reminders, after.reminders)) {
    lines.add(
      EditLine(
        'Reminders',
        after.reminders.isEmpty ? 'None' : after.reminders.join(', '),
      ),
    );
  }
  return lines;
}

class SubscriptionDetailsSheet extends StatelessWidget {
  final Subscription subscription;
  final String iconAsset;
  final String? iconFile;
  final VoidCallback onBack;
  final VoidCallback onContinue;

  const SubscriptionDetailsSheet({
    super.key,
    required this.subscription,
    required this.iconAsset,
    this.iconFile,
    required this.onBack,
    required this.onContinue,
  });

  @override
  Widget build(BuildContext context) {
    final item = subscription;
    final start = item.billingDate == null
        ? ''
        : formatListDate(item.billingDate!);
    return AnchoredSheet(
      onDismiss: onBack,
      child: Column(
        spacing: 20,
        children: [
          _ServiceHeading(
            name: item.name,
            iconAsset: iconAsset,
            iconFile: iconFile,
          ),
          Column(
            children: [
              _FactRow(
                label: 'Price',
                value: formatMoney(item.price, item.currencyCode),
              ),
              _FactRow(label: 'Category', value: item.category ?? ''),
              _FactRow(label: 'Frequency', value: item.cycle),
              _FactRow(label: 'Start Date', value: start),
              _FactRow(label: 'Times Paid', value: '${item.timesPaid}'),
              _FactRow(
                label: 'Total Spent',
                value: formatMoney(item.totalSpent, item.currencyCode),
              ),
              _FactRow(
                label: 'Free Trial?',
                value: item.freeTrial ? 'Yes' : 'No',
              ),
            ],
          ),
          _SheetButtons(
            leftKey: 'details-back',
            leftLabel: 'Back',
            onLeft: onBack,
            rightKey: 'details-continue',
            rightLabel: 'Continue',
            onRight: onContinue,
          ),
        ],
      ),
    );
  }
}

class HistoryDetailsSheet extends StatelessWidget {
  final HistoryEntry entry;
  final String iconAsset;
  final String? iconFile;
  final bool showActions;
  final VoidCallback onDismiss;
  final VoidCallback onDelete;
  final VoidCallback onEdit;

  const HistoryDetailsSheet({
    super.key,
    required this.entry,
    required this.iconAsset,
    this.iconFile,
    required this.showActions,
    required this.onDismiss,
    required this.onDelete,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final start = entry.startDate == null
        ? ''
        : formatListDate(entry.startDate!);
    return AnchoredSheet(
      onDismiss: onDismiss,
      child: Column(
        spacing: 20,
        children: [
          _ServiceHeading(
            name: entry.name,
            iconAsset: iconAsset,
            iconFile: iconFile,
          ),
          Column(
            children: [
              _FactRow(
                label: 'Price',
                value: formatMoney(entry.price, entry.currencyCode),
              ),
              _FactRow(label: 'Category', value: entry.category ?? ''),
              _FactRow(label: 'Frequency', value: entry.cycle),
              _FactRow(label: 'Date', value: formatListDate(entry.date)),
              _FactRow(label: 'Start Date', value: start),
              _FactRow(label: 'Times Paid', value: '${entry.timesPaid}'),
              _FactRow(
                label: 'Total Spent',
                value: formatMoney(entry.totalSpent, entry.currencyCode),
              ),
              _FactRow(
                label: 'Free Trial?',
                value: entry.freeTrial ? 'Yes' : 'No',
              ),
            ],
          ),
          if (showActions)
            _SheetButtons(
              leftKey: 'history-delete',
              leftLabel: 'Delete',
              onLeft: onDelete,
              rightKey: 'history-edit',
              rightLabel: 'Edit',
              onRight: onEdit,
            ),
        ],
      ),
    );
  }
}

class ConfirmEditsSheet extends StatelessWidget {
  final Subscription before;
  final Subscription after;
  final String iconAsset;
  final String? iconFile;
  final VoidCallback onBack;
  final VoidCallback onContinue;

  const ConfirmEditsSheet({
    super.key,
    required this.before,
    required this.after,
    required this.iconAsset,
    this.iconFile,
    required this.onBack,
    required this.onContinue,
  });

  @override
  Widget build(BuildContext context) {
    final lines = editsBetween(before, after);
    return AnchoredSheet(
      onDismiss: onBack,
      child: Column(
        spacing: 20,
        children: [
          _ServiceHeading(
            name: after.name,
            iconAsset: iconAsset,
            iconFile: iconFile,
            message:
                'You made these edits to \u201C${after.name}\u201D click confirm to save.',
          ),
          Column(
            children: [
              for (final line in lines)
                _FactRow(label: line.label, value: line.value),
            ],
          ),
          _SheetButtons(
            leftKey: 'confirm-back',
            leftLabel: 'Back',
            onLeft: onBack,
            rightKey: 'confirm-continue',
            rightLabel: 'Continue',
            onRight: onContinue,
          ),
        ],
      ),
    );
  }
}

class DeleteSubscriptionSheet extends StatelessWidget {
  final String name;
  final VoidCallback onCancel;
  final VoidCallback onDelete;

  const DeleteSubscriptionSheet({
    super.key,
    required this.name,
    required this.onCancel,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final type = context.typography;
    return AnchoredSheet(
      onDismiss: onCancel,
      child: Column(
        spacing: 16,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              spacing: 8,
              children: [
                SizedBox(
                  width: double.infinity,
                  child: Text(
                    'Delete $name?',
                    textAlign: TextAlign.center,
                    style: type.h2,
                  ),
                ),
                Text(
                  'Lorem ipsum dolor sit amet consectetur. Vitae mauris porttitor aliquet odio enim.',
                  textAlign: TextAlign.center,
                  style: type.bodyMd,
                ),
              ],
            ),
          ),
          _SheetButtons(
            leftKey: 'delete-cancel',
            leftLabel: 'Cancel',
            onLeft: onCancel,
            rightKey: 'delete-confirm',
            rightLabel: 'Delete',
            onRight: onDelete,
            rightVariant: AppButtonVariant.destructive,
          ),
        ],
      ),
    );
  }
}

class UndoToast extends StatelessWidget {
  final String message;
  final VoidCallback onUndo;

  const UndoToast({super.key, required this.message, required this.onUndo});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.typography;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.bgSecondary,
        borderRadius: BorderRadius.circular(32),
      ),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(
                message,
                style: type.labelMd.copyWith(color: colors.contentPrimary),
              ),
            ),
            GestureDetector(
              key: const Key('undo-button'),
              onTap: onUndo,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.bgTertiary,
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  child: Text(
                    'Undo',
                    style: type.labelSm.copyWith(color: colors.contentPrimary),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AnchoredSheet extends StatelessWidget {
  final Widget child;
  final VoidCallback onDismiss;

  const AnchoredSheet({
    super.key,
    required this.child,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final media = MediaQuery.of(context);
    final bottom = math.max(
      media.viewPadding.bottom + 2,
      media.viewInsets.bottom,
    );
    final maxHeight = media.size.height - media.viewPadding.top - 20 - bottom;
    return Positioned.fill(
      child: Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              onTap: onDismiss,
              behavior: HitTestBehavior.opaque,
              child: const SizedBox.expand(),
            ),
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: bottom,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxHeight: maxHeight),
              child: Material(
                color: colors.bgSecondary,
                borderRadius: BorderRadius.circular(32),
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  children: [
                    CustomScrollView(
                      shrinkWrap: true,
                      slivers: [
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(12, 28, 12, 12),
                          sliver: SliverToBoxAdapter(child: child),
                        ),
                      ],
                    ),
                    const Positioned(
                      top: 8,
                      left: 0,
                      right: 0,
                      child: SheetHandle(),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ServiceHeading extends StatelessWidget {
  final String name;
  final String iconAsset;
  final String? iconFile;
  final String? message;

  const _ServiceHeading({
    required this.name,
    required this.iconAsset,
    this.iconFile,
    this.message,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.typography;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        spacing: 8,
        children: [
          Container(
            width: 88,
            height: 88,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: colors.bgPrimary,
              borderRadius: BorderRadius.circular(16),
            ),
            child: iconFile == null
                ? Image.asset(iconAsset, fit: BoxFit.contain)
                : Image.file(File(iconFile!), fit: BoxFit.cover),
          ),
          SizedBox(
            width: double.infinity,
            child: Text(name, textAlign: TextAlign.center, style: type.h2),
          ),
          if (message != null)
            Text(message!, textAlign: TextAlign.center, style: type.bodyMd),
        ],
      ),
    );
  }
}

class _FactRow extends StatelessWidget {
  final String label;
  final String value;

  const _FactRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final style = context.typography.labelMd;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 8, 12),
      child: Row(
        children: [
          Text(label, style: style.copyWith(color: colors.contentSecondary)),
          const Spacer(),
          Text(value, style: style.copyWith(color: colors.contentPrimary)),
        ],
      ),
    );
  }
}

class _SheetButtons extends StatelessWidget {
  final String leftKey;
  final String leftLabel;
  final VoidCallback onLeft;
  final String rightKey;
  final String rightLabel;
  final VoidCallback onRight;
  final AppButtonVariant rightVariant;

  const _SheetButtons({
    required this.leftKey,
    required this.leftLabel,
    required this.onLeft,
    required this.rightKey,
    required this.rightLabel,
    required this.onRight,
    this.rightVariant = AppButtonVariant.primary,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 12,
      children: [
        Expanded(
          child: AppButton(
            key: Key(leftKey),
            label: leftLabel,
            variant: AppButtonVariant.secondary,
            width: AppButtonWidth.fill,
            onTap: onLeft,
          ),
        ),
        Expanded(
          child: AppButton(
            key: Key(rightKey),
            label: rightLabel,
            variant: rightVariant,
            width: AppButtonWidth.fill,
            onTap: onRight,
          ),
        ),
      ],
    );
  }
}

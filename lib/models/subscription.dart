import 'package:flutter/painting.dart';

class Subscription {
  final String name;
  final double price;
  final String currencyCode;
  final String cycle;
  final DateTime? billingDate;
  final String iconAsset;
  final BoxFit iconFit;
  final String? category;
  final bool freeTrial;
  final DateTime? trialStart;
  final DateTime? trialEnd;
  final List<String> reminders;

  const Subscription({
    required this.name,
    required this.price,
    required this.currencyCode,
    required this.cycle,
    required this.billingDate,
    required this.iconAsset,
    this.iconFit = BoxFit.contain,
    this.category,
    this.freeTrial = false,
    this.trialStart,
    this.trialEnd,
    this.reminders = const [],
  });
}

const monthLabels = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

String formatListDate(DateTime date) {
  return '${date.day} ${monthLabels[date.month - 1]}, ${date.year}';
}

String formatFieldDate(DateTime date) {
  final day = date.day.toString().padLeft(2, '0');
  final month = date.month.toString().padLeft(2, '0');
  return '$day-$month-${date.year}';
}

String formatMoney(double amount) => '\$${amount.toStringAsFixed(2)}';

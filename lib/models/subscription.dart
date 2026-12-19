import 'package:flutter/painting.dart';

class Subscription {
  final String name;
  final double price;
  final String currencyCode;
  final String cycle;
  final DateTime? billingDate;
  final String iconAsset;
  final String? iconFile;
  final BoxFit iconFit;
  final String? category;
  final bool freeTrial;
  final DateTime? trialStart;
  final DateTime? trialEnd;
  final List<String> reminders;
  final int timesPaid;

  const Subscription({
    required this.name,
    required this.price,
    required this.currencyCode,
    required this.cycle,
    required this.billingDate,
    required this.iconAsset,
    this.iconFile,
    this.iconFit = BoxFit.contain,
    this.category,
    this.freeTrial = false,
    this.trialStart,
    this.trialEnd,
    this.reminders = const [],
    this.timesPaid = 0,
  });

  double get totalSpent => price * timesPaid;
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

const currencySymbols = {
  'USD': '\$',
  'EUR': '€',
  'GBP': '£',
  'NGN': '₦',
  'JPY': '¥',
  'CAD': r'CA$',
  'AUD': r'A$',
  'CNY': '¥',
  'INR': '₹',
  'CHF': 'CHF ',
};

String formatMoney(double amount, [String currencyCode = 'USD']) {
  final symbol = currencySymbols[currencyCode] ?? '$currencyCode ';
  final digits = currencyCode == 'JPY' ? 0 : 2;
  return '$symbol${amount.toStringAsFixed(digits)}';
}

String formatDue(List<Subscription> items) {
  if (items.isEmpty) return formatMoney(0);
  final code = items.first.currencyCode;
  final total = items.fold<double>(0, (sum, item) => sum + item.price);
  final shared = items.every((item) => item.currencyCode == code);
  return formatMoney(total, shared ? code : 'USD');
}

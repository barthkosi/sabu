import 'dart:math' as math;

import 'package:flutter/painting.dart';

class Subscription {
  final String id;
  final String name;
  final double price;
  final String currencyCode;
  final String cycle;
  final DateTime? billingDate;
  final DateTime? startDate;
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
    this.id = '',
    required this.name,
    required this.price,
    required this.currencyCode,
    required this.cycle,
    required this.billingDate,
    this.startDate,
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

  DateTime? get startedOn => startDate ?? billingDate;

  double get totalSpent => price * timesPaid;

  Subscription copyWith({
    String? id,
    String? name,
    double? price,
    String? currencyCode,
    String? cycle,
    DateTime? billingDate,
    DateTime? startDate,
    String? iconAsset,
    String? iconFile,
    BoxFit? iconFit,
    String? category,
    bool? freeTrial,
    DateTime? trialStart,
    DateTime? trialEnd,
    List<String>? reminders,
    int? timesPaid,
    bool clearIconFile = false,
  }) {
    return Subscription(
      id: id ?? this.id,
      name: name ?? this.name,
      price: price ?? this.price,
      currencyCode: currencyCode ?? this.currencyCode,
      cycle: cycle ?? this.cycle,
      billingDate: billingDate ?? this.billingDate,
      startDate: startDate ?? this.startDate,
      iconAsset: iconAsset ?? this.iconAsset,
      iconFile: clearIconFile ? null : iconFile ?? this.iconFile,
      iconFit: iconFit ?? this.iconFit,
      category: category ?? this.category,
      freeTrial: freeTrial ?? this.freeTrial,
      trialStart: trialStart ?? this.trialStart,
      trialEnd: trialEnd ?? this.trialEnd,
      reminders: reminders ?? this.reminders,
      timesPaid: timesPaid ?? this.timesPaid,
    );
  }

  Map<String, Object?> toJson() {
    return {
      'id': id,
      'name': name,
      'price': price,
      'currencyCode': currencyCode,
      'cycle': cycle,
      'billingDate': billingDate?.toIso8601String(),
      'startDate': startDate?.toIso8601String(),
      'iconAsset': iconAsset,
      'iconFile': iconFile,
      'iconFit': iconFit == BoxFit.cover ? 'cover' : 'contain',
      'category': category,
      'freeTrial': freeTrial,
      'trialStart': trialStart?.toIso8601String(),
      'trialEnd': trialEnd?.toIso8601String(),
      'reminders': reminders,
      'timesPaid': timesPaid,
    };
  }

  factory Subscription.fromJson(Map<String, Object?> json) {
    return Subscription(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0,
      currencyCode: json['currencyCode'] as String? ?? 'USD',
      cycle: json['cycle'] as String? ?? 'Monthly',
      billingDate: _parseDate(json['billingDate']),
      startDate: _parseDate(json['startDate']),
      iconAsset: json['iconAsset'] as String? ?? '',
      iconFile: json['iconFile'] as String?,
      iconFit: json['iconFit'] == 'cover' ? BoxFit.cover : BoxFit.contain,
      category: json['category'] as String?,
      freeTrial: json['freeTrial'] as bool? ?? false,
      trialStart: _parseDate(json['trialStart']),
      trialEnd: _parseDate(json['trialEnd']),
      reminders: [
        for (final item in json['reminders'] as List? ?? const [])
          item as String,
      ],
      timesPaid: json['timesPaid'] as int? ?? 0,
    );
  }
}

class HistoryEntry {
  final String id;
  final String subscriptionId;
  final String name;
  final double price;
  final String currencyCode;
  final String cycle;
  final DateTime date;
  final DateTime? startDate;
  final String iconAsset;
  final String? iconFile;
  final BoxFit iconFit;
  final String? category;
  final bool freeTrial;
  final int timesPaid;

  const HistoryEntry({
    required this.id,
    required this.subscriptionId,
    required this.name,
    required this.price,
    required this.currencyCode,
    required this.cycle,
    required this.date,
    this.startDate,
    required this.iconAsset,
    this.iconFile,
    this.iconFit = BoxFit.contain,
    this.category,
    this.freeTrial = false,
    this.timesPaid = 0,
  });

  double get totalSpent => price * timesPaid;

  HistoryEntry copyWith({
    String? name,
    double? price,
    String? currencyCode,
    String? cycle,
    DateTime? date,
    DateTime? startDate,
    String? iconAsset,
    String? iconFile,
    BoxFit? iconFit,
    String? category,
    bool? freeTrial,
    int? timesPaid,
    bool clearIconFile = false,
  }) {
    return HistoryEntry(
      id: id,
      subscriptionId: subscriptionId,
      name: name ?? this.name,
      price: price ?? this.price,
      currencyCode: currencyCode ?? this.currencyCode,
      cycle: cycle ?? this.cycle,
      date: date ?? this.date,
      startDate: startDate ?? this.startDate,
      iconAsset: iconAsset ?? this.iconAsset,
      iconFile: clearIconFile ? null : iconFile ?? this.iconFile,
      iconFit: iconFit ?? this.iconFit,
      category: category ?? this.category,
      freeTrial: freeTrial ?? this.freeTrial,
      timesPaid: timesPaid ?? this.timesPaid,
    );
  }

  factory HistoryEntry.fromSubscription(
    Subscription item, {
    required String id,
    DateTime? date,
  }) {
    return HistoryEntry(
      id: id,
      subscriptionId: item.id,
      name: item.name,
      price: item.price,
      currencyCode: item.currencyCode,
      cycle: item.cycle,
      date: date ?? item.billingDate ?? item.startedOn ?? DateTime.now(),
      startDate: item.startedOn,
      iconAsset: item.iconAsset,
      iconFile: item.iconFile,
      iconFit: item.iconFit,
      category: item.category,
      freeTrial: item.freeTrial,
      timesPaid: item.timesPaid,
    );
  }

  Map<String, Object?> toJson() {
    return {
      'id': id,
      'subscriptionId': subscriptionId,
      'name': name,
      'price': price,
      'currencyCode': currencyCode,
      'cycle': cycle,
      'date': date.toIso8601String(),
      'startDate': startDate?.toIso8601String(),
      'iconAsset': iconAsset,
      'iconFile': iconFile,
      'iconFit': iconFit == BoxFit.cover ? 'cover' : 'contain',
      'category': category,
      'freeTrial': freeTrial,
      'timesPaid': timesPaid,
    };
  }

  factory HistoryEntry.fromJson(Map<String, Object?> json) {
    return HistoryEntry(
      id: json['id'] as String? ?? '',
      subscriptionId: json['subscriptionId'] as String? ?? '',
      name: json['name'] as String? ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0,
      currencyCode: json['currencyCode'] as String? ?? 'USD',
      cycle: json['cycle'] as String? ?? 'Monthly',
      date: _parseDate(json['date']) ?? DateTime.now(),
      startDate: _parseDate(json['startDate']),
      iconAsset: json['iconAsset'] as String? ?? '',
      iconFile: json['iconFile'] as String?,
      iconFit: json['iconFit'] == 'cover' ? BoxFit.cover : BoxFit.contain,
      category: json['category'] as String?,
      freeTrial: json['freeTrial'] as bool? ?? false,
      timesPaid: json['timesPaid'] as int? ?? 0,
    );
  }
}

DateTime? _parseDate(Object? value) {
  if (value is! String || value.isEmpty) return null;
  return DateTime.tryParse(value);
}

bool sameDay(DateTime a, DateTime b) {
  return a.year == b.year && a.month == b.month && a.day == b.day;
}

DateTime dateOnly(DateTime value) {
  return DateTime(value.year, value.month, value.day);
}

int _daysInMonth(int year, int month) => DateTime(year, month + 1, 0).day;

DateTime addMonthsClamped(DateTime anchor, int months) {
  final total = anchor.month - 1 + months;
  final year = anchor.year + total ~/ 12;
  final month = total % 12 + 1;
  final day = math.min(anchor.day, _daysInMonth(year, month));
  return DateTime(year, month, day);
}

DateTime occurrenceAt(DateTime anchor, String cycle, int index) {
  final start = dateOnly(anchor);
  if (index <= 0) return start;
  return switch (cycle) {
    'Weekly' => start.add(Duration(days: 7 * index)),
    'Quarterly' => addMonthsClamped(start, 3 * index),
    'Yearly' => addMonthsClamped(start, 12 * index),
    _ => addMonthsClamped(start, index),
  };
}

DateTime? billingAnchor(Subscription item) {
  if (item.freeTrial && item.trialEnd != null) {
    return dateOnly(item.trialEnd!);
  }
  final start = item.startDate ?? item.billingDate;
  return start == null ? null : dateOnly(start);
}

/// Next charge on or after [now]. A due date that falls today is still due today.
DateTime? nextDueDate(Subscription item, DateTime now) {
  final anchor = billingAnchor(item);
  if (anchor == null) return null;
  final today = dateOnly(now);
  if (!anchor.isBefore(today)) return anchor;
  var index = 0;
  var due = anchor;
  while (due.isBefore(today)) {
    index += 1;
    due = occurrenceAt(anchor, item.cycle, index);
    if (index > 10000) break;
  }
  return due;
}

/// Due dates that have already passed. Today is not logged until the next day.
List<DateTime> passedDueDates(Subscription item, DateTime now) {
  final anchor = billingAnchor(item);
  if (anchor == null) return const [];
  final today = dateOnly(now);
  final dates = <DateTime>[];
  var index = 0;
  var due = anchor;
  while (due.isBefore(today)) {
    dates.add(due);
    index += 1;
    due = occurrenceAt(anchor, item.cycle, index);
    if (index > 10000) break;
  }
  return dates;
}

String paymentHistoryId(String subscriptionId, DateTime due) {
  return 'pay-$subscriptionId-${due.year}-${due.month}-${due.day}';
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

enum DuePeriod { week, month, year }

const defaultDuePeriod = DuePeriod.month;

const duePeriodOptions = ['Due This Week', 'Due This Month', 'Due This Year'];

String duePeriodLabel(DuePeriod period) {
  return switch (period) {
    DuePeriod.week => 'Due This Week',
    DuePeriod.month => 'Due This Month',
    DuePeriod.year => 'Due This Year',
  };
}

DuePeriod duePeriodFromLabel(String? label) {
  return switch (label) {
    'Due This Week' => DuePeriod.week,
    'Due This Year' => DuePeriod.year,
    _ => DuePeriod.month,
  };
}

String duePeriodName(DuePeriod period) {
  return switch (period) {
    DuePeriod.week => 'week',
    DuePeriod.month => 'month',
    DuePeriod.year => 'year',
  };
}

DuePeriod duePeriodFromName(String? name) {
  return switch (name) {
    'week' => DuePeriod.week,
    'year' => DuePeriod.year,
    _ => DuePeriod.month,
  };
}

/// Monday-start calendar week that contains [now].
DateTime startOfWeek(DateTime now) {
  final today = dateOnly(now);
  return today.subtract(Duration(days: today.weekday - DateTime.monday));
}

DateTime endOfWeek(DateTime now) {
  return startOfWeek(now).add(const Duration(days: 6));
}

DateTime endOfDuePeriod(DateTime now, DuePeriod period) {
  final today = dateOnly(now);
  return switch (period) {
    DuePeriod.week => endOfWeek(today),
    DuePeriod.month => DateTime(today.year, today.month + 1, 0),
    DuePeriod.year => DateTime(today.year, 12, 31),
  };
}

bool dateInDuePeriod(DateTime date, DateTime now, DuePeriod period) {
  final day = dateOnly(date);
  final today = dateOnly(now);
  return switch (period) {
    DuePeriod.week =>
      !day.isBefore(startOfWeek(today)) && !day.isAfter(endOfWeek(today)),
    DuePeriod.month => day.year == today.year && day.month == today.month,
    DuePeriod.year => day.year == today.year,
  };
}

/// Charges whose due date falls in the selected calendar period.
int dueCountInPeriod(Subscription item, DateTime now, DuePeriod period) {
  final anchor = billingAnchor(item);
  if (anchor == null) return 0;
  final periodEnd = endOfDuePeriod(now, period);
  var count = 0;
  var index = 0;
  var due = anchor;
  while (!due.isAfter(periodEnd)) {
    if (dateInDuePeriod(due, now, period)) count += 1;
    index += 1;
    due = occurrenceAt(anchor, item.cycle, index);
    if (index > 10000) break;
  }
  return count;
}

double dueTotalForPeriod(
  List<Subscription> items,
  DateTime now,
  DuePeriod period,
) {
  return items.fold<double>(
    0,
    (sum, item) => sum + item.price * dueCountInPeriod(item, now, period),
  );
}

String formatDue(
  List<Subscription> items, {
  DateTime? now,
  DuePeriod period = defaultDuePeriod,
}) {
  if (items.isEmpty) return formatMoney(0);
  final today = now ?? DateTime.now();
  final code = items.first.currencyCode;
  final total = dueTotalForPeriod(items, today, period);
  final shared = items.every((item) => item.currencyCode == code);
  return formatMoney(total, shared ? code : 'USD');
}

enum SubscriptionSort { none, dueDate, alphabetical, price }

String sortLabel(SubscriptionSort sort) {
  return switch (sort) {
    SubscriptionSort.none => 'Sort',
    SubscriptionSort.dueDate => 'Due Date',
    SubscriptionSort.alphabetical => 'Alphabetical',
    SubscriptionSort.price => 'Price',
  };
}

List<int> sortedIndexes(
  List<Subscription> items,
  SubscriptionSort sort, {
  DateTime? now,
}) {
  final indexes = [for (var i = 0; i < items.length; i++) i];
  switch (sort) {
    case SubscriptionSort.none:
      return indexes;
    case SubscriptionSort.dueDate:
      final today = now ?? DateTime.now();
      indexes.sort((a, b) {
        final left = nextDueDate(items[a], today);
        final right = nextDueDate(items[b], today);
        if (left == null && right == null) return a.compareTo(b);
        if (left == null) return 1;
        if (right == null) return -1;
        final byDate = left.compareTo(right);
        return byDate != 0 ? byDate : a.compareTo(b);
      });
    case SubscriptionSort.alphabetical:
      indexes.sort((a, b) {
        final byName = items[a].name.toLowerCase().compareTo(
          items[b].name.toLowerCase(),
        );
        return byName != 0 ? byName : a.compareTo(b);
      });
    case SubscriptionSort.price:
      indexes.sort((a, b) {
        final byPrice = items[a].price.compareTo(items[b].price);
        return byPrice != 0 ? byPrice : a.compareTo(b);
      });
  }
  return indexes;
}

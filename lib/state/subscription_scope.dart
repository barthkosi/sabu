import 'package:flutter/material.dart';
import '../models/subscription.dart';

class SubscriptionStore extends ChangeNotifier {
  final List<Subscription> items = [];

  void add(Subscription subscription) {
    items.add(subscription);
    notifyListeners();
  }

  void replaceAll(List<Subscription> next) {
    items
      ..clear()
      ..addAll(next);
    notifyListeners();
  }

  double get dueTotal => items.fold(0, (sum, item) => sum + item.price);
}

class SubscriptionScope extends InheritedNotifier<SubscriptionStore> {
  const SubscriptionScope({
    super.key,
    required SubscriptionStore store,
    required super.child,
  }) : super(notifier: store);

  static SubscriptionStore of(BuildContext context) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<SubscriptionScope>();
    assert(scope != null, 'SubscriptionScope is missing');
    return scope!.notifier!;
  }
}

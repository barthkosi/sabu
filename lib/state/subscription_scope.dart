import 'dart:async';

import 'package:flutter/material.dart';
import '../models/subscription.dart';
import '../services/subscription_storage.dart';

class SubscriptionStore extends ChangeNotifier {
  final List<Subscription> items = [];
  final List<HistoryEntry> history = [];
  SubscriptionStorage? storage;
  var _nextId = 1;

  Future<void> attachDisk([SubscriptionStorage? next]) async {
    storage = next ?? await SubscriptionStorage.open();
    final loaded = await storage!.load();
    items
      ..clear()
      ..addAll(loaded.subscriptions);
    history
      ..clear()
      ..addAll(loaded.history);
    notifyListeners();
  }

  Future<void> persist() async {
    await _persistImagesThenSave();
  }

  String _freshId(String prefix) {
    final id = '$prefix-${DateTime.now().microsecondsSinceEpoch}-$_nextId';
    _nextId += 1;
    return id;
  }

  Subscription _ensureId(Subscription subscription) {
    if (subscription.id.isNotEmpty) return subscription;
    return subscription.copyWith(id: _freshId('sub'));
  }

  int _dueDateIndex(Subscription next) {
    final date = next.billingDate;
    if (date == null) return items.length;
    for (var i = 0; i < items.length; i++) {
      final other = items[i].billingDate;
      if (other == null || date.isBefore(other)) return i;
    }
    return items.length;
  }

  void add(Subscription subscription) {
    final next = _ensureId(subscription);
    items.insert(_dueDateIndex(next), next);
    history.insert(
      0,
      HistoryEntry.fromSubscription(next, id: _freshId('history')),
    );
    notifyListeners();
    unawaited(_persistImagesThenSave());
  }

  void replaceAll(List<Subscription> next, {List<HistoryEntry>? nextHistory}) {
    items
      ..clear()
      ..addAll([for (final item in next) _ensureId(item)]);
    if (nextHistory != null) {
      history
        ..clear()
        ..addAll(nextHistory);
    } else {
      _syncHistory();
    }
    notifyListeners();
    unawaited(_persistImagesThenSave());
  }

  Future<void> _persistImagesThenSave() async {
    final disk = storage;
    if (disk == null) return;
    disk.saveSync(StoredState(subscriptions: items, history: history));
    var changed = false;
    for (var i = 0; i < items.length; i++) {
      final path = items[i].iconFile;
      if (path == null) continue;
      final stored = await disk.persistImage(path);
      if (stored != path) {
        items[i] = items[i].copyWith(iconFile: stored);
        changed = true;
      }
    }
    if (changed) {
      _syncHistory();
      notifyListeners();
    }
    await disk.save(StoredState(subscriptions: items, history: history));
  }

  void _syncHistory() {
    final live = {for (final item in items) item.id: item};
    for (var i = 0; i < history.length; i++) {
      final current = live[history[i].subscriptionId];
      if (current == null) continue;
      history[i] = history[i].copyWith(
        name: current.name,
        price: current.price,
        currencyCode: current.currencyCode,
        cycle: current.cycle,
        startDate: current.startedOn,
        iconAsset: current.iconAsset,
        iconFile: current.iconFile,
        iconFit: current.iconFit,
        category: current.category,
        freeTrial: current.freeTrial,
        timesPaid: current.timesPaid,
        clearIconFile: current.iconFile == null,
      );
    }
    for (final item in items) {
      final exists = history.any((entry) => entry.subscriptionId == item.id);
      if (!exists) {
        history.insert(
          0,
          HistoryEntry.fromSubscription(item, id: _freshId('history')),
        );
      }
    }
  }

  Subscription? subscriptionById(String id) {
    for (final item in items) {
      if (item.id == id) return item;
    }
    return null;
  }

  int indexOfId(String id) {
    for (var i = 0; i < items.length; i++) {
      if (items[i].id == id) return i;
    }
    return -1;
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

import 'dart:async';

import 'package:flutter/material.dart';
import '../models/subscription.dart';
import '../services/subscription_storage.dart';

class SubscriptionStore extends ChangeNotifier {
  final List<Subscription> items = [];
  final List<HistoryEntry> history = [];
  SubscriptionStorage? storage;
  DuePeriod duePeriod = defaultDuePeriod;
  var _nextId = 1;
  Future<void> _saveChain = Future.value();

  Future<void> attachDisk([SubscriptionStorage? next]) async {
    storage = next ?? await SubscriptionStorage.open();
    final loaded = await storage!.load();
    items
      ..clear()
      ..addAll(loaded.subscriptions);
    history
      ..clear()
      ..addAll(loaded.history);
    duePeriod = loaded.duePeriod;
    syncPayments(DateTime.now());
    notifyListeners();
  }

  void setDuePeriod(DuePeriod period) {
    if (duePeriod == period) return;
    duePeriod = period;
    notifyListeners();
    unawaited(_persistImagesThenSave());
  }

  Future<void> persist() => _persistImagesThenSave();

  String _freshId(String prefix) {
    final id = '$prefix-${DateTime.now().microsecondsSinceEpoch}-$_nextId';
    _nextId += 1;
    return id;
  }

  Subscription _ensureId(Subscription subscription) {
    if (subscription.id.isNotEmpty) return subscription;
    return subscription.copyWith(id: _freshId('sub'));
  }

  int _dueDateIndex(Subscription next, DateTime now) {
    final date = nextDueDate(next, now);
    if (date == null) return items.length;
    for (var i = 0; i < items.length; i++) {
      final other = nextDueDate(items[i], now);
      if (other == null || date.isBefore(other)) return i;
    }
    return items.length;
  }

  void add(Subscription subscription) {
    final now = DateTime.now();
    final next = _ensureId(subscription);
    items.insert(_dueDateIndex(next, now), next);
    syncPayments(now);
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
    syncPayments(DateTime.now());
    notifyListeners();
    unawaited(_persistImagesThenSave());
  }

  Future<void> _persistImagesThenSave() {
    final run = _saveChain.then((_) => _writeDisk());
    _saveChain = run.catchError((_) {});
    return run;
  }

  Future<void> _writeDisk() async {
    final disk = storage;
    if (disk == null) return;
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
    if (changed) _syncHistory();
    for (var i = 0; i < history.length; i++) {
      final path = history[i].iconFile;
      if (path == null) continue;
      final stored = await disk.persistImage(path);
      if (stored != path) {
        history[i] = history[i].copyWith(iconFile: stored);
        changed = true;
      }
    }
    if (changed) notifyListeners();
    await disk.save(
      StoredState(subscriptions: items, history: history, duePeriod: duePeriod),
    );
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
  }

  void syncPayments(DateTime now) {
    var changed = false;
    for (var i = 0; i < items.length; i++) {
      final item = items[i];
      if (item.id.isEmpty) continue;
      final passed = passedDueDates(item, now);
      if (item.timesPaid != passed.length) {
        items[i] = item.copyWith(timesPaid: passed.length);
        changed = true;
      }
      for (final due in passed) {
        final stableId = paymentHistoryId(item.id, due);
        final index = history.indexWhere(
          (entry) =>
              entry.subscriptionId == item.id && sameDay(entry.date, due),
        );
        if (index >= 0) {
          if (history[index].id != stableId) {
            final current = history[index];
            history[index] = HistoryEntry(
              id: stableId,
              subscriptionId: current.subscriptionId,
              name: current.name,
              price: current.price,
              currencyCode: current.currencyCode,
              cycle: current.cycle,
              date: current.date,
              startDate: current.startDate,
              iconAsset: current.iconAsset,
              iconFile: current.iconFile,
              iconFit: current.iconFit,
              category: current.category,
              freeTrial: current.freeTrial,
              timesPaid: current.timesPaid,
            );
            changed = true;
          }
          continue;
        }
        history.add(
          HistoryEntry.fromSubscription(items[i], id: stableId, date: due),
        );
        changed = true;
      }
    }
    final live = {for (final item in items) item.id: item};
    final before = history.length;
    history.removeWhere((entry) {
      final item = live[entry.subscriptionId];
      if (item == null) return false;
      return !passedDueDates(item, now).any((due) => sameDay(due, entry.date));
    });
    if (history.length != before) changed = true;
    if (!changed) return;
    _syncHistory();
    notifyListeners();
    unawaited(_persistImagesThenSave());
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

  double dueTotal([DateTime? now]) =>
      dueTotalForPeriod(items, now ?? DateTime.now(), duePeriod);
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

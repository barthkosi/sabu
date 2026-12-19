import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../models/catalog.dart';
import '../models/subscription.dart';

class StoredState {
  final List<Subscription> subscriptions;
  final List<HistoryEntry> history;

  const StoredState({required this.subscriptions, required this.history});
}

class SubscriptionStorage {
  final Directory directory;

  SubscriptionStorage(this.directory);

  File get _file => File('${directory.path}/sabu_store.json');

  Directory get iconsDirectory => Directory('${directory.path}/icons');

  static Future<SubscriptionStorage> open() async {
    try {
      final docs = await getApplicationDocumentsDirectory();
      return SubscriptionStorage(docs);
    } catch (_) {
      final support = await getApplicationSupportDirectory();
      return SubscriptionStorage(support);
    }
  }

  Future<StoredState> load() async {
    if (!await _file.exists()) {
      final seeded = StoredState(
        subscriptions: designedSubscriptions(),
        history: designedHistory(),
      );
      await save(seeded);
      return seeded;
    }
    final raw = jsonDecode(await _file.readAsString());
    final map = Map<String, Object?>.from(raw as Map);
    return StoredState(
      subscriptions: [
        for (final item in map['subscriptions'] as List? ?? const [])
          Subscription.fromJson(Map<String, Object?>.from(item as Map)),
      ],
      history: [
        for (final item in map['history'] as List? ?? const [])
          HistoryEntry.fromJson(Map<String, Object?>.from(item as Map)),
      ],
    );
  }

  String _encode(StoredState state) {
    return jsonEncode({
      'subscriptions': [for (final item in state.subscriptions) item.toJson()],
      'history': [for (final item in state.history) item.toJson()],
    });
  }

  void saveSync(StoredState state) {
    directory.createSync(recursive: true);
    _file.writeAsStringSync(_encode(state), flush: true);
  }

  Future<void> save(StoredState state) async {
    await directory.create(recursive: true);
    await _file.writeAsString(_encode(state), flush: true);
  }

  Future<String> persistImage(String sourcePath) async {
    final source = File(sourcePath);
    if (!await source.exists()) return sourcePath;
    if (sourcePath.startsWith(iconsDirectory.path)) return sourcePath;
    await iconsDirectory.create(recursive: true);
    final dot = sourcePath.lastIndexOf('.');
    final ext = dot == -1 ? '' : sourcePath.substring(dot);
    final dest = File(
      '${iconsDirectory.path}/${DateTime.now().microsecondsSinceEpoch}$ext',
    );
    await source.copy(dest.path);
    return dest.path;
  }
}

import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../models/subscription.dart';

class StoredState {
  final List<Subscription> subscriptions;
  final List<HistoryEntry> history;
  final DuePeriod duePeriod;

  const StoredState({
    required this.subscriptions,
    required this.history,
    this.duePeriod = defaultDuePeriod,
  });
}

class SubscriptionStorage {
  static const iconsFolder = 'custom_icons';
  static const legacyIconsFolder = 'icons';

  /// Last storage directory opened on this isolate. Widgets use it to turn a
  /// stored relative icon path back into a file the current sandbox can read.
  static Directory? activeDirectory;

  final Directory directory;

  SubscriptionStorage(this.directory) {
    activeDirectory = directory;
  }

  File get _file => File('${directory.path}/sabu_store.json');

  Directory get iconsDirectory => Directory('${directory.path}/$iconsFolder');

  static Future<SubscriptionStorage> open() async {
    Directory docs;
    try {
      docs = await getApplicationDocumentsDirectory();
    } catch (_) {
      docs = await getApplicationSupportDirectory();
    }
    await docs.create(recursive: true);
    return SubscriptionStorage(docs);
  }

  Future<StoredState> load() async {
    if (!await _file.exists()) {
      return const StoredState(subscriptions: [], history: []);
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
      duePeriod: duePeriodFromName(map['duePeriod'] as String?),
    );
  }

  String _encode(StoredState state) {
    return jsonEncode({
      'subscriptions': [
        for (final item in state.subscriptions) _subscriptionJson(item),
      ],
      'history': [for (final item in state.history) _historyJson(item)],
      'duePeriod': duePeriodName(state.duePeriod),
    });
  }

  Map<String, Object?> _subscriptionJson(Subscription item) {
    final json = item.toJson();
    json['iconFile'] = storedIconPath(item.iconFile);
    return json;
  }

  Map<String, Object?> _historyJson(HistoryEntry item) {
    final json = item.toJson();
    json['iconFile'] = storedIconPath(item.iconFile);
    return json;
  }

  void saveSync(StoredState state) {
    _writeAtomicSync(_file, _encode(state));
  }

  Future<void> save(StoredState state) async {
    await _writeAtomic(_file, _encode(state));
  }

  /// Copies [sourcePath] into the app documents directory and returns a
  /// relative path such as `custom_icons/171000.png`.
  Future<String> persistImage(String sourcePath) async {
    final existingRelative = _relativeIfPresent(sourcePath);
    if (existingRelative != null) return existingRelative;

    final resolved = resolveIconPath(sourcePath);
    final source = File(resolved);
    if (!await source.exists()) return storedIconPath(sourcePath) ?? sourcePath;

    final alreadyStored = _relativeInsideStore(resolved);
    if (alreadyStored != null && alreadyStored.startsWith('$iconsFolder/')) {
      return alreadyStored;
    }

    await iconsDirectory.create(recursive: true);
    final ext = _extension(resolved);
    final name = '${DateTime.now().microsecondsSinceEpoch}$ext';
    final dest = File('${iconsDirectory.path}/$name');
    await _copyAtomic(source, dest);
    return '$iconsFolder/$name';
  }

  /// Absolute path for [stored], accepting both relative paths and older
  /// absolute paths left behind when the iOS container UUID changes.
  String resolveIconPath(String stored) {
    if (stored.isEmpty) return stored;
    if (!_isAbsolute(stored)) {
      return _join(directory.path, stored);
    }
    if (File(stored).existsSync()) return stored;
    final name = _fileName(stored);
    for (final folder in [iconsFolder, legacyIconsFolder]) {
      final candidate = File(_join(directory.path, '$folder/$name'));
      if (candidate.existsSync()) return candidate.path;
    }
    return stored;
  }

  static String resolveStoredPath(String stored) {
    final directory = activeDirectory;
    if (directory == null) return stored;
    return SubscriptionStorage(directory).resolveIconPath(stored);
  }

  String? storedIconPath(String? path) {
    if (path == null || path.isEmpty) return path;
    final present = _relativeIfPresent(path);
    if (present != null) return present;
    final resolved = resolveIconPath(path);
    return _relativeInsideStore(resolved) ?? path;
  }

  String? _relativeIfPresent(String path) {
    final normalized = path.replaceAll('\\', '/');
    if (normalized.startsWith('$iconsFolder/')) {
      final file = File(_join(directory.path, normalized));
      if (file.existsSync()) return normalized;
    }
    return null;
  }

  String? _relativeInsideStore(String absolute) {
    final root = directory.path.endsWith(Platform.pathSeparator)
        ? directory.path
        : '${directory.path}${Platform.pathSeparator}';
    if (!absolute.startsWith(root) && absolute != directory.path) return null;
    final relative = absolute.substring(root.length).replaceAll('\\', '/');
    if (relative.isEmpty) return null;
    return relative;
  }

  Future<void> _copyAtomic(File source, File dest) async {
    await dest.parent.create(recursive: true);
    final tmp = File(
      '${dest.path}.${DateTime.now().microsecondsSinceEpoch}.tmp',
    );
    await source.copy(tmp.path);
    await _replace(tmp, dest);
  }

  Future<void> _writeAtomic(File target, String contents) async {
    await target.parent.create(recursive: true);
    final tmp = File('${target.path}.tmp');
    await tmp.writeAsString(contents, flush: true);
    await _replace(tmp, target);
  }

  void _writeAtomicSync(File target, String contents) {
    target.parent.createSync(recursive: true);
    final tmp = File('${target.path}.tmp');
    tmp.writeAsStringSync(contents, flush: true);
    _replaceSync(tmp, target);
  }

  Future<void> _replace(File tmp, File target) async {
    try {
      await tmp.rename(target.path);
    } on FileSystemException {
      if (await target.exists()) await target.delete();
      await tmp.rename(target.path);
    }
  }

  void _replaceSync(File tmp, File target) {
    try {
      tmp.renameSync(target.path);
    } on FileSystemException {
      if (target.existsSync()) target.deleteSync();
      tmp.renameSync(target.path);
    }
  }

  static bool _isAbsolute(String path) {
    if (path.startsWith('/')) return true;
    return path.length > 2 && path[1] == ':';
  }

  static String _fileName(String path) {
    final normalized = path.replaceAll('\\', '/');
    final slash = normalized.lastIndexOf('/');
    return slash == -1 ? normalized : normalized.substring(slash + 1);
  }

  static String _extension(String path) {
    final name = _fileName(path);
    final dot = name.lastIndexOf('.');
    if (dot <= 0) return '.png';
    return name.substring(dot);
  }

  static String _join(String root, String relative) {
    final parts = relative.replaceAll('\\', '/').split('/');
    return ([
      root,
      ...parts.where((part) => part.isNotEmpty),
    ]).join(Platform.pathSeparator);
  }
}

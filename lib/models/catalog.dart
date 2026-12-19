import 'package:flutter/painting.dart';
import 'subscription.dart';

class ServiceInfo {
  final String id;
  final String name;
  final String rowIcon;
  final String heroIcon;
  final BoxFit rowFit;
  final List<String> aliases;

  const ServiceInfo({
    required this.id,
    required this.name,
    required this.rowIcon,
    required this.heroIcon,
    this.rowFit = BoxFit.contain,
    this.aliases = const [],
  });

  bool matchesQuery(String query) {
    final needle = query.trim().toLowerCase();
    if (needle.isEmpty) return true;
    if (name.toLowerCase().contains(needle)) return true;
    for (final alias in aliases) {
      if (alias.toLowerCase().contains(needle)) return true;
    }
    return false;
  }
}

const netflix = ServiceInfo(
  id: 'netflix',
  name: 'Netflix',
  rowIcon: 'assets/services/netflix.png',
  heroIcon: 'assets/services/netflix_popular.jpg',
);

const prime = ServiceInfo(
  id: 'prime',
  name: 'Amazon Prime Video',
  rowIcon: 'assets/services/prime.png',
  heroIcon: 'assets/services/prime_popular.jpg',
  aliases: ['Prime', 'Amazon Prime', 'Amazon'],
);

const figma = ServiceInfo(
  id: 'figma',
  name: 'Figma',
  rowIcon: 'assets/services/figma.png',
  heroIcon: 'assets/services/figma_popular.png',
);

const xService = ServiceInfo(
  id: 'x',
  name: 'X',
  rowIcon: 'assets/services/x_popular.jpg',
  heroIcon: 'assets/services/x_popular.jpg',
  aliases: ['Twitter'],
);

const addCustom = ServiceInfo(
  id: 'add-custom',
  name: 'Add Custom',
  rowIcon: 'assets/services/add_custom.png',
  heroIcon: 'assets/services/add_custom.png',
  rowFit: BoxFit.cover,
);

const chatgpt = ServiceInfo(
  id: 'chatgpt',
  name: 'ChatGPT',
  rowIcon: 'assets/services/chatgpt.png',
  heroIcon: 'assets/services/chatgpt.png',
);

const chowdeck = ServiceInfo(
  id: 'chowdeck',
  name: 'Chowdeck',
  rowIcon: 'assets/services/chowdeck.png',
  heroIcon: 'assets/services/chowdeck.png',
);

const claude = ServiceInfo(
  id: 'claude',
  name: 'Claude',
  rowIcon: 'assets/services/claude.png',
  heroIcon: 'assets/services/claude.png',
);

const duolingo = ServiceInfo(
  id: 'duolingo',
  name: 'Duolingo',
  rowIcon: 'assets/services/duolingo.png',
  heroIcon: 'assets/services/duolingo.png',
);

const icloud = ServiceInfo(
  id: 'icloud',
  name: 'iCloud',
  rowIcon: 'assets/services/icloud.png',
  heroIcon: 'assets/services/icloud.png',
);

const spotify = ServiceInfo(
  id: 'spotify',
  name: 'Spotify',
  rowIcon: 'assets/services/spotify.png',
  heroIcon: 'assets/services/spotify.png',
);

const youtube = ServiceInfo(
  id: 'youtube',
  name: 'YouTube Premium',
  rowIcon: 'assets/services/youtube.png',
  heroIcon: 'assets/services/youtube.png',
  aliases: ['YouTube', 'Youtube'],
);

const nextflix = ServiceInfo(
  id: 'nextflix',
  name: 'Nextflix',
  rowIcon: 'assets/services/netflix.png',
  heroIcon: 'assets/services/netflix_popular.jpg',
);

const popularServices = [netflix, prime, figma, xService];

const allServices = [
  addCustom,
  netflix,
  prime,
  xService,
  chatgpt,
  chowdeck,
  claude,
  duolingo,
  figma,
  icloud,
  nextflix,
  spotify,
  youtube,
];

ServiceInfo serviceForSubscription(Subscription item) {
  for (final service in allServices) {
    if (service.id == 'add-custom' || service.id == 'nextflix') continue;
    if (service.name == item.name) return service;
  }
  return ServiceInfo(
    id: item.name,
    name: item.name,
    rowIcon: item.iconAsset,
    heroIcon: item.iconAsset,
    rowFit: item.iconFit,
  );
}

List<Subscription> designedSubscriptions() {
  return [
    Subscription(
      id: 'spotify',
      name: spotify.name,
      price: 10.99,
      currencyCode: defaultCurrency,
      cycle: defaultCycle,
      billingDate: DateTime(2026, 8, 24),
      startDate: DateTime(2026, 8, 19),
      iconAsset: spotify.rowIcon,
      category: 'Music',
      timesPaid: 1,
    ),
    Subscription(
      id: 'duolingo',
      name: duolingo.name,
      price: 9.99,
      currencyCode: defaultCurrency,
      cycle: defaultCycle,
      billingDate: DateTime(2026, 8, 15),
      startDate: DateTime(2026, 8, 15),
      iconAsset: duolingo.rowIcon,
      category: 'Education',
      timesPaid: 1,
    ),
    Subscription(
      id: 'netflix',
      name: netflix.name,
      price: 9.99,
      currencyCode: defaultCurrency,
      cycle: defaultCycle,
      billingDate: DateTime(2026, 8, 15),
      startDate: DateTime(2026, 3, 15),
      iconAsset: netflix.rowIcon,
      category: 'Entertainment',
      timesPaid: 6,
    ),
    Subscription(
      id: 'chowdeck',
      name: chowdeck.name,
      price: 2.48,
      currencyCode: defaultCurrency,
      cycle: defaultCycle,
      billingDate: DateTime(2026, 8, 9),
      startDate: DateTime(2026, 8, 9),
      iconAsset: chowdeck.rowIcon,
      category: 'Shopping',
      timesPaid: 1,
    ),
    Subscription(
      id: 'youtube',
      name: youtube.name,
      price: 199.99,
      currencyCode: defaultCurrency,
      cycle: 'Yearly',
      billingDate: DateTime(2026, 8, 2),
      startDate: DateTime(2026, 8, 2),
      iconAsset: youtube.rowIcon,
      category: 'Entertainment',
      timesPaid: 1,
    ),
  ];
}

List<HistoryEntry> designedHistory() {
  final items = designedSubscriptions();
  return [
    HistoryEntry.fromSubscription(
      items[0],
      id: 'history-spotify',
      date: DateTime(2026, 8, 19),
    ),
    HistoryEntry.fromSubscription(
      items[2],
      id: 'history-netflix',
      date: DateTime(2026, 8, 15),
    ),
    HistoryEntry.fromSubscription(
      items[1],
      id: 'history-duolingo',
      date: DateTime(2026, 8, 15),
    ),
    HistoryEntry.fromSubscription(
      items[3],
      id: 'history-chowdeck',
      date: DateTime(2026, 8, 9),
    ),
    HistoryEntry.fromSubscription(
      items[4],
      id: 'history-youtube',
      date: DateTime(2026, 8, 2),
    ),
  ];
}

const currencyOptions = [
  'USD',
  'EUR',
  'GBP',
  'NGN',
  'JPY',
  'CAD',
  'AUD',
  'CNY',
  'INR',
  'CHF',
];

const categoryOptions = [
  'Entertainment',
  'Music',
  'Productivity',
  'Utilities',
  'Education',
  'Health',
  'Finance',
  'News',
  'Shopping',
  'Other',
];

const cycleOptions = ['Weekly', 'Monthly', 'Quarterly', 'Yearly'];

const defaultCurrency = 'USD';

const defaultCycle = 'Monthly';

const reminderLabel = '1 day before';

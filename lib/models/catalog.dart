import 'package:flutter/painting.dart';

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
];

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

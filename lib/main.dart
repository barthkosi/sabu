import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'pages/splash_page.dart';
import 'state/subscription_scope.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  final store = SubscriptionStore();
  await store.attachDisk();
  runApp(MainApp(store: store));
}

class MainApp extends StatelessWidget {
  final SubscriptionStore store;

  const MainApp({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    return SubscriptionScope(
      store: store,
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.system,
        home: const SplashPage(),
      ),
    );
  }
}

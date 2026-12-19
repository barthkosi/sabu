import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'models/catalog.dart';
import 'pages/splash_page.dart';
import 'state/subscription_scope.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  runApp(const MainApp());
}

class MainApp extends StatefulWidget {
  const MainApp({super.key});

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<MainApp> {
  final _store = SubscriptionStore()..replaceAll(designedSubscriptions());

  @override
  Widget build(BuildContext context) {
    return SubscriptionScope(
      store: _store,
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.system,
        home: const SplashPage(),
      ),
    );
  }
}

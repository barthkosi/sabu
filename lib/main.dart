import 'package:flutter/material.dart';
import 'theme/app_theme.dart';
import 'theme/app_typography.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      home: const TypographyPreviewScreen(),
    );
  }
}

class TypographyPreviewScreen extends StatelessWidget {
  const TypographyPreviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final type = context.typography;

    return Scaffold(
      appBar: AppBar(
        title: Text('Typography System', style: type.h3),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24.0),
          children: [
            Text('Display', style: type.display),
            const SizedBox(height: 16),
            Text('Heading 1', style: type.h1),
            const SizedBox(height: 12),
            Text('Heading 2', style: type.h2),
            const SizedBox(height: 12),
            Text('Heading 3', style: type.h3),
            const SizedBox(height: 12),
            Text('Heading 4', style: type.h4),
            const Divider(height: 32),
            Text('Body Large Medium', style: type.bodyLgMedium),
            const SizedBox(height: 8),
            Text('Body Large Regular', style: type.bodyL),
            const SizedBox(height: 8),
            Text('Body Medium Medium', style: type.bodyMdMedium),
            const SizedBox(height: 8),
            Text('Body Medium Regular', style: type.bodyMd),
            const SizedBox(height: 8),
            Text('Body Small Medium', style: type.bodySmMedium),
            const SizedBox(height: 8),
            Text('Body Small Regular', style: type.bodyS),
            const Divider(height: 32),
            Text('Label Large', style: type.labelLg),
            const SizedBox(height: 8),
            Text('Label Medium', style: type.labelMd),
            const SizedBox(height: 8),
            Text('Label Small', style: type.labelSm),
          ],
        ),
      ),
    );
  }
}

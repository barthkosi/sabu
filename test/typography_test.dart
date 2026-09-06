import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_app/theme/app_theme.dart';
import 'package:flutter_app/theme/app_typography.dart';

void main() {
  testWidgets('AppTypography integrates with ThemeData and BuildContext', (tester) async {
    late AppTypography resolvedTypography;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Builder(
          builder: (context) {
            resolvedTypography = context.typography;
            return Scaffold(
              body: Text('Test', style: resolvedTypography.h1),
            );
          },
        ),
      ),
    );

    expect(resolvedTypography.h1.fontSize, 32);
    expect(resolvedTypography.h1.fontWeight, FontWeight.w500);
    expect(resolvedTypography.display.fontSize, 64);
    expect(resolvedTypography.bodyMd.fontSize, 14);
    expect(resolvedTypography.labelSm.fontSize, 12);
    expect(find.text('Test'), findsOneWidget);
  });
}

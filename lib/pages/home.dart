import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../widgets/icon_button_base.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final type = context.typography;
    final colors = context.colors;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: colors.bgPrimary,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Custom app bar
            Container(
              color: colors.bgPrimary,
              padding: const EdgeInsets.only(top: 4, left: 16, right: 16, bottom: 4),
              child: SafeArea(
                bottom: false,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Home', style: type.h1),
                    Row(
                      spacing: 8,
                      children: [
                        IconButtonBase(
                          onTap: () {},
                          svgAsset: 'assets/icons/settings.svg',
                          backgroundColor: colors.bgSecondary,
                          iconColor: colors.contentPrimary,
                        ),
                        IconButtonBase(
                          onTap: () {},
                          svgAsset: 'assets/icons/settings.svg',
                          backgroundColor: colors.bgSecondary,
                          iconColor: colors.contentPrimary,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Scrollable content
            Expanded(
              child: SafeArea(
                top: false, // top inset already handled by the bar above
                child: ListView(
                  padding: const EdgeInsets.all(16.0),
                  children: [
                    Text('Colour Tokens', style: type.h2),
                    const SizedBox(height: 16),
                    _ColorRow(label: 'bg-primary (#141414)', color: colors.bgPrimary),
                    _ColorRow(label: 'bg-secondary (#1D1D1D)', color: colors.bgSecondary),
                    _ColorRow(label: 'bg-tertiary (#FFFFFF 4%)', color: colors.bgTertiary),
                    _ColorRow(label: 'bg-inverse (#FFFFFF)', color: colors.bgInverse),
                    const SizedBox(height: 12),
                    _ColorRow(label: 'content-primary (#FFFFFF 100%)', color: colors.contentPrimary),
                    _ColorRow(label: 'content-secondary (#FFFFFF 80%)', color: colors.contentSecondary),
                    _ColorRow(label: 'content-tertiary (#FFFFFF 50%)', color: colors.contentTertiary),
                    _ColorRow(label: 'content-inverse (#141414 100%)', color: colors.contentInverse),
                    const Divider(height: 40),
                    Text('Headings (Default contentPrimary)', style: type.h2),
                    const SizedBox(height: 16),
                    Text('Display', style: type.display),
                    const SizedBox(height: 12),
                    Text('Heading 1', style: type.h1),
                    const SizedBox(height: 12),
                    Text('Heading 2', style: type.h2),
                    const SizedBox(height: 12),
                    Text('Heading 3', style: type.h3),
                    const SizedBox(height: 12),
                    Text('Heading 4', style: type.h4),
                    const Divider(height: 40),
                    Text('Body Typography (Default contentSecondary)', style: type.h2),
                    const SizedBox(height: 16),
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
                    const SizedBox(height: 12),
                    Text(
                      'Body Medium with Override to contentPrimary',
                      style: type.bodyMd.copyWith(color: colors.contentPrimary),
                    ),
                    const Divider(height: 40),
                    Text('Labels (Default contentTertiary)', style: type.h2),
                    const SizedBox(height: 16),
                    Text('Label Large', style: type.labelLg),
                    const SizedBox(height: 8),
                    Text('Label Medium', style: type.labelMd),
                    const SizedBox(height: 8),
                    Text('Label Small', style: type.labelSm),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ColorRow extends StatelessWidget {
  final String label;
  final Color color;

  const _ColorRow({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    final type = context.typography;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: color,
              border: Border.all(color: Colors.white24, width: 1),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(label, style: type.bodyMd),
          ),
        ],
      ),
    );
  }
}

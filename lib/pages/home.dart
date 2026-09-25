import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../widgets/icon_button_base.dart';
import '../widgets/app_button.dart';
import 'package:flutter_svg/flutter_svg.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final type = context.typography;
    final colors = context.colors;
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemStatusBarContrastEnforced: false,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarDividerColor: Colors.transparent,
        systemNavigationBarIconBrightness: Brightness.light,
        systemNavigationBarContrastEnforced: false,
      ),
      child: Scaffold(
        backgroundColor: colors.bgPrimary,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Custom app bar
            Container(
              color: colors.bgPrimary,
              padding: const EdgeInsets.only(top: 12, left: 16, right: 16, bottom: 8),
              child: SafeArea(
                bottom: false,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Sabu', style: type.h1),
                    Row(
                      spacing: 8,
                      children: [
                        IconButtonBase(
                          onTap: () {},
                          svgAsset: 'assets/icons/history.svg',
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
              child: SingleChildScrollView(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + bottomInset),
                  child: Column(
                    spacing: 20,
                    children: [
                      // Page content goes here
                      Container(
                        padding: const EdgeInsets.only(top: 12, bottom: 32),
                        width: double.infinity,   
                        alignment: Alignment.center,                     
                        child: Column(
                          spacing: 8,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                              decoration: BoxDecoration(
                                color: colors.bgSecondary,
                                borderRadius: BorderRadius.circular(99),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                spacing: 4,
                                children: [
                                    Text('Due this Week', style: type.labelMd.copyWith(color: colors.contentPrimary)),
                                    SvgPicture.asset(
                                     'assets/icons/chevron-down.svg', // Path to your SVG asset
                                      width: 20,
                                      height: 20,
                                      colorFilter: ColorFilter.mode(colors.contentPrimary, BlendMode.srcIn),
                                        ),                                  
                                 ]
                              ),
                            ),
                            Text('\$223.45', style: type.display.copyWith(letterSpacing: -5.0)),
                            
                          ],
                        )
                      ),
                      SizedBox(
                        width: double.infinity,
                        child: Column(
                          spacing: 16,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              child: Row(
                                spacing: 4,
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text('Subscriptions - 5', style: type.labelLg.copyWith(color: colors.contentPrimary)),
                                  Text('Sort', style: type.labelSm.copyWith(color: colors.contentPrimary)),
                                ],
                              ),
                            ),
                            Column(
                              spacing: 8,
                              children: [
                                Text('Subscriptions - 5', style: type.labelLg.copyWith(color: colors.contentPrimary)),
                                Text('Subscriptions - 5', style: type.labelLg.copyWith(color: colors.contentPrimary)),
                                Text('Subscriptions - 5', style: type.labelLg.copyWith(color: colors.contentPrimary)),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Column(
                        spacing: 12,
                        children: [
                          AppButton(
                            label: 'Primary',
                            variant: AppButtonVariant.primary,
                            width: AppButtonWidth.fill,
                            onTap: () {},
                          ),
                          AppButton(
                            label: 'Secondary',
                            variant: AppButtonVariant.secondary,
                            width: AppButtonWidth.fill,
                            onTap: () {},
                          ),
                          AppButton(
                            label: 'Destructive',
                            variant: AppButtonVariant.destructive,
                            width: AppButtonWidth.fill,
                            onTap: () {},
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}


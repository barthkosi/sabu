import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../models/catalog.dart';
import '../models/subscription.dart';
import '../services/gallery_image.dart';
import '../state/subscription_scope.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../theme/system_overlay.dart';
import '../widgets/add_service_sheet.dart';
import '../widgets/app_button.dart';
import '../widgets/icon_button_base.dart';
import '../widgets/sheet_chrome.dart';
import '../widgets/subscription_form_sheet.dart';

class HomePage extends StatefulWidget {
  final bool openAddSheet;
  final bool expandAddSheet;
  final ServiceInfo? openService;
  final FormSeed seed;
  final Future<String?> Function() pickImage;

  const HomePage({
    super.key,
    this.openAddSheet = false,
    this.expandAddSheet = false,
    this.openService,
    this.seed = const FormSeed(),
    this.pickImage = pickGalleryImage,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late bool _addOpen;
  ServiceInfo? _service;
  String? _imagePath;

  @override
  void initState() {
    super.initState();
    _service = widget.openService;
    _addOpen = widget.openAddSheet && widget.openService == null;
  }

  void _openAdd() {
    setState(() {
      _service = null;
      _imagePath = null;
      _addOpen = true;
    });
  }

  void _closeAdd() {
    setState(() => _addOpen = false);
  }

  void _openService(ServiceInfo service, {String? imagePath}) {
    setState(() {
      _service = service;
      _imagePath = imagePath;
      _addOpen = false;
    });
  }

  void _closeForm() {
    setState(() {
      _service = null;
      _imagePath = null;
      _addOpen = true;
    });
  }

  void _save(Subscription subscription) {
    SubscriptionScope.of(context).add(subscription);
    setState(() {
      _service = null;
      _addOpen = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.typography;
    final store = SubscriptionScope.of(context);
    final subscriptions = store.items;
    final countLabel = subscriptions.isEmpty
        ? 'Subscriptions'
        : 'Subscriptions - ${subscriptions.length}';

    return PopScope(
      canPop: !_addOpen && _service == null,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        setState(() {
          if (_service != null) {
            _service = null;
            _addOpen = true;
          } else {
            _addOpen = false;
          }
        });
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: systemOverlay,
        child: Scaffold(
          backgroundColor: colors.bgPrimary,
          resizeToAvoidBottomInset: false,
          body: Stack(
            children: [
              Opacity(
                opacity: _addOpen || _service != null ? 0.5 : 1,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ColoredBox(
                      color: colors.bgPrimary,
                      child: SafeArea(
                        bottom: false,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                          child: Row(
                            spacing: 8,
                            children: [
                              ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: 240,
                                ),
                                child: Text(
                                  'Sabu',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: type.h1,
                                ),
                              ),
                              Expanded(
                                child: Row(
                                  spacing: 8,
                                  mainAxisAlignment: MainAxisAlignment.end,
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
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(16, 20, 16, 120),
                        child: Column(
                          spacing: 20,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(
                                top: 12,
                                bottom: 32,
                              ),
                              child: Column(
                                spacing: 8,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: colors.bgSecondary,
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      spacing: 4,
                                      children: [
                                        Text(
                                          'Due This Week',
                                          style: type.labelMd.copyWith(
                                            color: colors.contentPrimary,
                                          ),
                                        ),
                                        SvgPicture.asset(
                                          'assets/icons/chevron-down.svg',
                                          width: 20,
                                          height: 20,
                                          colorFilter: ColorFilter.mode(
                                            colors.contentPrimary,
                                            BlendMode.srcIn,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    formatDue(subscriptions),
                                    textAlign: TextAlign.center,
                                    style: type.display.copyWith(
                                      height: 76.8 / 64,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              spacing: 16,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.only(
                                    left: 8,
                                    right: 12,
                                  ),
                                  child: Row(
                                    spacing: 8,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          countLabel,
                                          style: type.labelLg.copyWith(
                                            color: colors.contentPrimary,
                                          ),
                                        ),
                                      ),
                                      Row(
                                        spacing: 2,
                                        children: [
                                          SvgPicture.asset(
                                            'assets/icons/sort.svg',
                                            width: 16,
                                            height: 16,
                                            colorFilter: ColorFilter.mode(
                                              colors.contentPrimary,
                                              BlendMode.srcIn,
                                            ),
                                          ),
                                          Text(
                                            'Sort',
                                            style: type.labelSm.copyWith(
                                              color: colors.contentPrimary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                if (subscriptions.isEmpty)
                                  SizedBox(
                                    height: 240,
                                    width: double.infinity,
                                    child: Center(
                                      child: Text(
                                        'No Subscriptions',
                                        textAlign: TextAlign.center,
                                        style: type.labelMd.copyWith(
                                          color: colors.contentPrimary
                                              .withValues(alpha: 0.8),
                                        ),
                                      ),
                                    ),
                                  )
                                else
                                  Column(
                                    spacing: 8,
                                    children: [
                                      for (final item in subscriptions)
                                        ServiceRow(
                                          name: item.name,
                                          iconAsset: item.iconAsset,
                                          iconFile: item.iconFile,
                                          iconFit: item.iconFit,
                                          date: item.billingDate == null
                                              ? null
                                              : formatListDate(
                                                  item.billingDate!,
                                                ),
                                          price: formatMoney(
                                            item.price,
                                            item.currencyCode,
                                          ),
                                          cycle: item.cycle,
                                        ),
                                    ],
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (!_addOpen && _service == null)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: _AddButton(onTap: _openAdd),
                ),
              if (_addOpen)
                AddServiceSheet(
                  initialExpanded: widget.expandAddSheet,
                  onSelect: _openService,
                  onDismiss: _closeAdd,
                  pickImage: widget.pickImage,
                ),
              if (_service != null)
                SubscriptionFormSheet(
                  service: _service!,
                  imagePath: _imagePath,
                  seed: widget.seed,
                  onBack: _closeForm,
                  onContinue: _save,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AddButton extends StatelessWidget {
  final VoidCallback onTap;

  const _AddButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final bottom = MediaQuery.viewPaddingOf(context).bottom + 2;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [colors.bgPrimary.withValues(alpha: 0), colors.bgPrimary],
        ),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(16, 20, 16, bottom),
        child: Align(
          alignment: Alignment.topCenter,
          child: AppButton(
            key: const Key('add-fab'),
            label: '',
            showLabel: false,
            icon: SvgPicture.asset(
              'assets/icons/plus-lg.svg',
              width: 24,
              height: 24,
              colorFilter: ColorFilter.mode(
                colors.contentInverse,
                BlendMode.srcIn,
              ),
            ),
            onTap: onTap,
          ),
        ),
      ),
    );
  }
}

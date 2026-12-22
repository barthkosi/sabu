import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../models/catalog.dart';
import '../models/subscription.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../services/gallery_image.dart';
import 'app_button.dart';
import 'sheet_chrome.dart';
import 'stored_icon_image.dart';

class FormSeed {
  final String price;
  final String? category;
  final DateTime? startDate;
  final bool freeTrial;
  final DateTime? trialStart;
  final DateTime? trialEnd;
  final bool reminder;
  final String? currency;
  final String? cycle;
  final int timesPaid;

  const FormSeed({
    this.price = '',
    this.category,
    this.startDate,
    this.freeTrial = false,
    this.trialStart,
    this.trialEnd,
    this.reminder = false,
    this.currency,
    this.cycle,
    this.timesPaid = 0,
  });
}

FormSeed seedFromSubscription(Subscription item) {
  return FormSeed(
    price: item.price.toStringAsFixed(2),
    category: item.category,
    startDate: item.startedOn,
    freeTrial: item.freeTrial,
    trialStart: item.trialStart,
    trialEnd: item.trialEnd,
    reminder: item.reminders.isNotEmpty,
    currency: item.currencyCode,
    cycle: item.cycle,
    timesPaid: item.timesPaid,
  );
}

class SubscriptionFormSheet extends StatefulWidget {
  final ServiceInfo service;
  final String? imagePath;
  final String? initialName;
  final FormSeed seed;
  final VoidCallback onBack;
  final ValueChanged<Subscription> onContinue;
  final String submitLabel;
  final PickImage? pickImage;

  const SubscriptionFormSheet({
    super.key,
    required this.service,
    required this.onBack,
    required this.onContinue,
    this.imagePath,
    this.initialName,
    this.seed = const FormSeed(),
    this.submitLabel = 'Continue',
    this.pickImage,
  });

  @override
  State<SubscriptionFormSheet> createState() => _SubscriptionFormSheetState();
}

class _SubscriptionFormSheetState extends State<SubscriptionFormSheet> {
  late final TextEditingController _price;
  late final TextEditingController _name;
  late String? _imagePath;
  var _editingName = false;
  late String _currency;
  late String? _category;
  late String _cycle;
  late DateTime? _startDate;
  late bool _freeTrial;
  late DateTime? _trialStart;
  late DateTime? _trialEnd;
  late bool _reminder;

  @override
  void initState() {
    super.initState();
    final seed = widget.seed;
    _price = TextEditingController(text: seed.price);
    final initialName = widget.initialName?.trim();
    _name = TextEditingController(
      text:
          widget.service.id == addCustom.id &&
              initialName != null &&
              initialName.isNotEmpty
          ? initialName
          : widget.service.name,
    );
    _imagePath = widget.imagePath;
    _currency = seed.currency ?? defaultCurrency;
    _category = seed.category;
    _cycle = seed.cycle ?? defaultCycle;
    _startDate = seed.startDate;
    _freeTrial = seed.freeTrial;
    _trialStart = seed.trialStart;
    _trialEnd = seed.trialEnd;
    _reminder = seed.reminder;
  }

  @override
  void dispose() {
    _price.dispose();
    _name.dispose();
    super.dispose();
  }

  bool get _custom => widget.service.id == addCustom.id;

  Future<void> _pickCustomImage() async {
    final pick = widget.pickImage;
    if (pick == null) return;
    final path = await pick(context);
    if (!mounted || path == null) return;
    setState(() => _imagePath = path);
  }

  Future<String?> _pick(
    BuildContext fieldContext,
    List<String> options,
    String? current,
  ) {
    FocusManager.instance.primaryFocus?.unfocus();
    final colors = context.colors;
    final type = context.typography;
    final box = fieldContext.findRenderObject()! as RenderBox;
    final overlay =
        Navigator.of(context).overlay!.context.findRenderObject()! as RenderBox;
    final origin = box.localToGlobal(Offset.zero, ancestor: overlay);
    final selected = showMenu<String>(
      context: context,
      color: colors.bgSecondary,
      surfaceTintColor: Colors.transparent,
      position: RelativeRect.fromRect(
        origin & box.size,
        Offset.zero & overlay.size,
      ),
      items: [
        for (final option in options)
          PopupMenuItem<String>(
            value: option,
            child: Text(
              option,
              style: type.labelSm.copyWith(
                color: option == current
                    ? colors.contentPrimary
                    : colors.contentTertiary,
              ),
            ),
          ),
      ],
    );
    return selected;
  }

  Future<DateTime?> _pickDate(DateTime? current) {
    FocusManager.instance.primaryFocus?.unfocus();
    final now = DateTime.now();
    return showDatePicker(
      context: context,
      initialDate: current ?? DateTime(now.year, now.month, now.day),
      firstDate: DateTime(2020),
      lastDate: DateTime(2035, 12, 31),
    );
  }

  void _submit() {
    final price = double.tryParse(_price.text.trim()) ?? 0;
    final customName = _name.text.trim();
    widget.onContinue(
      Subscription(
        name: _custom && customName.isNotEmpty
            ? customName
            : widget.service.name,
        price: price,
        currencyCode: _currency,
        cycle: _cycle,
        billingDate: _startDate,
        startDate: _startDate,
        iconAsset: widget.service.rowIcon,
        iconFile: _imagePath,
        iconFit: widget.service.rowFit,
        category: _category,
        freeTrial: _freeTrial,
        trialStart: _freeTrial ? _trialStart : null,
        trialEnd: _freeTrial ? _trialEnd : null,
        reminders: _reminder ? const [reminderLabel] : const [],
        timesPaid: widget.seed.timesPaid,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.typography;

    return _FormBody(
      service: widget.service,
      imagePath: _imagePath,
      title: _custom ? _name.text : widget.service.name,
      name: _custom ? _name : null,
      editingName: _custom && _editingName,
      onTitleTap: _custom ? () => setState(() => _editingName = true) : null,
      onIconTap: _custom && widget.pickImage != null ? _pickCustomImage : null,
      price: _price,
      currency: _currency,
      category: _category,
      cycle: _cycle,
      startDate: _startDate,
      freeTrial: _freeTrial,
      trialStart: _trialStart,
      trialEnd: _trialEnd,
      reminder: _reminder,
      onCurrency: (fieldContext) async {
        final value = await _pick(fieldContext, currencyOptions, _currency);
        if (value != null) {
          setState(() => _currency = value);
        }
      },
      onCategory: (fieldContext) async {
        final value = await _pick(fieldContext, categoryOptions, _category);
        if (value != null) {
          setState(() => _category = value);
        }
      },
      onCycle: (fieldContext) async {
        final value = await _pick(fieldContext, cycleOptions, _cycle);
        if (value != null) {
          setState(() => _cycle = value);
        }
      },
      onStartDate: () async {
        final value = await _pickDate(_startDate);
        if (value != null) {
          setState(() => _startDate = value);
        }
      },
      onTrialChanged: (value) {
        setState(() => _freeTrial = value);
      },
      onTrialStart: () async {
        final value = await _pickDate(_trialStart);
        if (value != null) {
          setState(() => _trialStart = value);
        }
      },
      onTrialEnd: () async {
        final value = await _pickDate(_trialEnd);
        if (value != null) {
          setState(() => _trialEnd = value);
        }
      },
      onAddReminder: () {
        setState(() => _reminder = true);
      },
      onRemoveReminder: () {
        setState(() => _reminder = false);
      },
      onBack: widget.onBack,
      onContinue: _submit,
      submitLabel: widget.submitLabel,
      titleStyle: type.h2,
      labelStyle: type.labelMd.copyWith(color: colors.contentPrimary),
      placeholderStyle: type.labelSm,
      valueStyle: type.labelSm.copyWith(color: colors.contentPrimary),
    );
  }
}

class _FormBody extends StatelessWidget {
  final ServiceInfo service;
  final String? imagePath;
  final String title;
  final TextEditingController? name;
  final bool editingName;
  final VoidCallback? onTitleTap;
  final VoidCallback? onIconTap;
  final TextEditingController price;
  final String currency;
  final String? category;
  final String cycle;
  final DateTime? startDate;
  final bool freeTrial;
  final DateTime? trialStart;
  final DateTime? trialEnd;
  final bool reminder;
  final Future<void> Function(BuildContext context) onCurrency;
  final Future<void> Function(BuildContext context) onCategory;
  final Future<void> Function(BuildContext context) onCycle;
  final VoidCallback onStartDate;
  final ValueChanged<bool> onTrialChanged;
  final VoidCallback onTrialStart;
  final VoidCallback onTrialEnd;
  final VoidCallback onAddReminder;
  final VoidCallback onRemoveReminder;
  final VoidCallback onBack;
  final VoidCallback onContinue;
  final String submitLabel;
  final TextStyle titleStyle;
  final TextStyle labelStyle;
  final TextStyle placeholderStyle;
  final TextStyle valueStyle;

  const _FormBody({
    required this.service,
    required this.imagePath,
    required this.title,
    required this.name,
    required this.editingName,
    required this.onTitleTap,
    required this.onIconTap,
    required this.price,
    required this.currency,
    required this.category,
    required this.cycle,
    required this.startDate,
    required this.freeTrial,
    required this.trialStart,
    required this.trialEnd,
    required this.reminder,
    required this.onCurrency,
    required this.onCategory,
    required this.onCycle,
    required this.onStartDate,
    required this.onTrialChanged,
    required this.onTrialStart,
    required this.onTrialEnd,
    required this.onAddReminder,
    required this.onRemoveReminder,
    required this.onBack,
    required this.onContinue,
    required this.submitLabel,
    required this.titleStyle,
    required this.labelStyle,
    required this.placeholderStyle,
    required this.valueStyle,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Column(
      spacing: 20,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            spacing: 8,
            children: [
              GestureDetector(
                key: const Key('custom-icon'),
                onTap: onIconTap,
                child: Container(
                  width: 88,
                  height: 88,
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    color: colors.bgPrimary,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: imagePath != null
                      ? StoredIconImage(path: imagePath!)
                      : service.id == addCustom.id
                      ? Center(
                          child: SvgPicture.asset(
                            'assets/icons/plus.svg',
                            key: const Key('custom-plus'),
                            width: 32,
                            height: 32,
                            colorFilter: ColorFilter.mode(
                              colors.contentPrimary,
                              BlendMode.srcIn,
                            ),
                          ),
                        )
                      : Image.asset(service.heroIcon, fit: BoxFit.contain),
                ),
              ),
              SizedBox(
                width: double.infinity,
                child: editingName && name != null
                    ? TextField(
                        key: const Key('custom-name-field'),
                        controller: name,
                        autofocus: true,
                        textAlign: TextAlign.center,
                        style: titleStyle,
                        cursorColor: context.colors.contentPrimary,
                        decoration: const InputDecoration(
                          isCollapsed: true,
                          border: InputBorder.none,
                        ),
                      )
                    : GestureDetector(
                        key: const Key('custom-name'),
                        onTap: onTitleTap,
                        child: Text(
                          title,
                          textAlign: TextAlign.center,
                          style: titleStyle,
                        ),
                      ),
              ),
            ],
          ),
        ),
        Column(
          spacing: 16,
          children: [
            Column(
              spacing: 12,
              children: [
                Row(
                  spacing: 12,
                  children: [
                    Expanded(
                      child: FieldShell(
                        child: TextField(
                          key: const Key('price-field'),
                          controller: price,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                              RegExp(r'[0-9.]'),
                            ),
                          ],
                          style: valueStyle,
                          cursorColor: colors.contentPrimary,
                          decoration: InputDecoration(
                            isCollapsed: true,
                            border: InputBorder.none,
                            hintText: 'Price',
                            hintStyle: placeholderStyle,
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Builder(
                        builder: (fieldContext) {
                          return FieldShell(
                            key: const Key('currency-field'),
                            showChevron: true,
                            onTap: () => onCurrency(fieldContext),
                            child: Text(currency, style: valueStyle),
                          );
                        },
                      ),
                    ),
                  ],
                ),
                Builder(
                  builder: (fieldContext) {
                    return FieldShell(
                      key: const Key('category-field'),
                      showChevron: true,
                      onTap: () => onCategory(fieldContext),
                      child: Text(
                        category ?? 'Category',
                        style: category == null ? placeholderStyle : valueStyle,
                      ),
                    );
                  },
                ),
                Row(
                  spacing: 12,
                  children: [
                    Expanded(
                      child: Builder(
                        builder: (fieldContext) {
                          return FieldShell(
                            key: const Key('cycle-field'),
                            showChevron: true,
                            onTap: () => onCycle(fieldContext),
                            child: Text(cycle, style: valueStyle),
                          );
                        },
                      ),
                    ),
                    Expanded(
                      child: freeTrial
                          ? const SizedBox.shrink()
                          : FieldShell(
                              key: const Key('start-date-field'),
                              showChevron: true,
                              onTap: onStartDate,
                              child: Text(
                                startDate == null
                                    ? 'Start Date'
                                    : formatFieldDate(startDate!),
                                style: startDate == null
                                    ? placeholderStyle
                                    : valueStyle,
                              ),
                            ),
                    ),
                  ],
                ),
              ],
            ),
            Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 8, 12),
                  child: Row(
                    children: [
                      Text('Free Trial?', style: labelStyle),
                      const Spacer(),
                      TrialToggle(
                        key: const Key('trial-toggle'),
                        value: freeTrial,
                        onChanged: onTrialChanged,
                      ),
                    ],
                  ),
                ),
                if (freeTrial)
                  Row(
                    spacing: 12,
                    children: [
                      Expanded(
                        child: FieldShell(
                          key: const Key('trial-start-field'),
                          showChevron: true,
                          onTap: onTrialStart,
                          child: Text(
                            trialStart == null
                                ? 'Start Date'
                                : formatFieldDate(trialStart!),
                            style: trialStart == null
                                ? placeholderStyle
                                : valueStyle,
                          ),
                        ),
                      ),
                      Expanded(
                        child: FieldShell(
                          key: const Key('trial-end-field'),
                          showChevron: true,
                          onTap: onTrialEnd,
                          child: Text(
                            trialEnd == null
                                ? 'End Date'
                                : formatFieldDate(trialEnd!),
                            style: trialEnd == null
                                ? placeholderStyle
                                : valueStyle,
                          ),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
            Container(
              decoration: BoxDecoration(
                color: colors.bgSecondary,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: colors.bgTertiary),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      spacing: 8,
                      children: [
                        Expanded(child: Text('Reminders', style: labelStyle)),
                        GestureDetector(
                          key: const Key('reminder-add'),
                          onTap: onAddReminder,
                          child: SvgReminderIcon(
                            asset: 'assets/icons/plus.svg',
                            size: 20,
                            color: colors.contentPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (reminder)
                    Container(
                      height: 44,
                      color: colors.bgTertiary,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Row(
                        spacing: 8,
                        children: [
                          Expanded(
                            child: Text(reminderLabel, style: valueStyle),
                          ),
                          GestureDetector(
                            key: const Key('reminder-remove'),
                            onTap: onRemoveReminder,
                            child: SvgReminderIcon(
                              asset: 'assets/icons/x-circle.svg',
                              size: 16,
                              color: colors.contentPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            Row(
              spacing: 12,
              children: [
                Expanded(
                  child: AppButton(
                    key: const Key('form-back'),
                    label: 'Back',
                    variant: AppButtonVariant.secondary,
                    width: AppButtonWidth.fill,
                    onTap: onBack,
                  ),
                ),
                Expanded(
                  child: AppButton(
                    key: const Key('form-continue'),
                    label: submitLabel,
                    width: AppButtonWidth.fill,
                    onTap: onContinue,
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

class SvgReminderIcon extends StatelessWidget {
  final String asset;
  final double size;
  final Color color;

  const SvgReminderIcon({
    super.key,
    required this.asset,
    required this.size,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      asset,
      width: size,
      height: size,
      colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
    );
  }
}

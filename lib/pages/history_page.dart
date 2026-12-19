import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../models/catalog.dart';
import '../models/subscription.dart';
import '../state/subscription_scope.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../theme/system_overlay.dart';
import '../widgets/sheet_chrome.dart';
import '../widgets/subscription_detail_sheets.dart';
import '../widgets/subscription_form_sheet.dart';

class HistoryPage extends StatefulWidget {
  final DateTime Function() now;
  final String? openEntryId;
  final bool editOpen;
  final bool confirmOpen;
  final Subscription? confirmDraft;
  final String? deleteId;

  const HistoryPage({
    super.key,
    this.now = DateTime.now,
    this.openEntryId,
    this.editOpen = false,
    this.confirmOpen = false,
    this.confirmDraft,
    this.deleteId,
  });

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  String? _openId;
  String? _editingId;
  FormSeed _formSeed = const FormSeed();
  ServiceInfo? _service;
  String? _imagePath;
  Subscription? _draft;
  bool _confirming = false;
  String? _deleteId;
  var _opened = false;
  final _sheetKey = GlobalKey<AppSheetState>();

  bool get _sheetOpen =>
      _openId != null || _service != null || _confirming || _deleteId != null;

  void _closeSheet(VoidCallback afterClose) {
    final sheet = _sheetKey.currentState;
    if (sheet == null) {
      afterClose();
      return;
    }
    sheet.close(afterClose);
  }

  void _onSheetDismiss() {
    if (_confirming) {
      _backToEdit();
      return;
    }
    if (_deleteId != null) {
      _closeSheet(() => setState(() => _deleteId = null));
      return;
    }
    if (_service != null) {
      _backFromEdit();
      return;
    }
    if (_openId != null) {
      _closeSheet(() => setState(() => _openId = null));
    }
  }

  Widget? _sheetChild(SubscriptionStore store) {
    final open = _openEntry(store);
    final live = open == null
        ? null
        : store.subscriptionById(open.subscriptionId);
    final deleteItem = _deleteId == null
        ? null
        : store.subscriptionById(_deleteId!);
    if (_confirming && _draft != null && _editingId != null) {
      return ConfirmEditsSheet(
        before: store.subscriptionById(_editingId!) ?? _draft!,
        after: _draft!,
        iconAsset: serviceForSubscription(_draft!).heroIcon,
        iconFile: _draft!.iconFile,
        onBack: _backToEdit,
        onContinue: _applyEdit,
      );
    }
    if (deleteItem != null) {
      return DeleteSubscriptionSheet(
        name: deleteItem.name,
        onCancel: () => _closeSheet(() => setState(() => _deleteId = null)),
        onDelete: _applyDelete,
      );
    }
    if (_service != null) {
      return SubscriptionFormSheet(
        service: _service!,
        imagePath: _imagePath,
        seed: _formSeed,
        onBack: _backFromEdit,
        onContinue: _onFormContinue,
        submitLabel: 'Save',
      );
    }
    if (open == null) return null;
    return HistoryDetailsSheet(
      entry: live == null
          ? open
          : open.copyWith(
              name: live.name,
              price: live.price,
              currencyCode: live.currencyCode,
              cycle: live.cycle,
              startDate: live.startedOn,
              iconAsset: live.iconAsset,
              iconFile: live.iconFile,
              iconFit: live.iconFit,
              category: live.category,
              freeTrial: live.freeTrial,
              timesPaid: live.timesPaid,
              clearIconFile: live.iconFile == null,
            ),
      iconAsset: serviceForSubscription(
        live ??
            Subscription(
              name: open.name,
              price: open.price,
              currencyCode: open.currencyCode,
              cycle: open.cycle,
              billingDate: open.startDate,
              iconAsset: open.iconAsset,
              iconFit: open.iconFit,
            ),
      ).heroIcon,
      iconFile: live?.iconFile ?? open.iconFile,
      showActions: live != null,
      onDismiss: () => _closeSheet(() => setState(() => _openId = null)),
      onEdit: () => _openEdit(open),
    );
  }

  @override
  void initState() {
    super.initState();
    _openId = widget.editOpen || widget.confirmOpen || widget.deleteId != null
        ? null
        : widget.openEntryId;
    _deleteId = widget.deleteId;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final store = SubscriptionScope.of(context);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      store.syncPayments(widget.now());
    });
    if (_opened) return;
    _opened = true;
    final entry = _entryById(store, widget.openEntryId);
    if (entry == null) return;
    if (widget.confirmOpen && widget.confirmDraft != null) {
      _editingId = entry.subscriptionId;
      _draft = widget.confirmDraft;
      _confirming = true;
      _openId = null;
      return;
    }
    if (widget.editOpen) {
      final item = store.subscriptionById(entry.subscriptionId);
      if (item == null) return;
      _editingId = item.id;
      _openId = null;
      _formSeed = seedFromSubscription(item);
      _service = serviceForSubscription(item);
      _imagePath = item.iconFile;
    }
  }

  HistoryEntry? _entryById(SubscriptionStore store, String? id) {
    if (id == null) return null;
    for (final entry in store.history) {
      if (entry.id == id) return entry;
    }
    return null;
  }

  HistoryEntry? _openEntry(SubscriptionStore store) =>
      _entryById(store, _openId);

  void _openDetails(String id) {
    setState(() {
      _openId = id;
      _editingId = null;
      _service = null;
      _confirming = false;
      _deleteId = null;
      _draft = null;
    });
  }

  void _openEdit(HistoryEntry entry) {
    final item = SubscriptionScope.of(
      context,
    ).subscriptionById(entry.subscriptionId);
    if (item == null) return;
    setState(() {
      _editingId = item.id;
      _openId = null;
      _confirming = false;
      _deleteId = null;
      _formSeed = seedFromSubscription(item);
      _service = serviceForSubscription(item);
      _imagePath = item.iconFile;
    });
  }

  void _backFromEdit() {
    setState(() {
      _service = null;
      _openId = _historyIdFor(_editingId);
      _editingId = null;
      _confirming = false;
    });
  }

  String? _historyIdFor(String? subscriptionId) {
    if (subscriptionId == null) return null;
    for (final entry in SubscriptionScope.of(context).history) {
      if (entry.subscriptionId == subscriptionId) return entry.id;
    }
    return null;
  }

  void _onFormContinue(Subscription subscription) {
    final store = SubscriptionScope.of(context);
    final current = store.subscriptionById(_editingId ?? '');
    if (current == null) return;
    final drafted = subscription.copyWith(
      id: current.id,
      timesPaid: current.timesPaid,
    );
    if (editsBetween(current, drafted).isEmpty) {
      _backFromEdit();
      return;
    }
    _draft = drafted;
    _applyEdit();
  }

  void _backToEdit() {
    final draft = _draft;
    if (draft == null) {
      _backFromEdit();
      return;
    }
    setState(() {
      _confirming = false;
      _formSeed = seedFromSubscription(draft);
      _service = serviceForSubscription(draft);
      _imagePath = draft.iconFile;
    });
  }

  void _applyEdit() {
    final id = _editingId;
    final draft = _draft;
    if (id == null || draft == null) return;
    final store = SubscriptionScope.of(context);
    final index = store.indexOfId(id);
    if (index < 0) return;
    final next = List<Subscription>.of(store.items);
    next[index] = draft;
    store.replaceAll(next);
    setState(() {
      _service = null;
      _confirming = false;
      _editingId = null;
      _openId = null;
      _draft = null;
    });
  }

  void _applyDelete() {
    final id = _deleteId;
    if (id == null) return;
    final store = SubscriptionScope.of(context);
    final next = [
      for (final item in store.items)
        if (item.id != id) item,
    ];
    store.replaceAll(next);
    setState(() {
      _deleteId = null;
      _openId = null;
      _editingId = null;
      _service = null;
      _confirming = false;
      _draft = null;
    });
  }

  List<_HistoryGroup> _groups(List<HistoryEntry> entries) {
    final today = widget.now();
    final indexed = entries.asMap().entries.toList()
      ..sort((a, b) {
        final byDate = b.value.date.compareTo(a.value.date);
        return byDate != 0 ? byDate : a.key.compareTo(b.key);
      });
    final ordered = [for (final item in indexed) item.value];
    final groups = <_HistoryGroup>[];
    for (final entry in ordered) {
      if (groups.isEmpty || !sameDay(groups.last.date, entry.date)) {
        groups.add(
          _HistoryGroup(
            date: entry.date,
            label: sameDay(entry.date, today)
                ? 'Today'
                : formatListDate(entry.date),
            entries: [entry],
          ),
        );
      } else {
        groups.last.entries.add(entry);
      }
    }
    return groups;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.typography;
    final store = SubscriptionScope.of(context);
    final groups = _groups(store.history);
    final sheetChild = _sheetChild(store);

    return PopScope(
      canPop: !_sheetOpen,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (_confirming) {
          _backToEdit();
        } else if (_deleteId != null) {
          _closeSheet(() => setState(() => _deleteId = null));
        } else if (_service != null) {
          _backFromEdit();
        } else {
          _closeSheet(() => setState(() => _openId = null));
        }
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: systemOverlay,
        child: Scaffold(
          backgroundColor: colors.bgPrimary,
          resizeToAvoidBottomInset: false,
          body: Stack(
            children: [
              Opacity(
                opacity: _sheetOpen ? 0.5 : 1,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: colors.bgPrimary,
                        border: Border(
                          bottom: BorderSide(color: colors.bgTertiary),
                        ),
                      ),
                      child: SafeArea(
                        bottom: false,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                          child: Row(
                            spacing: 8,
                            children: [
                              _HistoryBackButton(
                                onTap: () => Navigator.of(context).pop(),
                              ),
                              Expanded(
                                child: Text(
                                  'History',
                                  textAlign: TextAlign.center,
                                  style: type.h4,
                                ),
                              ),
                              const SizedBox(width: 40, height: 40),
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
                            for (final group in groups)
                              Column(
                                spacing: 16,
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.only(
                                      left: 8,
                                      right: 12,
                                    ),
                                    child: Text(
                                      group.label,
                                      style: type.labelLg.copyWith(
                                        color: colors.contentPrimary,
                                      ),
                                    ),
                                  ),
                                  Column(
                                    spacing: 8,
                                    children: [
                                      for (final entry in group.entries)
                                        ServiceRow(
                                          key: Key('history-${entry.id}'),
                                          name: entry.name,
                                          iconAsset: entry.iconAsset,
                                          iconFile: entry.iconFile,
                                          iconFit: entry.iconFit,
                                          date: formatListDate(entry.date),
                                          price: formatMoney(
                                            entry.price,
                                            entry.currencyCode,
                                          ),
                                          cycle: entry.cycle,
                                          onTap: () => _openDetails(entry.id),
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
              if (sheetChild != null)
                AppSheet(
                  key: _sheetKey,
                  onDismiss: _onSheetDismiss,
                  showHandle: _deleteId == null,
                  child: sheetChild,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HistoryBackButton extends StatefulWidget {
  final VoidCallback onTap;

  const _HistoryBackButton({required this.onTap});

  @override
  State<_HistoryBackButton> createState() => _HistoryBackButtonState();
}

class _HistoryBackButtonState extends State<_HistoryBackButton> {
  var _pressed = false;

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Listener(
      onPointerDown: (_) => _setPressed(true),
      onPointerUp: (_) => _setPressed(false),
      onPointerCancel: (_) => _setPressed(false),
      child: GestureDetector(
        key: const Key('history-back'),
        onTap: widget.onTap,
        behavior: HitTestBehavior.opaque,
        child: Opacity(
          opacity: _pressed ? 0.6 : 1,
          child: SizedBox(
            width: 40,
            height: 40,
            child: Align(
              alignment: Alignment.center,
              child: Transform.translate(
                offset: const Offset(-4, 0),
                child: SvgPicture.asset(
                  'assets/icons/chevron-left.svg',
                  width: 24,
                  height: 24,
                  colorFilter: ColorFilter.mode(
                    colors.contentPrimary,
                    BlendMode.srcIn,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HistoryGroup {
  final DateTime date;
  final String label;
  final List<HistoryEntry> entries;

  _HistoryGroup({
    required this.date,
    required this.label,
    required this.entries,
  });
}

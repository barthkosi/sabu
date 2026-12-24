import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../models/catalog.dart';
import '../models/subscription.dart';
import '../pages/history_page.dart';
import '../services/gallery_image.dart';
import '../state/subscription_scope.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../theme/system_overlay.dart';
import '../widgets/add_service_sheet.dart';
import '../widgets/app_button.dart';
import '../widgets/icon_button_base.dart';
import '../widgets/native_menu_anchor.dart';
import '../widgets/sheet_chrome.dart';
import '../widgets/sort_menu.dart';
import '../widgets/subscription_detail_sheets.dart';
import '../widgets/subscription_form_sheet.dart';
import '../services/native_pickers.dart';

class HomePage extends StatefulWidget {
  final bool openAddSheet;
  final bool expandAddSheet;
  final ServiceInfo? openService;
  final FormSeed seed;
  final PickImage pickImage;
  final int? viewIndex;
  final bool editOpen;
  final bool confirmOpen;
  final Subscription? confirmDraft;
  final int? deleteIndex;
  final String? initialToast;
  final bool sortMenuOpen;
  final SubscriptionSort initialSort;
  final DuePeriod? initialDuePeriod;
  final DateTime Function() now;

  const HomePage({
    super.key,
    this.openAddSheet = false,
    this.expandAddSheet = false,
    this.openService,
    this.seed = const FormSeed(),
    this.pickImage = pickGalleryImage,
    this.viewIndex,
    this.editOpen = false,
    this.confirmOpen = false,
    this.confirmDraft,
    this.deleteIndex,
    this.initialToast,
    this.sortMenuOpen = false,
    this.initialSort = SubscriptionSort.dueDate,
    this.initialDuePeriod,
    this.now = DateTime.now,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late bool _addOpen;
  ServiceInfo? _service;
  String? _imagePath;
  String? _customName;
  int? _viewIndex;
  int? _editingIndex;
  FormSeed _formSeed = const FormSeed();
  Subscription? _draft;
  bool _confirming = false;
  int? _deleteIndex;
  String? _toast;
  List<Subscription>? _undo;
  List<HistoryEntry>? _undoHistory;
  var _opened = false;
  late bool _sortMenuOpen;
  late SubscriptionSort _sort;
  final _sortKey = GlobalKey();
  final _sheetKey = GlobalKey<AppSheetState>();
  final _addKey = GlobalKey<AddServiceSheetState>();
  Timer? _toastTimer;

  bool get _addFormOpen =>
      _addOpen && _service != null && _editingIndex == null;

  bool get _modalOpen =>
      (_service != null && !_addFormOpen) ||
      _viewIndex != null ||
      _confirming ||
      _deleteIndex != null;

  bool get _sheetOpen => _addOpen || _modalOpen;

  void _closeSheet(VoidCallback afterClose) {
    final sheet = _sheetKey.currentState;
    if (sheet == null) {
      afterClose();
      return;
    }
    sheet.close(afterClose);
  }

  void _dismissAdd() {
    final add = _addKey.currentState;
    if (add == null) {
      _closeAdd();
      return;
    }
    add.dismiss();
  }

  void _onSheetDismiss() {
    if (_confirming) {
      _backToEdit();
      return;
    }
    if (_deleteIndex != null) {
      _closeSheet(() => setState(() => _deleteIndex = null));
      return;
    }
    if (_service != null && _editingIndex != null) {
      _backFromEdit();
      return;
    }
    if (_service != null) {
      _closeSheet(_closeForm);
      return;
    }
    if (_viewIndex != null) {
      _closeSheet(() => setState(() => _viewIndex = null));
    }
  }

  Widget _sheetChild(List<Subscription> subscriptions) {
    if (_confirming &&
        _draft != null &&
        _editingIndex != null &&
        _editingIndex! < subscriptions.length) {
      return ConfirmEditsSheet(
        before: subscriptions[_editingIndex!],
        after: _draft!,
        iconAsset: serviceForSubscription(_draft!).heroIcon,
        iconFile: _draft!.iconFile,
        onBack: _backToEdit,
        onContinue: _applyEdit,
      );
    }
    if (_deleteIndex != null && _deleteIndex! < subscriptions.length) {
      return DeleteSubscriptionSheet(
        name: subscriptions[_deleteIndex!].name,
        onCancel: () => _closeSheet(() => setState(() => _deleteIndex = null)),
        onDelete: _applyDelete,
      );
    }
    if (_service != null) {
      return SubscriptionFormSheet(
        service: _service!,
        imagePath: _imagePath,
        seed: _editingIndex != null ? _formSeed : widget.seed,
        onBack: _editingIndex != null
            ? _backFromEdit
            : () => _closeSheet(_closeForm),
        onContinue: _onFormContinue,
        submitLabel: _editingIndex != null ? 'Save' : 'Continue',
        pickImage: widget.pickImage,
      );
    }
    final index = _viewIndex;
    if (index == null || index >= subscriptions.length) {
      return const SizedBox.shrink();
    }
    return SubscriptionDetailsSheet(
      subscription: subscriptions[index],
      iconAsset: serviceForSubscription(subscriptions[index]).heroIcon,
      iconFile: subscriptions[index].iconFile,
      onBack: () => _closeSheet(() => setState(() => _viewIndex = null)),
      onContinue: () => _openEdit(index),
    );
  }

  @override
  void initState() {
    super.initState();
    _service = widget.openService;
    _addOpen = widget.openAddSheet && widget.openService == null;
    _deleteIndex = widget.deleteIndex;
    _toast = widget.initialToast;
    _sortMenuOpen = widget.sortMenuOpen;
    _sort = widget.initialSort;
    if (_toast != null) _armToast();
    _viewIndex =
        widget.editOpen || widget.confirmOpen || widget.deleteIndex != null
        ? null
        : widget.viewIndex;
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
    final items = SubscriptionScope.of(context).items;
    final index = widget.viewIndex;
    if (index == null || index < 0 || index >= items.length) return;
    if (widget.confirmOpen && widget.confirmDraft != null) {
      _editingIndex = index;
      _draft = widget.confirmDraft;
      _confirming = true;
      _viewIndex = null;
      return;
    }
    if (widget.editOpen) {
      final item = items[index];
      _editingIndex = index;
      _viewIndex = null;
      _formSeed = seedFromSubscription(item);
      _service = serviceForSubscription(item);
      _imagePath = item.iconFile;
    }
  }

  void _openAdd() {
    setState(() {
      _service = null;
      _imagePath = null;
      _addOpen = true;
      _viewIndex = null;
      _editingIndex = null;
      _confirming = false;
      _deleteIndex = null;
      _draft = null;
    });
  }

  void _openDetails(int index) {
    setState(() {
      _viewIndex = index;
      _editingIndex = null;
      _service = null;
      _confirming = false;
      _deleteIndex = null;
      _addOpen = false;
      _draft = null;
    });
  }

  void _openEdit(int index) {
    final item = SubscriptionScope.of(context).items[index];
    setState(() {
      _editingIndex = index;
      _viewIndex = null;
      _confirming = false;
      _deleteIndex = null;
      _addOpen = false;
      _formSeed = seedFromSubscription(item);
      _service = serviceForSubscription(item);
      _imagePath = item.iconFile;
    });
  }

  void _openDelete(int index) {
    setState(() {
      _deleteIndex = index;
      _viewIndex = null;
      _editingIndex = null;
      _service = null;
      _confirming = false;
      _addOpen = false;
      _draft = null;
    });
  }

  void _backFromEdit() {
    setState(() {
      _service = null;
      _viewIndex = _editingIndex;
      _editingIndex = null;
      _confirming = false;
    });
  }

  void _closeAdd() {
    setState(() {
      _addOpen = false;
      _service = null;
      _imagePath = null;
      _customName = null;
    });
  }

  void _openService(
    ServiceInfo service, {
    String? imagePath,
    String? customName,
  }) {
    setState(() {
      _service = service;
      _imagePath = imagePath;
      _customName = customName;
      _addOpen = true;
    });
  }

  void _closeForm() {
    setState(() {
      _service = null;
      _imagePath = null;
      _customName = null;
      _addOpen = true;
    });
  }

  void _onFormContinue(Subscription subscription) {
    if (_editingIndex == null) {
      SubscriptionScope.of(context).add(subscription);
      setState(() {
        _service = null;
        _imagePath = null;
        _customName = null;
        _addOpen = false;
      });
      return;
    }
    final current = SubscriptionScope.of(context).items[_editingIndex!];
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
    final index = _editingIndex;
    final draft = _draft;
    if (index == null || draft == null) return;
    final store = SubscriptionScope.of(context);
    final previous = List<Subscription>.of(store.items);
    final previousHistory = List<HistoryEntry>.of(store.history);
    final next = List<Subscription>.of(store.items);
    next[index] = draft;
    store.replaceAll(next);
    setState(() {
      _service = null;
      _confirming = false;
      _editingIndex = null;
      _viewIndex = null;
      _draft = null;
      _toast = 'Edits saved';
      _undo = previous;
      _undoHistory = previousHistory;
    });
    _armToast();
  }

  void _applyDelete() {
    final index = _deleteIndex;
    if (index == null) return;
    final store = SubscriptionScope.of(context);
    final previous = List<Subscription>.of(store.items);
    final previousHistory = List<HistoryEntry>.of(store.history);
    final next = List<Subscription>.of(store.items)..removeAt(index);
    store.replaceAll(next);
    setState(() {
      _deleteIndex = null;
      _viewIndex = null;
      _editingIndex = null;
      _service = null;
      _confirming = false;
      _draft = null;
      _toast = 'Subscription deleted';
      _undo = previous;
      _undoHistory = previousHistory;
    });
    _armToast();
  }

  void _armToast() {
    _toastTimer?.cancel();
    _toastTimer = Timer(const Duration(seconds: 4), () {
      if (!mounted) return;
      setState(() {
        _toast = null;
        _undo = null;
        _undoHistory = null;
      });
    });
  }

  @override
  void dispose() {
    _toastTimer?.cancel();
    super.dispose();
  }

  void _undoLast() {
    _toastTimer?.cancel();
    final previous = _undo;
    if (previous == null) {
      setState(() => _toast = null);
      return;
    }
    SubscriptionScope.of(
      context,
    ).replaceAll(previous, nextHistory: _undoHistory);
    setState(() {
      _undo = null;
      _undoHistory = null;
      _toast = null;
      _viewIndex = null;
      _editingIndex = null;
      _service = null;
      _confirming = false;
      _deleteIndex = null;
      _draft = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.typography;
    final store = SubscriptionScope.of(context);
    final subscriptions = store.items;
    final period = widget.initialDuePeriod ?? store.duePeriod;
    final visible = sortedIndexes(subscriptions, _sort, now: widget.now());
    final countLabel = subscriptions.isEmpty
        ? 'Subscriptions'
        : 'Subscriptions - ${subscriptions.length}';

    return PopScope(
      canPop: !_sheetOpen && !_sortMenuOpen,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (_confirming) {
          _backToEdit();
        } else if (_deleteIndex != null) {
          _closeSheet(() => setState(() => _deleteIndex = null));
        } else if (_service != null && _editingIndex != null) {
          _backFromEdit();
        } else if (_addFormOpen) {
          _closeForm();
        } else if (_service != null) {
          _closeSheet(_closeForm);
        } else if (_viewIndex != null) {
          _closeSheet(() => setState(() => _viewIndex = null));
        } else if (_sortMenuOpen) {
          setState(() => _sortMenuOpen = false);
        } else {
          _dismissAdd();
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
                    ColoredBox(
                      color: colors.bgPrimary,
                      child: SafeArea(
                        bottom: false,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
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
                                      key: const Key('history-button'),
                                      onTap: () {
                                        Navigator.of(context).push(
                                          MaterialPageRoute<void>(
                                            builder: (_) =>
                                                HistoryPage(now: widget.now),
                                          ),
                                        );
                                      },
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
                                  NativeMenuAnchor(
                                    key: const Key('due-period-button'),
                                    options: duePeriodOptions,
                                    selected: duePeriodLabel(period),
                                    optionKey: (option) => 'period-$option',
                                    onSelected: (label) {
                                      store.setDuePeriod(
                                        duePeriodFromLabel(label),
                                      );
                                    },
                                    child: Container(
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
                                            duePeriodLabel(period),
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
                                  ),
                                  Text(
                                    formatDue(
                                      subscriptions,
                                      now: widget.now(),
                                      period: period,
                                    ),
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
                                      _SortMenuButton(
                                        sortKey: _sortKey,
                                        open: _sortMenuOpen,
                                        sort: _sort,
                                        onToggleFallback: () => setState(
                                          () => _sortMenuOpen = !_sortMenuOpen,
                                        ),
                                        onSelect: (sort) {
                                          setState(() {
                                            _sort = sort;
                                            _sortMenuOpen = false;
                                          });
                                        },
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
                                      for (final index in visible)
                                        ServiceRow(
                                          key: ValueKey('subscription-$index'),
                                          name: subscriptions[index].name,
                                          iconAsset:
                                              subscriptions[index].iconAsset,
                                          iconFile:
                                              subscriptions[index].iconFile,
                                          iconFit: subscriptions[index].iconFit,
                                          date: () {
                                            final due = nextDueDate(
                                              subscriptions[index],
                                              widget.now(),
                                            );
                                            return due == null
                                                ? null
                                                : formatListDate(due);
                                          }(),
                                          price: formatMoney(
                                            subscriptions[index].price,
                                            subscriptions[index].currencyCode,
                                          ),
                                          cycle: subscriptions[index].cycle,
                                          onTap: () => _openDetails(index),
                                          onLongPress: () => _openDelete(index),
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
              if (!_sheetOpen)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: _AddButton(onTap: _openAdd),
                ),
              if (_sortMenuOpen)
                Positioned.fill(
                  child: GestureDetector(
                    onTap: () => setState(() => _sortMenuOpen = false),
                    behavior: HitTestBehavior.opaque,
                    child: const SizedBox.expand(),
                  ),
                ),
              if (_sortMenuOpen)
                _SortMenuAnchor(
                  sortKey: _sortKey,
                  onSelect: (sort) {
                    setState(() {
                      _sort = sort;
                      _sortMenuOpen = false;
                    });
                  },
                ),
              if (_addOpen)
                AddServiceSheet(
                  key: _addKey,
                  initialExpanded: widget.expandAddSheet,
                  onSelect: _openService,
                  onDismiss: _closeAdd,
                  pickImage: widget.pickImage,
                  onFormBack: _closeForm,
                  form: _addFormOpen
                      ? SubscriptionFormSheet(
                          service: _service!,
                          imagePath: _imagePath,
                          initialName: _customName,
                          seed: widget.seed,
                          onBack: _closeForm,
                          onContinue: _onFormContinue,
                          submitLabel: 'Continue',
                          pickImage: widget.pickImage,
                        )
                      : null,
                ),
              if (_modalOpen)
                AppSheet(
                  key: _sheetKey,
                  onDismiss: _onSheetDismiss,
                  showHandle: _deleteIndex == null,
                  child: _sheetChild(subscriptions),
                ),
              if (_toast != null)
                Positioned(
                  top: 84,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: UndoToast(
                      key: const Key('undo-toast'),
                      message: _toast!,
                      onUndo: _undoLast,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SortMenuButton extends StatelessWidget {
  final GlobalKey sortKey;
  final bool open;
  final SubscriptionSort sort;
  final VoidCallback onToggleFallback;
  final ValueChanged<SubscriptionSort> onSelect;

  const _SortMenuButton({
    required this.sortKey,
    required this.open,
    required this.sort,
    required this.onToggleFallback,
    required this.onSelect,
  });

  SubscriptionSort _sortFromLabel(String label) {
    return switch (label) {
      'Alphabetical' => SubscriptionSort.alphabetical,
      'Price' => SubscriptionSort.price,
      _ => SubscriptionSort.dueDate,
    };
  }

  Future<void> _openAndroidMenu(BuildContext context) async {
    final value = await NativePickers.showPopupMenu(
      context: context,
      options: const ['Due Date', 'Alphabetical', 'Price'],
      selected: sortLabel(sort),
      optionKey: (option) => 'sort-$option',
    );
    if (value != null) onSelect(_sortFromLabel(value));
  }

  @override
  Widget build(BuildContext context) {
    final button = _SortButton(
      sortKey: sortKey,
      open: open,
      label: sortLabel(sort),
      onTap: () {
        if (useNativePickers &&
            defaultTargetPlatform == TargetPlatform.android) {
          _openAndroidMenu(context);
          return;
        }
        onToggleFallback();
      },
    );
    if (!useNativeIosMenus) return button;
    return NativeMenuAnchor(
      options: const ['Due Date', 'Alphabetical', 'Price'],
      selected: sortLabel(sort),
      onSelected: (label) => onSelect(_sortFromLabel(label)),
      child: button,
    );
  }
}

class _SortButton extends StatefulWidget {
  final GlobalKey sortKey;
  final bool open;
  final String label;
  final VoidCallback onTap;

  const _SortButton({
    required this.sortKey,
    required this.open,
    required this.label,
    required this.onTap,
  });

  @override
  State<_SortButton> createState() => _SortButtonState();
}

class _SortButtonState extends State<_SortButton> {
  var _pressed = false;

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.typography;
    final dimmed = widget.open || _pressed;
    return Listener(
      onPointerDown: (_) => _setPressed(true),
      onPointerUp: (_) => _setPressed(false),
      onPointerCancel: (_) => _setPressed(false),
      child: GestureDetector(
        key: const Key('sort-button'),
        onTap: widget.onTap,
        behavior: HitTestBehavior.opaque,
        child: Opacity(
          key: widget.sortKey,
          opacity: dimmed ? 0.6 : 1,
          child: Row(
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
                widget.label,
                style: type.labelSm.copyWith(color: colors.contentPrimary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SortMenuAnchor extends StatefulWidget {
  final GlobalKey sortKey;
  final ValueChanged<SubscriptionSort> onSelect;

  const _SortMenuAnchor({required this.sortKey, required this.onSelect});

  @override
  State<_SortMenuAnchor> createState() => _SortMenuAnchorState();
}

class _SortMenuAnchorState extends State<_SortMenuAnchor> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    final box = widget.sortKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) {
      return const SizedBox.shrink();
    }
    final origin = box.localToGlobal(Offset.zero);
    final width = MediaQuery.sizeOf(context).width;
    return Positioned(
      top: origin.dy + box.size.height + 4,
      right: width - origin.dx - box.size.width - 4,
      child: SortMenu(onSelect: widget.onSelect),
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

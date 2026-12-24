import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../models/catalog.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import 'sheet_chrome.dart';

typedef ServiceChosen =
    void Function(ServiceInfo service, {String? imagePath, String? customName});

class AddServiceSheet extends StatefulWidget {
  final bool initialExpanded;
  final ServiceChosen onSelect;
  final VoidCallback onDismiss;
  final Future<String?> Function(BuildContext context) pickImage;
  final Widget? form;
  final VoidCallback? onFormBack;

  const AddServiceSheet({
    super.key,
    required this.onSelect,
    required this.onDismiss,
    required this.pickImage,
    this.initialExpanded = false,
    this.form,
    this.onFormBack,
  });

  @override
  State<AddServiceSheet> createState() => AddServiceSheetState();
}

class AddServiceSheetState extends State<AddServiceSheet>
    with SingleTickerProviderStateMixin {
  late double _t;
  bool _dragging = false;
  double _dismissDrag = 0;
  var _closing = false;
  late final AnimationController _entrance;
  final _search = TextEditingController();
  final _searchFocus = FocusNode();
  final _formKey = GlobalKey();
  double? _formHeight;

  @override
  void initState() {
    super.initState();
    _t = widget.initialExpanded ? 1 : 0;
    _entrance = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    )..forward();
    _search.addListener(() => setState(() {}));
    _searchFocus.addListener(() {
      if (_searchFocus.hasFocus) _expand();
    });
  }

  @override
  void didUpdateWidget(covariant AddServiceSheet oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.form == null && oldWidget.form != null) {
      _formHeight = null;
    }
    if (widget.form != null && oldWidget.form == null) {
      _formHeight = null;
    }
  }

  @override
  void dispose() {
    _search.dispose();
    _searchFocus.dispose();
    _entrance.dispose();
    super.dispose();
  }

  void _expand() {
    if (_t == 1) return;
    setState(() {
      _dragging = false;
      _t = 1;
    });
  }

  double _travel(MediaQueryData media, double height) {
    final bottom = media.viewPadding.bottom + 2;
    final expandedTop = media.viewPadding.top + 20;
    final available = height - expandedTop - bottom;
    final collapsedHeight = math.min(437, math.max(0, available));
    final collapsedTop = height - bottom - collapsedHeight;
    return math.max(1, collapsedTop - expandedTop);
  }

  void dismiss() {
    if (_closing) return;
    _closing = true;
    _entrance.reverse().whenComplete(() {
      if (!mounted) return;
      widget.onDismiss();
    });
  }

  void _onDrag(DragUpdateDetails details) {
    if (_closing) return;
    if (widget.form != null) {
      setState(() {
        _dragging = true;
        _dismissDrag = (_dismissDrag + details.delta.dy).clamp(0, 1000);
      });
      return;
    }
    final media = MediaQuery.of(context);
    final travel = _travel(media, media.size.height);
    setState(() {
      _dragging = true;
      if (_t <= 0 && details.delta.dy > 0) {
        _dismissDrag += details.delta.dy;
        return;
      }
      if (_dismissDrag > 0) {
        _dismissDrag = (_dismissDrag + details.delta.dy).clamp(0, 1000);
        return;
      }
      _t = (_t + (-details.delta.dy) / travel).clamp(0.0, 1.0);
    });
  }

  void _onDragEnd(DragEndDetails details) {
    if (_closing) return;
    final velocity = details.velocity.pixelsPerSecond.dy;
    if (_dismissDrag > 96 || (velocity > 700 && _t < 0.15)) {
      if (widget.form != null) {
        widget.onFormBack?.call();
        setState(() {
          _dragging = false;
          _dismissDrag = 0;
        });
        return;
      }
      dismiss();
      return;
    }
    setState(() {
      _dragging = false;
      _dismissDrag = 0;
      if (velocity < -600) {
        _t = 1;
      } else if (velocity > 600) {
        _t = 0;
      } else {
        _t = _t > 0.5 ? 1 : 0;
      }
    });
  }

  void _choose(ServiceInfo service) {
    final query = _search.text.trim();
    widget.onSelect(
      service,
      customName: service.id == addCustom.id && query.isNotEmpty ? query : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final media = MediaQuery.of(context);
    final height = media.size.height;
    final bottomInset = media.viewPadding.bottom + 2;
    final expandedTop = media.viewPadding.top + 20;
    final available = height - expandedTop - bottomInset;
    final collapsedHeight = math.min(437, math.max(0, available));
    final collapsedTop = height - bottomInset - collapsedHeight;
    final top = collapsedTop + (expandedTop - collapsedTop) * _t;
    final bottom = bottomInset * (1 - _t);
    final inset = 16 * (1 - _t);
    final query = _search.text;
    final searching = query.trim().isNotEmpty;
    final matched = allServices
        .where((service) => service.matchesQuery(query))
        .toList();
    final all = searching
        ? [addCustom, ...matched.where((service) => service.id != addCustom.id)]
        : matched;
    final showingForm = widget.form != null;
    final formBottom = math.max(bottomInset, media.viewInsets.bottom);
    final maxFormHeight = height - media.viewPadding.top - 20 - formBottom;
    if (showingForm) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || widget.form == null) return;
        final box = _formKey.currentContext?.findRenderObject() as RenderBox?;
        if (box == null || !box.hasSize) return;
        final next = box.size.height + 40;
        if (_formHeight == next) return;
        setState(() => _formHeight = next);
      });
    }
    final previousHeight = collapsedHeight + (available - collapsedHeight) * _t;
    final fittedHeight = math.min(_formHeight ?? previousHeight, maxFormHeight);
    final sheetLeft = showingForm ? 16.0 : inset;
    final sheetRight = showingForm ? 16.0 : inset;
    final sheetTop = showingForm ? height - formBottom - fittedHeight : top;
    final sheetBottom = showingForm ? formBottom : bottom;

    return Positioned.fill(
      child: Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              onTap: showingForm ? widget.onFormBack : dismiss,
              behavior: HitTestBehavior.opaque,
              child: const SizedBox.expand(),
            ),
          ),
          AnimatedPositioned(
            key: const Key('add-sheet'),
            duration: _dragging
                ? Duration.zero
                : const Duration(milliseconds: 250),
            curve: Curves.easeOutCubic,
            left: sheetLeft,
            right: sheetRight,
            top: sheetTop,
            bottom: sheetBottom,
            child: AnimatedBuilder(
              animation: _entrance,
              builder: (context, child) {
                final t = Curves.easeOutCubic.transform(_entrance.value);
                return Transform.translate(
                  offset: Offset(0, (1 - t) * height + _dismissDrag),
                  child: child,
                );
              },
              child: Material(
                color: colors.bgSecondary,
                borderRadius: BorderRadius.circular(32),
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  children: [
                    if (showingForm)
                      CustomScrollView(
                        shrinkWrap: true,
                        slivers: [
                          SliverPadding(
                            padding: const EdgeInsets.fromLTRB(12, 28, 12, 12),
                            sliver: SliverToBoxAdapter(
                              child:
                                  NotificationListener<
                                    SizeChangedLayoutNotification
                                  >(
                                    onNotification: (_) {
                                      WidgetsBinding.instance
                                          .addPostFrameCallback((_) {
                                            if (!mounted ||
                                                widget.form == null) {
                                              return;
                                            }
                                            final box =
                                                _formKey.currentContext
                                                        ?.findRenderObject()
                                                    as RenderBox?;
                                            if (box == null || !box.hasSize) {
                                              return;
                                            }
                                            final next = box.size.height + 40;
                                            if (_formHeight == next) return;
                                            setState(() => _formHeight = next);
                                          });
                                      return true;
                                    },
                                    child: SizeChangedLayoutNotifier(
                                      child: KeyedSubtree(
                                        key: _formKey,
                                        child: widget.form!,
                                      ),
                                    ),
                                  ),
                            ),
                          ),
                        ],
                      )
                    else
                      CustomScrollView(
                        slivers: [
                          SliverPadding(
                            padding: const EdgeInsets.fromLTRB(12, 28, 12, 12),
                            sliver: SliverList(
                              delegate: SliverChildListDelegate([
                                _SearchField(
                                  controller: _search,
                                  focusNode: _searchFocus,
                                  onTap: _expand,
                                ),
                                const SizedBox(height: 20),
                                if (!searching) ...[
                                  _PopularSection(
                                    services: popularServices,
                                    onSelect: (service) async =>
                                        _choose(service),
                                  ),
                                  const SizedBox(height: 16),
                                ],
                                _AllSection(
                                  services: all.toList(),
                                  onSelect: (service) async => _choose(service),
                                ),
                              ]),
                            ),
                          ),
                        ],
                      ),
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      height: 28,
                      child: GestureDetector(
                        key: const Key('add-sheet-handle'),
                        onVerticalDragUpdate: _onDrag,
                        onVerticalDragEnd: _onDragEnd,
                        behavior: HitTestBehavior.opaque,
                        child: const Padding(
                          padding: EdgeInsets.only(top: 7),
                          child: Align(
                            alignment: Alignment.topCenter,
                            child: SheetHandle(
                              key: Key('add-sheet-grabber'),
                              width: 36,
                              height: 5,
                              expand: false,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final VoidCallback onTap;

  const _SearchField({
    required this.controller,
    required this.focusNode,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.typography;
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: colors.bgTertiary,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        spacing: 5,
        children: [
          SvgPicture.asset(
            'assets/icons/search.svg',
            width: 16,
            height: 16,
            colorFilter: ColorFilter.mode(
              colors.contentTertiary,
              BlendMode.srcIn,
            ),
          ),
          Expanded(
            child: TextField(
              key: const Key('service-search'),
              controller: controller,
              focusNode: focusNode,
              onTap: onTap,
              style: type.labelMd.copyWith(color: colors.contentPrimary),
              cursorColor: colors.contentPrimary,
              textAlignVertical: TextAlignVertical.center,
              decoration: InputDecoration(
                isCollapsed: true,
                border: InputBorder.none,
                hintText: 'Search',
                hintStyle: type.labelMd,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PopularSection extends StatelessWidget {
  final List<ServiceInfo> services;
  final Future<void> Function(ServiceInfo service) onSelect;

  const _PopularSection({required this.services, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.typography;
    return Column(
      spacing: 12,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Text(
            'Popular',
            style: type.labelLg.copyWith(color: colors.contentPrimary),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: LayoutBuilder(
            builder: (context, constraints) {
              const columns = 4;
              const gap = 8.0;
              final tile =
                  (constraints.maxWidth - gap * (columns - 1)) / columns;
              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  for (final service in services)
                    SizedBox(
                      width: tile,
                      height: tile,
                      child: GestureDetector(
                        key: ValueKey('popular-${service.id}'),
                        onTap: () => onSelect(service),
                        child: Container(
                          clipBehavior: Clip.antiAlias,
                          decoration: BoxDecoration(
                            color: colors.bgPrimary,
                            borderRadius: BorderRadius.circular(17.4),
                          ),
                          child: Image.asset(
                            service.heroIcon,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

class _AllSection extends StatelessWidget {
  final List<ServiceInfo> services;
  final Future<void> Function(ServiceInfo service) onSelect;

  const _AllSection({required this.services, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: 12,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 8),
          child: _AllLabel(),
        ),
        Column(
          spacing: 8,
          children: [
            for (final service in services)
              ServiceRow(
                key: ValueKey('service-${service.id}'),
                name: service.name,
                iconAsset: service.rowIcon,
                iconFit: service.rowFit,
                onTap: () => onSelect(service),
              ),
          ],
        ),
      ],
    );
  }
}

class _AllLabel extends StatelessWidget {
  const _AllLabel();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.typography;
    return Text(
      'All',
      style: type.labelLg.copyWith(color: colors.contentPrimary),
    );
  }
}

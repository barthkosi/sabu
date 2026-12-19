import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../models/catalog.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import 'sheet_chrome.dart';

class AddServiceSheet extends StatefulWidget {
  final bool initialExpanded;
  final ValueChanged<ServiceInfo> onSelect;
  final VoidCallback onDismiss;

  const AddServiceSheet({
    super.key,
    required this.onSelect,
    required this.onDismiss,
    this.initialExpanded = false,
  });

  @override
  State<AddServiceSheet> createState() => _AddServiceSheetState();
}

class _AddServiceSheetState extends State<AddServiceSheet> {
  late double _t;
  bool _dragging = false;
  final _search = TextEditingController();

  @override
  void initState() {
    super.initState();
    _t = widget.initialExpanded ? 1 : 0;
    _search.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  double _travel(MediaQueryData media, double height) {
    final bottom = media.viewPadding.bottom + 2;
    final expandedTop = media.viewPadding.top + 20;
    final available = height - expandedTop - bottom;
    final collapsedHeight = math.min(437, math.max(0, available));
    final collapsedTop = height - bottom - collapsedHeight;
    return math.max(1, collapsedTop - expandedTop);
  }

  void _onDrag(DragUpdateDetails details) {
    final media = MediaQuery.of(context);
    final travel = _travel(media, media.size.height);
    setState(() {
      _dragging = true;
      _t = (_t + (-details.delta.dy) / travel).clamp(0.0, 1.0);
    });
  }

  void _onDragEnd(DragEndDetails details) {
    final velocity = details.velocity.pixelsPerSecond.dy;
    setState(() {
      _dragging = false;
      if (velocity < -600) {
        _t = 1;
      } else if (velocity > 600) {
        if (_t < 0.15) {
          widget.onDismiss();
          return;
        }
        _t = 0;
      } else {
        _t = _t > 0.5 ? 1 : 0;
      }
    });
  }

  bool _matches(ServiceInfo service) {
    final query = _search.text.trim().toLowerCase();
    if (query.isEmpty) return true;
    return service.name.toLowerCase().contains(query);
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
    final popular = popularServices.where(_matches).toList();
    final all = allServices.where(_matches).toList();

    return Positioned.fill(
      child: Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              onTap: widget.onDismiss,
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
            left: inset,
            right: inset,
            top: top,
            bottom: bottom,
            child: Material(
              color: colors.bgSecondary,
              borderRadius: BorderRadius.circular(32),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                children: [
                  CustomScrollView(
                    slivers: [
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(12, 28, 12, 12),
                        sliver: SliverList(
                          delegate: SliverChildListDelegate([
                            _SearchField(controller: _search),
                            const SizedBox(height: 20),
                            if (popular.isNotEmpty)
                              _PopularSection(
                                services: popular,
                                onSelect: widget.onSelect,
                              ),
                            if (popular.isNotEmpty && all.isNotEmpty)
                              const SizedBox(height: 16),
                            if (all.isNotEmpty)
                              _AllSection(
                                services: all,
                                onSelect: widget.onSelect,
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
                        padding: EdgeInsets.only(top: 8),
                        child: SheetHandle(),
                      ),
                    ),
                  ),
                ],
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

  const _SearchField({required this.controller});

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
  final ValueChanged<ServiceInfo> onSelect;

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
          child: Row(
            spacing: 8,
            children: [
              for (final service in services)
                Expanded(
                  child: AspectRatio(
                    aspectRatio: 1,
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
                          width: double.infinity,
                          height: double.infinity,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _AllSection extends StatelessWidget {
  final List<ServiceInfo> services;
  final ValueChanged<ServiceInfo> onSelect;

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

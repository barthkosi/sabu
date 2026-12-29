import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import 'sheet_motion.dart';
import 'stored_icon_image.dart';

const sheetHandleColor = Color(0x14FFFFFF);

const toggleTrackOff = Color(0xFF262626);

const toggleTrackOn = Color(0xFF34C759);

/// Horizontal inset of sheet content. The search sheet uses the same value
/// as the top inset so the search bar sits equally far from each edge.
const sheetContentInset = 12.0;

/// Extra space above the service image on form and details modals.
/// The grabber pill stays in the 12px band at the top of the sheet.
const sheetImageTopInset = sheetContentInset + 8;

const sheetGrabberWidth = 36.0;

const sheetGrabberHeight = 5.0;

class SheetHandle extends StatelessWidget {
  final double width;
  final double height;
  final bool expand;

  const SheetHandle({
    super.key,
    this.width = 52,
    this.height = 6,
    this.expand = true,
  });

  @override
  Widget build(BuildContext context) {
    final pill = Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: sheetHandleColor,
        borderRadius: BorderRadius.circular(height / 2),
      ),
    );
    if (!expand) return pill;
    return Center(child: pill);
  }
}

class SheetGrabberBar extends StatelessWidget {
  final Key handleKey;
  final Key? grabberKey;
  final GestureDragUpdateCallback onVerticalDragUpdate;
  final GestureDragEndCallback onVerticalDragEnd;

  const SheetGrabberBar({
    super.key,
    required this.handleKey,
    required this.onVerticalDragUpdate,
    required this.onVerticalDragEnd,
    this.grabberKey,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      key: handleKey,
      behavior: HitTestBehavior.opaque,
      onVerticalDragUpdate: onVerticalDragUpdate,
      onVerticalDragEnd: onVerticalDragEnd,
      child: SizedBox(
        height: sheetContentInset,
        width: double.infinity,
        child: Center(
          child: SheetHandle(
            key: grabberKey,
            width: sheetGrabberWidth,
            height: sheetGrabberHeight,
            expand: false,
          ),
        ),
      ),
    );
  }
}

class AppSheet extends StatefulWidget {
  final VoidCallback onDismiss;
  final Widget child;
  final bool showHandle;

  const AppSheet({
    super.key,
    required this.onDismiss,
    required this.child,
    this.showHandle = true,
  });

  @override
  State<AppSheet> createState() => AppSheetState();
}

class AppSheetState extends State<AppSheet> with TickerProviderStateMixin {
  late final AnimationController _controller;
  late final AnimationController _snap;
  final _scroll = ScrollController();
  final _sheetBox = GlobalKey();
  double _drag = 0;
  double _snapFrom = 0;
  var _closing = false;
  VoidCallback? _afterClose;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    )..forward();
    _snap = AnimationController(vsync: this, duration: sheetSnapDuration)
      ..addListener(() {
        if (!mounted) return;
        setState(() {
          _drag =
              _snapFrom * (1 - Curves.easeOutCubic.transform(_snap.value));
        });
      })
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed && mounted) {
          setState(() => _drag = 0);
        }
      });
  }

  @override
  void dispose() {
    _controller.dispose();
    _snap.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void close([VoidCallback? afterClose]) {
    if (_closing) return;
    _closing = true;
    _afterClose = afterClose ?? widget.onDismiss;
    _controller.reverse().whenComplete(() {
      if (!mounted) return;
      _afterClose?.call();
    });
  }

  bool _startedOnHandle(Offset global) {
    if (!widget.showHandle) return false;
    final box = _sheetBox.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return false;
    final local = box.globalToLocal(global);
    return local.dy >= 0 && local.dy <= sheetContentInset;
  }

  void _stopSnap() {
    if (_snap.isAnimating) _snap.stop();
  }

  void _onDragUpdate(DragUpdateDetails details) {
    _applyDrag(details.delta.dy);
  }

  void _applyDrag(double dy) {
    if (_closing) return;
    _stopSnap();
    setState(() {
      _drag = (_drag + dy).clamp(0, 1000);
    });
  }

  void _onDragEnd(DragEndDetails details) {
    _finishDrag(details.velocity.pixelsPerSecond.dy);
  }

  void _finishDrag(double velocityDy) {
    if (_closing) return;
    if (sheetDragPastThreshold(_drag, velocityDy)) {
      widget.onDismiss();
      // Edit/confirm dismiss can keep the same sheet mounted and swap content.
      if (mounted && !_closing) {
        setState(() => _drag = 0);
      }
      return;
    }
    _springBack();
  }

  void _springBack() {
    if (_drag <= 0) {
      setState(() => _drag = 0);
      return;
    }
    if (MediaQuery.disableAnimationsOf(context)) {
      setState(() => _drag = 0);
      return;
    }
    _snapFrom = _drag;
    _snap.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final handle = SheetGrabberBar(
      handleKey: const Key('sheet-handle'),
      grabberKey: const Key('sheet-grabber'),
      onVerticalDragUpdate: _onDragUpdate,
      onVerticalDragEnd: _onDragEnd,
    );
    final colors = context.colors;
    final media = MediaQuery.of(context);
    final bottom = math.max(
      media.viewPadding.bottom + 2,
      media.viewInsets.bottom,
    );
    final maxHeight = media.size.height - media.viewPadding.top - 20 - bottom;
    final drag = _drag;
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
          Positioned(
            left: 16,
            right: 16,
            bottom: bottom,
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                final t = Curves.easeOutCubic.transform(_controller.value);
                final travel = MediaQuery.sizeOf(context).height;
                return Transform.translate(
                  offset: Offset(0, (1 - t) * travel + drag),
                  child: child,
                );
              },
              child: ConstrainedBox(
                constraints: BoxConstraints(maxHeight: maxHeight),
                child: Material(
                  key: _sheetBox,
                  color: colors.bgSecondary,
                  borderRadius: BorderRadius.circular(32),
                  clipBehavior: Clip.antiAlias,
                  child: SheetDragRegion(
                    scrollController: _scroll,
                    ignorePointerDown: _startedOnHandle,
                    onDragUpdate: _applyDrag,
                    onDragEnd: _finishDrag,
                    child: Stack(
                      children: [
                        CustomScrollView(
                          controller: _scroll,
                          shrinkWrap: true,
                          physics: const ClampingScrollPhysics(),
                          slivers: [
                            SliverPadding(
                              padding: EdgeInsets.fromLTRB(
                                sheetContentInset,
                                widget.showHandle ? sheetImageTopInset : 20,
                                sheetContentInset,
                                sheetContentInset,
                              ),
                              sliver: SliverToBoxAdapter(
                                child: SheetContentSwitcher(
                                  switchKey: widget.child.runtimeType,
                                  child: widget.child,
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (widget.showHandle)
                          Positioned(top: 0, left: 0, right: 0, child: handle),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class TrialToggle extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;

  const TrialToggle({super.key, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final knob = context.colors.bgInverse;
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: SizedBox(
        width: 64,
        height: 28,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: value ? toggleTrackOn : toggleTrackOff,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Padding(
            padding: const EdgeInsets.all(2),
            child: AnimatedAlign(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOut,
              alignment: value ? Alignment.centerRight : Alignment.centerLeft,
              child: Container(
                width: 38,
                height: 24,
                decoration: BoxDecoration(
                  color: knob,
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class FieldShell extends StatelessWidget {
  final Widget child;
  final bool showChevron;
  final VoidCallback? onTap;

  const FieldShell({
    super.key,
    required this.child,
    this.showChevron = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: colors.bgTertiary,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          spacing: showChevron ? 8 : 0,
          children: [
            Expanded(child: child),
            if (showChevron)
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
    );
  }
}

class ServiceRow extends StatefulWidget {
  final String name;
  final String iconAsset;
  final String? iconFile;
  final BoxFit iconFit;
  final String? date;
  final String? price;
  final String? cycle;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  const ServiceRow({
    super.key,
    required this.name,
    required this.iconAsset,
    this.iconFile,
    this.iconFit = BoxFit.contain,
    this.date,
    this.price,
    this.cycle,
    this.onTap,
    this.onLongPress,
  });

  @override
  State<ServiceRow> createState() => _ServiceRowState();
}

class _ServiceRowState extends State<ServiceRow> {
  var _held = false;
  Timer? _pressTimer;
  Timer? _tapTimer;
  Offset? _origin;
  int? _pointer;

  bool get _interactive => widget.onTap != null || widget.onLongPress != null;

  void _setHeld(bool value) {
    if (!_interactive || _held == value) {
      return;
    }
    setState(() => _held = value);
  }

  void _cancelPress() {
    _pressTimer?.cancel();
    _pressTimer = null;
    _origin = null;
    _pointer = null;
    _setHeld(false);
  }

  void _onPointerDown(PointerDownEvent event) {
    if (!_interactive) return;
    _tapTimer?.cancel();
    _origin = event.position;
    _pointer = event.pointer;
    _pressTimer?.cancel();
    _pressTimer = Timer(kPressTimeout, () {
      if (!mounted) return;
      _setHeld(true);
    });
  }

  void _onPointerMove(PointerMoveEvent event) {
    final origin = _origin;
    if (origin == null || event.pointer != _pointer) return;
    if ((event.position - origin).distance > kTouchSlop) {
      _cancelPress();
    }
  }

  void _onPointerUp(PointerEvent event) {
    if (event.pointer != _pointer && _pointer != null) return;
    _pressTimer?.cancel();
    _pressTimer = null;
    _origin = null;
    _pointer = null;
    if (!_held) return;
    _setHeld(false);
  }

  void _onTap() {
    final onTap = widget.onTap;
    if (onTap == null) return;
    _pressTimer?.cancel();
    _setHeld(true);
    onTap();
    _tapTimer?.cancel();
    _tapTimer = Timer(const Duration(milliseconds: 140), () {
      if (mounted) _setHeld(false);
    });
  }

  @override
  void dispose() {
    _pressTimer?.cancel();
    _tapTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.typography;
    return Listener(
      onPointerDown: _onPointerDown,
      onPointerMove: _onPointerMove,
      onPointerUp: _onPointerUp,
      onPointerCancel: _onPointerUp,
      child: GestureDetector(
        onTap: widget.onTap == null ? null : _onTap,
        onLongPress: widget.onLongPress,
        child: AnimatedScale(
          scale: _held ? 0.92 : 1,
          duration: const Duration(milliseconds: 140),
          curve: Curves.easeOut,
          child: Stack(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: colors.bgSecondary,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  spacing: 8,
                  children: [
                    Expanded(
                      child: Row(
                        spacing: 8,
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            clipBehavior: Clip.antiAlias,
                            decoration: BoxDecoration(
                              color: colors.bgPrimary,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: widget.iconFile == null
                                ? Image.asset(
                                    widget.iconAsset,
                                    fit: widget.iconFit,
                                  )
                                : StoredIconImage(path: widget.iconFile!),
                          ),
                          Expanded(
                            child: Column(
                              spacing: 4,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  widget.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: type.labelMd.copyWith(
                                    color: colors.contentPrimary,
                                  ),
                                ),
                                if (widget.date != null)
                                  Text(widget.date!, style: type.labelSm),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (widget.price != null)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Column(
                          spacing: 4,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              widget.price!,
                              style: type.labelMd.copyWith(
                                color: colors.contentPrimary,
                              ),
                            ),
                            if (widget.cycle != null)
                              Text(widget.cycle!, style: type.labelSm),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              if (_held)
                Positioned.fill(
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: colors.bgPrimary.withValues(alpha: 0.22),
                        borderRadius: BorderRadius.circular(16),
                      ),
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

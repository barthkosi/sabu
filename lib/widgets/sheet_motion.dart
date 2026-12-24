import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

const sheetSwapDuration = Duration(milliseconds: 200);
const sheetSwapScale = 0.96;
const sheetDismissDistance = 96.0;
const sheetDismissVelocity = 700.0;
const sheetSnapDuration = Duration(milliseconds: 180);

Duration sheetMotionDuration(
  BuildContext context, [
  Duration duration = sheetSwapDuration,
]) {
  return MediaQuery.disableAnimationsOf(context) ? Duration.zero : duration;
}

/// Crossfades sheet steps with a slight scale and fade.
/// Outgoing content scales 1.0 → 0.96 and fades out; incoming does the reverse.
class SheetContentSwitcher extends StatelessWidget {
  final Object switchKey;
  final Widget child;

  const SheetContentSwitcher({
    super.key,
    required this.switchKey,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final duration = sheetMotionDuration(context);
    if (duration == Duration.zero) {
      return KeyedSubtree(key: ValueKey<Object>(switchKey), child: child);
    }
    return AnimatedSize(
      duration: duration,
      curve: Curves.easeOutCubic,
      alignment: Alignment.topCenter,
      clipBehavior: Clip.none,
      child: AnimatedSwitcher(
        key: const Key('sheet-content-switcher'),
        duration: duration,
        reverseDuration: duration,
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        layoutBuilder: (currentChild, previousChildren) {
          return Stack(
            alignment: Alignment.topCenter,
            clipBehavior: Clip.none,
            children: <Widget>[
              ...previousChildren,
              ?currentChild,
            ],
          );
        },
        transitionBuilder: (child, animation) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
            reverseCurve: Curves.easeInCubic,
          );
          return FadeTransition(
            opacity: curved,
            child: ScaleTransition(
              scale: Tween<double>(
                begin: sheetSwapScale,
                end: 1,
              ).animate(curved),
              child: child,
            ),
          );
        },
        child: KeyedSubtree(key: ValueKey<Object>(switchKey), child: child),
      ),
    );
  }
}

/// Lets a downward drag dismiss the sheet once the inner scroll view is at top.
/// Mid-list scrolling stays with the scrollable; taps and inputs are unchanged.
class SheetDragRegion extends StatefulWidget {
  final Widget child;
  final ScrollController? scrollController;
  final ValueChanged<double> onDragUpdate;
  final ValueChanged<double> onDragEnd;
  final bool Function(Offset globalPosition)? ignorePointerDown;

  const SheetDragRegion({
    super.key,
    required this.child,
    required this.onDragUpdate,
    required this.onDragEnd,
    this.scrollController,
    this.ignorePointerDown,
  });

  @override
  State<SheetDragRegion> createState() => _SheetDragRegionState();
}

class _SheetDragRegionState extends State<SheetDragRegion> {
  int? _pointer;
  VelocityTracker? _tracker;
  Offset? _last;
  var _ignore = false;
  var _draggingSheet = false;
  double _pendingDown = 0;

  bool get _atTop {
    final controller = widget.scrollController;
    if (controller == null || !controller.hasClients) return true;
    final position = controller.position;
    if (!position.hasPixels) return true;
    return position.pixels <= 0.5;
  }

  void _reset() {
    _pointer = null;
    _tracker = null;
    _last = null;
    _ignore = false;
    _draggingSheet = false;
    _pendingDown = 0;
  }

  void _onPointerDown(PointerDownEvent event) {
    if (_pointer != null) return;
    _pointer = event.pointer;
    _tracker = VelocityTracker.withKind(event.kind)
      ..addPosition(event.timeStamp, event.position);
    _last = event.position;
    _ignore = widget.ignorePointerDown?.call(event.position) ?? false;
    _draggingSheet = false;
    _pendingDown = 0;
  }

  void _onPointerMove(PointerMoveEvent event) {
    if (event.pointer != _pointer || _ignore) return;
    _tracker?.addPosition(event.timeStamp, event.position);
    final last = _last;
    _last = event.position;
    if (last == null) return;
    final dy = event.position.dy - last.dy;

    if (_draggingSheet) {
      widget.onDragUpdate(dy);
      _pinScrollToTop();
      return;
    }

    if (!_atTop) {
      _pendingDown = 0;
      return;
    }

    if (dy <= 0) {
      _pendingDown = 0;
      return;
    }

    _pendingDown += dy;
    if (_pendingDown <= kTouchSlop) return;
    _draggingSheet = true;
    widget.onDragUpdate(_pendingDown);
    _pinScrollToTop();
  }

  void _pinScrollToTop() {
    final controller = widget.scrollController;
    if (controller == null || !controller.hasClients) return;
    if (controller.offset == 0) return;
    controller.jumpTo(0);
  }

  void _onPointerUp(PointerEvent event) {
    if (event.pointer != _pointer) return;
    final dragging = _draggingSheet && !_ignore;
    final velocity = _tracker?.getVelocity().pixelsPerSecond.dy ?? 0;
    _reset();
    if (dragging) widget.onDragEnd(velocity);
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: _onPointerDown,
      onPointerMove: _onPointerMove,
      onPointerUp: _onPointerUp,
      onPointerCancel: _onPointerUp,
      child: widget.child,
    );
  }
}

bool sheetDragPastThreshold(double drag, double velocityDy) {
  return drag > sheetDismissDistance || velocityDy > sheetDismissVelocity;
}

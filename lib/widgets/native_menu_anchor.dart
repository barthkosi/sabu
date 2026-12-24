import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/native_pickers.dart';

/// Draws [child] as the trigger and opens a native OS menu on tap.
///
/// iOS uses a transparent UIKit [UIButton] with [UIMenu] over the trigger so
/// Liquid Glass menus appear on iOS 26+. Android uses the native PopupMenu.
/// Widget tests keep a Flutter popup so existing finders still work.
class NativeMenuAnchor extends StatefulWidget {
  final Widget child;
  final List<String> options;
  final String? selected;
  final ValueChanged<String> onSelected;
  final String Function(String option)? optionKey;
  final VoidCallback? onOpened;

  const NativeMenuAnchor({
    super.key,
    required this.child,
    required this.options,
    required this.onSelected,
    this.selected,
    this.optionKey,
    this.onOpened,
  });

  @override
  State<NativeMenuAnchor> createState() => _NativeMenuAnchorState();
}

class _NativeMenuAnchorState extends State<NativeMenuAnchor> {
  int? _viewId;

  @override
  void didUpdateWidget(covariant NativeMenuAnchor oldWidget) {
    super.didUpdateWidget(oldWidget);
    final id = _viewId;
    if (id != null) {
      NativePickers.listenForMenu(id, _handleNativeSelection);
    }
  }

  void _handleNativeSelection(String value) {
    if (!mounted) return;
    widget.onSelected(value);
  }

  @override
  void dispose() {
    final id = _viewId;
    if (id != null) NativePickers.stopListeningForMenu(id);
    super.dispose();
  }

  Future<void> _openFallbackOrAndroid() async {
    widget.onOpened?.call();
    final value = await NativePickers.showPopupMenu(
      context: context,
      options: widget.options,
      selected: widget.selected,
      optionKey: widget.optionKey,
    );
    if (value != null) widget.onSelected(value);
  }

  @override
  Widget build(BuildContext context) {
    if (useNativeIosMenus) {
      NativePickers.ensureHandler();
      return Stack(
        fit: StackFit.passthrough,
        children: [
          widget.child,
          Positioned.fill(
            child: UiKitView(
              key: ValueKey(
                '${widget.selected ?? ''}|${widget.options.join('\u0001')}',
              ),
              viewType: nativeMenuViewType,
              gestureBlockingPolicy:
                  UiKitViewGestureBlockingPolicy.doNotBlockGesture,
              layoutDirection: Directionality.of(context),
              creationParams: <String, Object?>{
                'options': widget.options,
                'selected': widget.selected,
              },
              creationParamsCodec: const StandardMessageCodec(),
              onPlatformViewCreated: (id) {
                final previous = _viewId;
                if (previous != null && previous != id) {
                  NativePickers.stopListeningForMenu(previous);
                }
                _viewId = id;
                NativePickers.listenForMenu(id, _handleNativeSelection);
              },
            ),
          ),
        ],
      );
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _openFallbackOrAndroid,
      child: widget.child,
    );
  }
}

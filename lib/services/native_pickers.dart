import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

const nativePickersChannel = MethodChannel('sabu/native_pickers');
const nativeMenuViewType = 'sabu/native_menu';

/// Native OS pickers run on a real iOS or Android Flutter engine.
/// Widget tests use [TestWidgetsFlutterBinding], so they keep the Flutter fallback.
bool get useNativePickers {
  if (kIsWeb) return false;
  if (WidgetsBinding.instance is! WidgetsFlutterBinding) return false;
  return defaultTargetPlatform == TargetPlatform.iOS ||
      defaultTargetPlatform == TargetPlatform.android;
}

bool get useNativeIosMenus =>
    useNativePickers && defaultTargetPlatform == TargetPlatform.iOS;

String encodeNativeDate(DateTime date) {
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '${date.year}-$month-$day';
}

DateTime? decodeNativeDate(String? raw) {
  if (raw == null || raw.isEmpty) return null;
  return DateTime.tryParse(raw);
}

class NativePickers {
  NativePickers._();

  static final Map<int, ValueChanged<String>> _menuListeners = {};
  static var _handlerAttached = false;

  static void ensureHandler() {
    if (_handlerAttached) return;
    _handlerAttached = true;
    nativePickersChannel.setMethodCallHandler((call) async {
      if (call.method != 'menuSelected') return;
      final args = Map<Object?, Object?>.from(call.arguments as Map);
      final viewId = (args['viewId'] as num?)?.toInt();
      final value = args['value'] as String?;
      if (viewId == null || value == null) return;
      _menuListeners[viewId]?.call(value);
    });
  }

  static void listenForMenu(int viewId, ValueChanged<String> onSelected) {
    ensureHandler();
    _menuListeners[viewId] = onSelected;
  }

  static void stopListeningForMenu(int viewId) {
    _menuListeners.remove(viewId);
  }

  static Future<String?> showPopupMenu({
    required BuildContext context,
    required List<String> options,
    String? selected,
    String Function(String option)? optionKey,
  }) async {
    if (useNativePickers && defaultTargetPlatform == TargetPlatform.android) {
      try {
        final box = context.findRenderObject() as RenderBox?;
        final origin = box?.localToGlobal(Offset.zero) ?? Offset.zero;
        final size = box?.size ?? Size.zero;
        final value = await nativePickersChannel
            .invokeMethod<String>('showMenu', {
              'options': options,
              'selected': selected,
              'x': origin.dx,
              'y': origin.dy,
              'width': size.width,
              'height': size.height,
            });
        return value;
      } on MissingPluginException {
        // Fall through to the Flutter menu.
      } on PlatformException {
        // Fall through to the Flutter menu.
      }
    }
    if (!context.mounted) return null;
    return showFallbackMenu(
      context: context,
      options: options,
      selected: selected,
      optionKey: optionKey,
    );
  }

  static Future<String?> showFallbackMenu({
    required BuildContext context,
    required List<String> options,
    String? selected,
    String Function(String option)? optionKey,
  }) {
    FocusManager.instance.primaryFocus?.unfocus();
    final box = context.findRenderObject()! as RenderBox;
    final overlay =
        Navigator.of(context).overlay!.context.findRenderObject()! as RenderBox;
    final origin = box.localToGlobal(Offset.zero, ancestor: overlay);
    return showMenu<String>(
      context: context,
      position: RelativeRect.fromRect(
        origin & box.size,
        Offset.zero & overlay.size,
      ),
      items: [
        for (final option in options)
          PopupMenuItem<String>(
            key: optionKey == null ? null : Key(optionKey(option)),
            value: option,
            child: Text(
              option,
              style: TextStyle(
                fontWeight: option == selected
                    ? FontWeight.w600
                    : FontWeight.w400,
              ),
            ),
          ),
      ],
    );
  }

  static Future<DateTime?> pickDate({
    required BuildContext context,
    DateTime? current,
    required DateTime firstDate,
    required DateTime lastDate,
  }) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final now = DateTime.now();
    final initial = current ?? DateTime(now.year, now.month, now.day);
    if (useNativePickers) {
      try {
        final raw = await nativePickersChannel
            .invokeMethod<String>('showDatePicker', {
              'initial': encodeNativeDate(initial),
              'first': encodeNativeDate(firstDate),
              'last': encodeNativeDate(lastDate),
            });
        return decodeNativeDate(raw);
      } on MissingPluginException {
        // Fall through to the Flutter picker.
      } on PlatformException {
        // Fall through to the Flutter picker.
      }
    }
    if (!context.mounted) return null;
    return showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: firstDate,
      lastDate: lastDate,
    );
  }
}

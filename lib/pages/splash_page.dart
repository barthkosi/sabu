import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_colors.dart';
import '../theme/system_overlay.dart';
import 'home.dart';

class SplashPage extends StatefulWidget {
  final Duration duration;
  final Duration fadeDuration;

  const SplashPage({
    super.key,
    this.duration = const Duration(milliseconds: 900),
    this.fadeDuration = const Duration(milliseconds: 280),
  });

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  Timer? _timer;
  late final AnimationController _fade;
  var _showSplash = true;

  @override
  void initState() {
    super.initState();
    _fade = AnimationController(
      vsync: this,
      duration: widget.fadeDuration,
      value: 1,
    );
    _timer = Timer(widget.duration, _revealHome);
  }

  Future<void> _revealHome() async {
    if (!mounted) return;
    await _fade.reverse();
    if (!mounted) return;
    setState(() => _showSplash = false);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _fade.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final side = MediaQuery.sizeOf(context).shortestSide;
    return Stack(
      fit: StackFit.expand,
      children: [
        const HomePage(),
        if (_showSplash)
          FadeTransition(
            opacity: _fade,
            child: AbsorbPointer(
              child: AnnotatedRegion<SystemUiOverlayStyle>(
                value: systemOverlay,
                child: Scaffold(
                  backgroundColor: colors.bgPrimary,
                  body: Center(
                    child: Image.asset(
                      'assets/icon/launch_logo.png',
                      width: side,
                      height: side,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

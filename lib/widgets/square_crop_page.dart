import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import 'app_button.dart';

const squareCropSize = 512;

Future<String?> showSquareCropper(BuildContext context, String sourcePath) {
  return Navigator.of(context).push<String>(
    MaterialPageRoute(
      fullscreenDialog: true,
      builder: (_) => SquareCropPage(sourcePath: sourcePath),
    ),
  );
}

class SquareCropPage extends StatefulWidget {
  final String sourcePath;

  const SquareCropPage({super.key, required this.sourcePath});

  @override
  State<SquareCropPage> createState() => _SquareCropPageState();
}

class _SquareCropPageState extends State<SquareCropPage> {
  final _transform = TransformationController();
  ui.Image? _image;
  var _failed = false;
  var _saving = false;
  double _side = 0;
  double _displayWidth = 0;
  double _displayHeight = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _transform.dispose();
    _image?.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final bytes = await File(widget.sourcePath).readAsBytes();
      final codec = await ui.instantiateImageCodec(bytes);
      final frame = await codec.getNextFrame();
      if (!mounted) {
        frame.image.dispose();
        return;
      }
      setState(() => _image = frame.image);
    } catch (_) {
      if (!mounted) return;
      setState(() => _failed = true);
    }
  }

  void _layout(double side) {
    final image = _image;
    if (image == null || side <= 0) return;
    if (_side == side && _displayWidth > 0) return;
    _side = side;
    final aspect = image.width / image.height;
    if (aspect >= 1) {
      _displayHeight = side;
      _displayWidth = side * aspect;
    } else {
      _displayWidth = side;
      _displayHeight = side / aspect;
    }
    final dx = (side - _displayWidth) / 2;
    final dy = (side - _displayHeight) / 2;
    _transform.value = Matrix4.identity()..translateByDouble(dx, dy, 0, 1);
  }

  void _clampTransform() {
    if (_side <= 0) return;
    final matrix = _transform.value.clone();
    final scale = matrix.getMaxScaleOnAxis().clamp(1.0, 5.0);
    final scaledWidth = _displayWidth * scale;
    final scaledHeight = _displayHeight * scale;
    final minX = _side - scaledWidth;
    final minY = _side - scaledHeight;
    final x = matrix.storage[12].clamp(minX, 0.0);
    final y = matrix.storage[13].clamp(minY, 0.0);
    _transform.value = Matrix4.identity()
      ..translateByDouble(x, y, 0, 1)
      ..scaleByDouble(scale, scale, 1, 1);
  }

  Future<void> _useCrop() async {
    final image = _image;
    if (image == null || _saving || _side <= 0) return;
    setState(() => _saving = true);
    try {
      _clampTransform();
      final bytes = await cropSquarePng(
        image: image,
        viewportSide: _side,
        displayWidth: _displayWidth,
        displayHeight: _displayHeight,
        transform: _transform.value,
      );
      final out = File(
        '${Directory.systemTemp.path}/sabu-crop-${DateTime.now().microsecondsSinceEpoch}.png',
      );
      await out.writeAsBytes(bytes, flush: true);
      if (!mounted) return;
      Navigator.of(context).pop(out.path);
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.typography;
    final media = MediaQuery.of(context);
    final side = math.min(
      media.size.width - 48,
      media.size.height - media.padding.vertical - 220,
    );

    return Scaffold(
      backgroundColor: colors.bgPrimary,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          child: Column(
            children: [
              Text(
                'Crop icon',
                style: type.h3.copyWith(color: colors.contentPrimary),
              ),
              const SizedBox(height: 8),
              Text(
                'Drag and pinch to frame a square.',
                textAlign: TextAlign.center,
                style: type.bodyMd.copyWith(color: colors.contentSecondary),
              ),
              const Spacer(),
              if (_failed)
                Text(
                  'That image could not be opened.',
                  style: type.bodyMd.copyWith(color: colors.contentSecondary),
                )
              else if (_image == null)
                const SizedBox(
                  width: 28,
                  height: 28,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              else
                Builder(
                  builder: (context) {
                    _layout(side);
                    return SizedBox(
                      width: side,
                      height: side,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: colors.bgSecondary,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: colors.bgTertiary),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: InteractiveViewer(
                            key: const Key('square-crop-viewer'),
                            transformationController: _transform,
                            constrained: false,
                            minScale: 1,
                            maxScale: 5,
                            boundaryMargin: const EdgeInsets.all(240),
                            onInteractionEnd: (_) => _clampTransform(),
                            child: SizedBox(
                              width: _displayWidth,
                              height: _displayHeight,
                              child: RawImage(
                                image: _image,
                                fit: BoxFit.fill,
                                filterQuality: FilterQuality.high,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              const Spacer(),
              Row(
                children: [
                  Expanded(
                    child: AppButton(
                      key: const Key('crop-cancel'),
                      label: 'Cancel',
                      width: AppButtonWidth.fill,
                      variant: AppButtonVariant.secondary,
                      onTap: _saving ? null : () => Navigator.of(context).pop(),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AppButton(
                      key: const Key('crop-use'),
                      label: 'Use',
                      width: AppButtonWidth.fill,
                      onTap: _image == null || _saving ? null : _useCrop,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Future<List<int>> cropSquarePng({
  required ui.Image image,
  required double viewportSide,
  required double displayWidth,
  required double displayHeight,
  required Matrix4 transform,
  int outputSize = squareCropSize,
}) async {
  final inverse = Matrix4.inverted(transform);
  final topLeft = MatrixUtils.transformPoint(inverse, Offset.zero);
  final bottomRight = MatrixUtils.transformPoint(
    inverse,
    Offset(viewportSide, viewportSide),
  );
  final scaleX = image.width / displayWidth;
  final scaleY = image.height / displayHeight;
  var src = Rect.fromLTRB(
    topLeft.dx * scaleX,
    topLeft.dy * scaleY,
    bottomRight.dx * scaleX,
    bottomRight.dy * scaleY,
  );
  src = Rect.fromLTRB(
    src.left.clamp(0, image.width.toDouble()),
    src.top.clamp(0, image.height.toDouble()),
    src.right.clamp(0, image.width.toDouble()),
    src.bottom.clamp(0, image.height.toDouble()),
  );
  if (src.width <= 0 || src.height <= 0) {
    src = Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble());
  }

  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  canvas.drawImageRect(
    image,
    src,
    Rect.fromLTWH(0, 0, outputSize.toDouble(), outputSize.toDouble()),
    Paint()..filterQuality = FilterQuality.high,
  );
  final picture = recorder.endRecording();
  final cropped = await picture.toImage(outputSize, outputSize);
  final data = await cropped.toByteData(format: ui.ImageByteFormat.png);
  cropped.dispose();
  picture.dispose();
  if (data == null) {
    throw StateError('Could not encode the cropped icon.');
  }
  return data.buffer.asUint8List();
}

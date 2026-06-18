import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class SignatureLine {
  final List<Offset> points;
  final Color color;
  final double strokeWidth;

  SignatureLine({
    required this.points,
    this.color = AppColors.slate900,
    this.strokeWidth = 3.0,
  });
}

class SignaturePad extends StatefulWidget {
  final Color strokeColor;
  final double strokeWidth;
  final Color backgroundColor;
  final VoidCallback? onDraw;

  const SignaturePad({
    super.key,
    this.strokeColor = AppColors.slate900,
    this.strokeWidth = 3.0,
    this.backgroundColor = AppColors.white,
    this.onDraw,
  });

  @override
  State<SignaturePad> createState() => SignaturePadState();
}

class SignaturePadState extends State<SignaturePad> {
  final List<SignatureLine> _lines = [];
  SignatureLine? _currentLine;

  void clear() {
    setState(() {
      _lines.clear();
      _currentLine = null;
    });
  }

  bool get isEmpty => _lines.isEmpty && _currentLine == null;

  Future<Uint8List?> exportPngBytes() async {
    if (isEmpty) return null;

    final bgPaint = Paint()..color = widget.backgroundColor;
    final renderBox = context.findRenderObject() as RenderBox?;
    final size = renderBox?.size ?? const Size(400, 200);

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder, Rect.fromLTWH(0, 0, size.width, size.height));

    // Fill background
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), bgPaint);

    // Draw paths
    for (final line in _lines) {
      if (line.points.isEmpty) continue;
      final path = Path()..moveTo(line.points.first.dx, line.points.first.dy);
      for (int i = 1; i < line.points.length; i++) {
        path.lineTo(line.points[i].dx, line.points[i].dy);
      }
      final linePaint = Paint()
        ..color = line.color
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = line.strokeWidth
        ..style = PaintingStyle.stroke;
      canvas.drawPath(path, linePaint);
    }

    final picture = recorder.endRecording();
    final image = await picture.toImage(size.width.toInt(), size.height.toInt());
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    return byteData?.buffer.asUint8List();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: GestureDetector(
        onPanStart: (details) {
          setState(() {
            final RenderBox box = context.findRenderObject() as RenderBox;
            final localPosition = box.globalToLocal(details.globalPosition);
            _currentLine = SignatureLine(
              points: [localPosition],
              color: widget.strokeColor,
              strokeWidth: widget.strokeWidth,
            );
            _lines.add(_currentLine!);
          });
          widget.onDraw?.call();
        },
        onPanUpdate: (details) {
          setState(() {
            final RenderBox box = context.findRenderObject() as RenderBox;
            final localPosition = box.globalToLocal(details.globalPosition);
            if (_currentLine != null) {
              _currentLine!.points.add(localPosition);
            }
          });
        },
        onPanEnd: (_) {
          setState(() {
            _currentLine = null;
          });
        },
        child: Container(
          color: widget.backgroundColor,
          width: double.infinity,
          height: double.infinity,
          child: CustomPaint(
            painter: SignaturePainter(lines: _lines),
          ),
        ),
      ),
    );
  }
}

class SignaturePainter extends CustomPainter {
  final List<SignatureLine> lines;

  SignaturePainter({required this.lines});

  @override
  void paint(Canvas canvas, Size size) {
    for (final line in lines) {
      if (line.points.isEmpty) continue;
      final paint = Paint()
        ..color = line.color
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = line.strokeWidth
        ..style = PaintingStyle.stroke;

      final path = Path()..moveTo(line.points.first.dx, line.points.first.dy);
      for (int i = 1; i < line.points.length; i++) {
        path.lineTo(line.points[i].dx, line.points[i].dy);
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant SignaturePainter oldDelegate) => true;
}

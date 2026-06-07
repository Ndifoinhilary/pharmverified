import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';

class QrScanOverlay extends StatelessWidget {
  const QrScanOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _QrOverlayPainter(),
      child: const SizedBox.expand(),
    );
  }
}

class _QrOverlayPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final cutoutSize = size.width * 0.68;
    final left = (size.width - cutoutSize) / 2;
    final top = (size.height - cutoutSize) / 2 - 40;
    final cutout = Rect.fromLTWH(left, top, cutoutSize, cutoutSize);
    const cornerRadius = 16.0;
    const cornerLength = 28.0;

    final overlayPaint = Paint()
      ..color = AppColors.scanOverlay
      ..style = PaintingStyle.fill;

    final overlayPath = Path()
      ..addRect(Rect.fromLTWH(0, 0, size.width, size.height))
      ..addRRect(
          RRect.fromRectAndRadius(cutout, const Radius.circular(cornerRadius)))
      ..fillType = PathFillType.evenOdd;
    canvas.drawPath(overlayPath, overlayPaint);

    final cornerPaint = Paint()
      ..color = AppColors.secondary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round;

    _drawCorners(canvas, cutout, cornerLength, cornerPaint);
  }

  void _drawCorners(
    Canvas canvas,
    Rect r,
    double len,
    Paint paint,
  ) {
    // Top-left
    canvas.drawLine(Offset(r.left, r.top + len), Offset(r.left, r.top), paint);
    canvas.drawLine(Offset(r.left, r.top), Offset(r.left + len, r.top), paint);
    // Top-right
    canvas.drawLine(
        Offset(r.right - len, r.top), Offset(r.right, r.top), paint);
    canvas.drawLine(
        Offset(r.right, r.top), Offset(r.right, r.top + len), paint);
    // Bottom-left
    canvas.drawLine(
        Offset(r.left, r.bottom - len), Offset(r.left, r.bottom), paint);
    canvas.drawLine(
        Offset(r.left, r.bottom), Offset(r.left + len, r.bottom), paint);
    // Bottom-right
    canvas.drawLine(
        Offset(r.right - len, r.bottom), Offset(r.right, r.bottom), paint);
    canvas.drawLine(
        Offset(r.right, r.bottom), Offset(r.right, r.bottom - len), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

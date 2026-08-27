import 'package:flutter/material.dart';

class ScanFrameOverlay extends StatelessWidget {
  const ScanFrameOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = constraints.maxWidth;
        final maxHeight = constraints.maxHeight;

        // Scanner target: 3:2 aspect ratio.
        // The frame occupies approximately 60% of the
        // camera preview width.
        var frameWidth = maxWidth * 0.60;
        var frameHeight = frameWidth * (2 / 3);

        // Prevent the frame from becoming too tall.
        if (frameHeight > maxHeight * 0.40) {
          frameHeight = maxHeight * 0.40;
          frameWidth = frameHeight * 1.5;
        }

        final frame = Rect.fromCenter(
          center: Offset(
            maxWidth / 2,
            maxHeight / 2 - 8,
          ),
          width: frameWidth,
          height: frameHeight,
        );

        return Stack(
          children: [
            CustomPaint(
              size: Size(maxWidth, maxHeight),
              painter: _ScanOverlayPainter(frame: frame),
            ),

            // Top instruction
            Positioned(
              top: frame.top + 14,
              left: frame.left,
              width: frame.width,
              child: const Text(
                'ALIGN PATCH',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.6,
                  fontSize: 13,
                  shadows: [
                    Shadow(
                      blurRadius: 8,
                      color: Colors.black54,
                    ),
                  ],
                ),
              ),
            ),

            // Bottom instruction
            Positioned(
              top: frame.bottom + 12,
              left: 24,
              right: 24,
              child: const Text(
                'Place the H₂S color patch inside the frame',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                  fontSize: 13,
                  height: 1.3,
                  shadows: [
                    Shadow(
                      blurRadius: 8,
                      color: Colors.black87,
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ScanOverlayPainter extends CustomPainter {
  const _ScanOverlayPainter({
    required this.frame,
  });

  final Rect frame;

  @override
  void paint(Canvas canvas, Size size) {
    // Darkens everything outside the scanning area.
    final overlay = Path()
      ..addRect(Offset.zero & size)
      ..addRRect(
        RRect.fromRectAndRadius(
          frame,
          const Radius.circular(10),
        ),
      )
      ..fillType = PathFillType.evenOdd;

    canvas.drawPath(
      overlay,
      Paint()..color = const Color(0x99000000),
    );

    // Scanner corner brackets.
    final cornerPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.square;

    const length = 22.0;

    _drawCorner(
      canvas,
      frame.topLeft,
      length,
      1,
      1,
      cornerPaint,
    );

    _drawCorner(
      canvas,
      frame.topRight,
      length,
      -1,
      1,
      cornerPaint,
    );

    _drawCorner(
      canvas,
      frame.bottomLeft,
      length,
      1,
      -1,
      cornerPaint,
    );

    _drawCorner(
      canvas,
      frame.bottomRight,
      length,
      -1,
      -1,
      cornerPaint,
    );
  }

  void _drawCorner(
    Canvas canvas,
    Offset origin,
    double length,
    double dx,
    double dy,
    Paint paint,
  ) {
    canvas.drawLine(
      origin,
      origin.translate(length * dx, 0),
      paint,
    );

    canvas.drawLine(
      origin,
      origin.translate(0, length * dy),
      paint,
    );
  }

  @override
  bool shouldRepaint(
    covariant _ScanOverlayPainter oldDelegate,
  ) {
    return oldDelegate.frame != frame;
  }
}
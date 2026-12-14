import 'dart:math' as math;

import 'package:flutter/material.dart';

class LogoLoadingIndicator extends StatefulWidget {
  const LogoLoadingIndicator({
    super.key,
    this.size = 64,
    this.logoAsset = 'assets/logo/logo_tran.png',
    this.ringColor,
    this.strokeWidth = 2.5,
    this.logoPadding = 14,
  });

  final double size;

  final String logoAsset;

  final Color? ringColor;

  final double strokeWidth;

  final double logoPadding;

  @override
  State<LogoLoadingIndicator> createState() => _LogoLoadingIndicatorState();
}

class _LogoLoadingIndicatorState extends State<LogoLoadingIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.ringColor ?? const Color.fromARGB(255, 191, 202, 218);

    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          RotationTransition(
            turns: _controller,
            child: CustomPaint(
              size: Size.square(widget.size),
              painter: _RingPainter(
                color: color,
                strokeWidth: widget.strokeWidth,
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(widget.logoPadding),
            child: Image.asset(widget.logoAsset, fit: BoxFit.contain),
          ),
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({required this.color, required this.strokeWidth});

  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = (size.shortestSide - strokeWidth) / 2;

    // เส้นวงกลมจางๆ เป็นพื้นหลัง (track)
    final trackPaint = Paint()
      ..color = color.withValues(alpha: 0.15)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    canvas.drawCircle(center, radius, trackPaint);

    // ส่วนโค้งที่หมุน (arc) ให้ดูเหมือนกำลังโหลด
    final arcPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    const sweepAngle = math.pi * 1.2; // โค้งประมาณ 216 องศา
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      sweepAngle,
      false,
      arcPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.strokeWidth != strokeWidth;
  }
}

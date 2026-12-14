import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';

/// blob พื้นหลังแบบเบลอ ลอยขยับช้าๆ ต่อเนื่อง
Widget blob(double size, Color color) {
  return _AnimatedBlob(size: size, color: color);
}

class _AnimatedBlob extends StatefulWidget {
  final double size;
  final Color color;

  const _AnimatedBlob({required this.size, required this.color});

  @override
  State<_AnimatedBlob> createState() => _AnimatedBlobState();
}

class _AnimatedBlobState extends State<_AnimatedBlob>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final double _phase;

  @override
  void initState() {
    super.initState();
    // เฟสเริ่มต้นต่างกันต่อ blob แต่ละลูก กันไม่ให้ทุกลูกขยับพร้อมกันเป๊ะๆ
    final seed = Object.hash(widget.size, widget.color) & 0x7fffffff;
    _phase = (seed % 1000) / 1000 * 2 * math.pi;
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // ระยะขยับ ~12% ของขนาด blob — ลอยไปมาเบาๆ ไม่ล้นกรอบจนดูรก
    final amplitude = widget.size * 0.15;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final t = _controller.value * 2 * math.pi + _phase;
        final dx = math.sin(t) * amplitude;
        final dy = math.cos(t * 0.8) * amplitude;
        return Transform.translate(offset: Offset(dx, dy), child: child);
      },
      child: ImageFiltered(
        imageFilter: ImageFilter.blur(sigmaX: 40, sigmaY: 40),
        child: Container(
          width: widget.size,
          height: widget.size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                widget.color.withValues(alpha: 0.75),
                widget.color.withValues(alpha: 0.0),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

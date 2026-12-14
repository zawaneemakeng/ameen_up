import 'dart:math' as math;

import 'package:flutter/material.dart';

/// ลายน้ำโลโก้ขนาดใหญ่ วางจางๆ เป็นพื้นหลังตกแต่ง ลอยไปมาและเอียงเบาๆ ต่อเนื่อง
/// ตั้งใจให้ล้นขอบจอบางส่วน — ผู้เรียกต้องวางใน Stack ที่ clip ไว้
class LogoWatermark extends StatefulWidget {
  final double size;
  final double opacity;

  /// ปิดการขยับได้ (เช่นโลโก้เล็กในการ์ด)
  final bool animate;

  /// รูปโลโก้ — ค่าเริ่มต้นตัวสีจริงพื้นโปร่งใส; บนรูปถ่าย/พื้นเข้มใช้ logo_re.png (ตัว M U P สีขาว)
  final String asset;

  const LogoWatermark({
    super.key,
    required this.size,
    this.opacity = 0.12,
    this.animate = true,
    this.asset = 'assets/logo/logo_tran.png',
  });

  @override
  State<LogoWatermark> createState() => _LogoWatermarkState();
}

class _LogoWatermarkState extends State<LogoWatermark>
    with SingleTickerProviderStateMixin {
  // รอบช้าๆ — ให้รู้สึกว่ามีชีวิต แต่ไม่แย่งสายตาจากยอดเงิน
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 14),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncAnimation();
  }

  @override
  void didUpdateWidget(covariant LogoWatermark oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncAnimation();
  }

  /// เคารพการตั้งค่า "ลดการเคลื่อนไหว" ของเครื่อง
  void _syncAnimation() {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (widget.animate && !reduceMotion) {
      if (!_controller.isAnimating) _controller.repeat();
    } else {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final image = Opacity(
      opacity: widget.opacity,
      child: Image.asset(
        widget.asset,
        width: widget.size,
        height: widget.size,
        fit: BoxFit.contain,
        // decode ตามขนาดที่แสดงจริง — ไฟล์ต้นฉบับ ~1.9k px
        cacheWidth: (widget.size * MediaQuery.devicePixelRatioOf(context))
            .round(),
      ),
    );

    // ระยะลอย ~4% ของขนาด และเอียงไม่เกิน ~3 องศา
    final amplitude = widget.size * 0.04;
    const maxTilt = 3 * math.pi / 180;

    return IgnorePointer(
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _controller,
          child: image,
          builder: (context, child) {
            final t = _controller.value * 2 * math.pi;
            return Transform.translate(
              offset: Offset(math.sin(t) * amplitude, math.cos(t) * amplitude),
              child: Transform.rotate(
                angle: math.sin(t * 2) * maxTilt,
                child: child,
              ),
            );
          },
        ),
      ),
    );
  }
}

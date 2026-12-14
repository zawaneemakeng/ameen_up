import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// 1 ขั้นตอนของทัวร์สอนใช้งาน ชี้ที่ widget เดียว (ระบุด้วย [targetKey]) พร้อมข้อความอธิบาย
class CoachMarkStep {
  final GlobalKey targetKey;
  final String message;
  final IconData hintIcon;

  /// true (default) = เลื่อนจอไปหา target ก่อนโชว์ — false ถ้ารู้ว่าอยู่ในจอแน่นอน
  final bool autoScroll;

  /// ชดเชยตำแหน่งไอคอนมือ/พัลส์ เป็นรายขั้นตอน ปกติปล่อย Offset.zero ไว้
  final Offset handOffset;

  /// ชื่อ debug — log เฉพาะ kDebugMode ใช้ไล่ดูพิกัดจริงตอนตำแหน่งเพี้ยน
  final String debugLabel;

  const CoachMarkStep({
    required this.targetKey,
    required this.message,
    this.hintIcon = Icons.touch_app_outlined,
    this.autoScroll = true,
    this.handOffset = Offset.zero,
    this.debugLabel = '',
  });
}

/// Overlay สอนใช้งานหลายขั้นตอน ต้องวางผ่าน Positioned.fill ที่เป็นลูกโดยตรงของ Stack เท่านั้น
class CoachMarkOverlay extends StatefulWidget {
  final List<CoachMarkStep> steps;
  final VoidCallback onFinished;

  const CoachMarkOverlay({
    super.key,
    required this.steps,
    required this.onFinished,
  });

  @override
  State<CoachMarkOverlay> createState() => _CoachMarkOverlayState();
}

class _CoachMarkOverlayState extends State<CoachMarkOverlay>
    with SingleTickerProviderStateMixin {
  static const double _handIconSize = 28;
  static const double _handCirclePadding = 8;
  static const double _handTotalRadius =
      (_handIconSize / 2) + _handCirclePadding; // = 22

  late final AnimationController _pulseController;
  late final Animation<double> _pulse;

  int _stepIndex = 0;
  Rect? _spotlightRect;
  bool _isTransitioning = true;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 900),
      vsync: this,
    )..repeat(reverse: true);
    _pulse = Tween<double>(begin: 0.85, end: 1.15).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) => _goToStep(0));
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _goToStep(int index) async {
    if (index >= widget.steps.length) {
      widget.onFinished();
      return;
    }

    setState(() {
      _stepIndex = index;
      _isTransitioning = true;
      _spotlightRect = null;
    });

    final step = widget.steps[index];

    if (step.autoScroll) {
      final scrollContext = step.targetKey.currentContext;
      if (scrollContext != null) {
        await Scrollable.ensureVisible(
          scrollContext,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      }
    }

    if (!mounted) return;

    // รออีก 1 เฟรมก่อนวัดเสมอ กันเคส layout ของ target ยังไม่นิ่งตอนเปลี่ยน step
    await Future.delayed(Duration.zero);
    if (!mounted) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _measureTarget();
    });
  }

  void _measureTarget() {
    final step = widget.steps[_stepIndex];
    final renderObject = step.targetKey.currentContext?.findRenderObject();

    if (renderObject is! RenderBox || !renderObject.attached) {
      if (kDebugMode) {
        debugPrint(
          '[CoachMark] step "${step.debugLabel}" หา target ไม่เจอ (ไม่มี '
          'RenderBox/ยังไม่ attach) -> ข้ามไป step ถัดไป',
        );
      }
      _goToStep(_stepIndex + 1);
      return;
    }

    final topLeft = renderObject.localToGlobal(Offset.zero);
    final size = renderObject.size;
    final rect = (topLeft & size).inflate(6);

    if (kDebugMode) {
      debugPrint(
        '[CoachMark] step "${step.debugLabel}" วัดได้: '
        'topLeft=$topLeft size=$size -> rect=$rect',
      );
    }

    if (!mounted) return;
    setState(() {
      _spotlightRect = rect;
      _isTransitioning = false;
    });
  }

  void _next() => _goToStep(_stepIndex + 1);

  void _skipAll() => widget.onFinished();

  @override
  Widget build(BuildContext context) {
    final rect = _spotlightRect;

    // ห้ามใช้ Positioned ตรง root ของ build() ใช้ SizedBox.expand แทนเสมอ
    if (_isTransitioning || rect == null) {
      return SizedBox.expand(
        child: Container(color: Colors.black.withValues(alpha: 0.75)),
      );
    }

    final step = widget.steps[_stepIndex];
    final screenSize = MediaQuery.of(context).size;
    final isLastStep = _stepIndex == widget.steps.length - 1;
    final textBelow = rect.bottom + 180 < screenSize.height;

    // กล่องข้อความ: จัดชิดขอบตามตำแหน่งจริงของ target แนวนอน
    final targetCenterRatio = rect.center.dx / screenSize.width;
    final double? textLeft;
    final double? textRight;
    if (targetCenterRatio > 0.65) {
      textLeft = null;
      textRight = 16;
    } else if (targetCenterRatio < 0.35) {
      textLeft = 16;
      textRight = null;
    } else {
      textLeft = 24;
      textRight = 24;
    }
    final textMaxWidth = (textLeft != null && textRight != null)
        ? double.infinity
        : screenSize.width * 0.6;

    final handCenter = rect.center + step.handOffset;

    return SizedBox.expand(
      child: Stack(
        children: [
          CustomPaint(
            size: Size.infinite,
            painter: _SpotlightPainter(rect: rect),
          ),
          Positioned.fill(
            child: GestureDetector(
              onTap: _next,
              behavior: HitTestBehavior.translucent,
            ),
          ),
          Positioned(
            top: handCenter.dy - _handTotalRadius,
            left: handCenter.dx - _handTotalRadius,
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _pulse,
                builder: (context, child) =>
                    Transform.scale(scale: _pulse.value, child: child),
                child: Container(
                  padding: const EdgeInsets.all(_handCirclePadding),
                  decoration: const BoxDecoration(
                    color: Colors.black87,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    step.hintIcon,
                    color: Colors.white,
                    size: _handIconSize,
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: textLeft,
            right: textRight,
            top: textBelow ? rect.bottom + 16 : null,
            bottom: textBelow ? null : screenSize.height - rect.top + 16,
            child: Container(
              constraints: BoxConstraints(maxWidth: textMaxWidth),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    step.message,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(widget.steps.length, (i) {
                      final isActive = i == _stepIndex;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        width: isActive ? 16 : 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: isActive ? Colors.white : Colors.white38,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          foregroundColor: Theme.of(
                            context,
                          ).colorScheme.primary,
                          minimumSize: const Size(0, 52),
                        ),
                        onPressed: _skipAll,
                        child: const Text(
                          'ข้ามทั้งหมด',
                          style: TextStyle(color: Colors.white70),
                        ),
                      ),
                      const SizedBox(width: 8),
                      FilledButton(
                        onPressed: _next,
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(0, 52),
                          backgroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 10,
                          ),
                        ),
                        child: Text(
                          isLastStep ? 'เข้าใจแล้ว' : 'ถัดไป',
                          style: const TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// วาดชั้นมืดครึ่งโปร่งใสเต็มจอ แล้วเจาะรูสว่าง (มุมโค้ง) ตรงตำแหน่ง [rect]
class _SpotlightPainter extends CustomPainter {
  final Rect rect;
  const _SpotlightPainter({required this.rect});

  @override
  void paint(Canvas canvas, Size size) {
    final overlayPath = Path()
      ..addRect(Rect.fromLTWH(0, 0, size.width, size.height));
    final holePath = Path()
      ..addRRect(RRect.fromRectAndRadius(rect, const Radius.circular(16)));

    final finalPath = Path.combine(
      PathOperation.difference,
      overlayPath,
      holePath,
    );

    canvas.drawPath(
      finalPath,
      Paint()..color = Colors.black.withValues(alpha: 0.75),
    );

    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(16)),
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(covariant _SpotlightPainter oldDelegate) =>
      oldDelegate.rect != rect;
}

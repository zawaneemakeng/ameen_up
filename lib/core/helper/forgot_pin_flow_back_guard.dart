import 'package:ameenx/core/router/app_routes.dart';
import 'package:ameenx/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../di/injection.dart';
import '../storage/in_memory_session.dart';

/// กันปุ่ม back ของ flow "ลืมรหัส PIN"
///
/// แยกไฟล์จาก IdentityFlowBackGuard (flow ยืนยันตัวตนตอนสมัคร) เพราะปลายทาง
/// ตอนย้อนกลับคนละที่: อันนั้นออกไปหน้า Welcome ส่วนอันนี้ย้อนกลับไปหน้าใส่ PIN
/// ที่ push flow นี้ขึ้นมา
class ForgetPinFlowBackGuard extends StatelessWidget {
  final Widget child;

  /// เผื่อหน้านั้นมี resource ที่ต้องปิดเองก่อนออก (เช่น กล้องที่หน้าถ่ายรูป)
  final Future<void> Function()? onBeforeRestart;

  const ForgetPinFlowBackGuard({
    super.key,
    required this.child,
    this.onBeforeRestart,
  });

  Future<void> _confirmRestart(BuildContext context) async {
    // bottom sheet ทรงเดียวกับ _YearWheelSheet / idle_timeout_guard
    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.35),
      elevation: 0,
      isScrollControlled: true,
      useSafeArea: true,
      isDismissible:
          false, // แตะข้างนอกปิดไม่ได้ (แทน barrierDismissible: false เดิม)
      enableDrag: false, // ลากลงปิดไม่ได้เด็ดขาด (แทน PopScope เดิม)
      builder: (sheetContext) {
        return PopScope(
          canPop: false, // ปุ่ม back ของมือถือปิดไม่ได้เด็ดขาด
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 32),
            child: Material(
              color: Colors.white,
              elevation: 8,
              shadowColor: Colors.black.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(18),
              clipBehavior: Clip.antiAlias,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.replay_rounded,
                      size: 40,
                      color: AppColors.primary,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'ย้อนกลับ?',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 18,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'หากย้อนกลับ ระบบจะยกเลิกขั้นตอนลืมรหัส PIN ทั้งหมด\nและกลับไปหน้าใส่รหัส PIN',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton(
                            style: FilledButton.styleFrom(
                              minimumSize: const Size(0, 52),
                              backgroundColor: AppColors.divider,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                            onPressed: () =>
                                Navigator.of(sheetContext).pop(false),
                            child: const Text(
                              'ยกเลิก',
                              style: TextStyle(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w600,
                                fontSize: 16,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: FilledButton(
                            style: FilledButton.styleFrom(
                              minimumSize: const Size(0, 52),
                              backgroundColor: AppColors.primary.withValues(
                                alpha: 0.1,
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                            onPressed: () =>
                                Navigator.of(sheetContext).pop(true),
                            child: const Text(
                              'ย้อนกลับ',
                              style: TextStyle(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w600,
                                fontSize: 16,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );

    if (confirmed != true) return;

    await onBeforeRestart?.call(); // เช่น ปิดกล้องก่อนออกจากหน้าถ่ายรูป
    if (!context.mounted) return;

    // ✅ เคลียร์ token ของ forgot-pin flow เท่านั้น (คนละตัวกับ signup)
    getIt<InMemorySession>().clearForgotPinChain();

    // ย้อนกลับไปหน้าใส่ PIN ที่ push flow นี้ขึ้นมา โดยถอดหน้าของ flow ทิ้งรวดเดียว
    //
    // ⚠️ ห้ามใช้ go(pinEntry): หน้าใส่ PIN ถูก push ไว้แบบรอค่า bool กลับ
    // (push<bool> ทั่วทั้งแอป) go จะทับ stack จนเหลือหน้าเดียว แล้วตอนใส่ PIN
    // ผ่าน context.pop(true) จะไม่มีที่ให้ pop กลับ
    //
    // ⚠️ ห้ามวนลูป pop แล้วเช็ค path จาก GoRouter: GoRouterDelegate.pop() แค่
    // เรียก NavigatorState.pop() เฉยๆ match list ของ go_router อัปเดตทีหลัง
    // ตอน page ถูกถอดจริง ลูปจึงอ่านค่าเดิมซ้ำแล้ว pop จนหมด stack
    //
    // ใช้ popUntil ของ Navigator แทน — ชื่อ route มาจาก go_router ที่ตั้ง
    // settings.name = path ของ GoRoute ให้ทุกหน้า
    final navigator = Navigator.of(context, rootNavigator: true);

    var reachedPinEntry = false;
    navigator.popUntil((route) {
      final isPinEntry = route.settings.name == AppRoutes.pinEntry;
      // isFirst กันลูปไม่รู้จบ/ถอดหน้าสุดท้ายทิ้ง เผื่อไม่มีหน้าใส่ PIN ใน stack
      if (!isPinEntry && !route.isFirst) return false;
      reachedPinEntry = isPinEntry;
      return true;
    });

    // ไม่มีหน้าใส่ PIN อยู่ใน stack — เกิดได้ตอนกด "เริ่มขั้นตอนแรกใหม่"
    // ระหว่าง flow ซึ่งใช้ go(forgotPinIdCard) ทับ stack ไปแล้ว
    // กรณีนี้ไม่มีอะไรให้ย้อนกลับ ออกไปหน้า welcome เหมือนเดิม
    if (!reachedPinEntry) {
      if (!context.mounted) return;
      context.go(AppRoutes.welcome);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _confirmRestart(context);
      },
      child: child,
    );
  }
}

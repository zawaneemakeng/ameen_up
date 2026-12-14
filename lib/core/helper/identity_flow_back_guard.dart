import 'package:ameenx/core/router/app_routes.dart';
import 'package:ameenx/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../di/injection.dart';
import '../storage/in_memory_session.dart';

class IdentityFlowBackGuard extends StatelessWidget {
  final Widget child;

  /// เผื่อหน้านั้นมี resource ที่ต้องปิดเองก่อนออก (เช่น กล้องที่หน้าถ่ายรูป)
  final Future<void> Function()? onBeforeRestart;

  const IdentityFlowBackGuard({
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
                      'ต้องการย้อนกลับหรือไม่?',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 18,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'หากย้อนกลับ ระบบจะยกเลิกการยืนยันตัวตนทั้งหมด\nและกลับสู่หน้าแรก ต้องการดำเนินการต่อหรือไม่',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        // "ยกเลิก" สีเทาฝั่งซ้าย — กดแล้ว restart ทั้ง flow จริง เลยทำให้เด่นน้อยลง
                        Expanded(
                          child: FilledButton(
                            style: FilledButton.styleFrom(
                              minimumSize: const Size(0, 52),
                              backgroundColor: AppColors.divider,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                            onPressed: () =>
                                Navigator.of(sheetContext).pop(true),
                            child: const Text(
                              'ยกเลิกยืนยันตัวตน',
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontWeight: FontWeight.w500,
                                fontSize: 16,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        // "ทำต่อ" เป็นปุ่มหลัก (เขียว ฝั่งขวา) — แค่ปิด sheet ไม่มีผลอะไร
                        Expanded(
                          child: FilledButton(
                            style: FilledButton.styleFrom(
                              minimumSize: const Size(0, 52),
                              backgroundColor: AppColors.primary,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                            // pop(false) แค่ปิด sheet เฉยๆ ไม่ต้อง context.go(welcome)
                            onPressed: () =>
                                Navigator.of(sheetContext).pop(false),
                            child: const Text(
                              'ทำต่อ',
                              style: TextStyle(
                                color: Colors.white,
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

    // ล้าง token คั่นระหว่าง step ทิ้งทั้งหมด กัน state ค้าง
    getIt<InMemorySession>().clearIdentityChain();

    // go (ไม่ใช่ pop) เพื่อล้าง stack ที่ push สะสมมาทั้งหมด กันกด back ซ้ำแล้วโผล่ไปหน้า step อื่น
    //
    // ออกไป Welcome ไม่ใช่ restart ที่ step 1 — ปุ่มเขียนว่า "ยกเลิกยืนยันตัวตน"
    //
    // คนละพฤติกรรมกับ ForgetPinFlowBackGuard (forgot_pin_flow_back_guard.dart)
    // ที่ย้อนกลับไปหน้าใส่ PIN เพราะ flow ลืม PIN ถูก push มาจากหน้านั้น
    // ส่วน flow ยืนยันตัวตนไม่ได้มาจากไหน ออกไป Welcome อย่างเดียว
    context.go(AppRoutes.welcome);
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

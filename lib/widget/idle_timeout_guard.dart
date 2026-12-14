import 'dart:async';

import 'package:ameenx/core/di/injection.dart';
import 'package:ameenx/core/router/app_routes.dart';
import 'package:ameenx/core/storage/in_memory_session.dart';
import 'package:ameenx/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class IdleTimeoutGuard extends StatefulWidget {
  final Widget child;
  final Duration timeout;

  const IdleTimeoutGuard({
    super.key,
    required this.child,
    this.timeout = const Duration(seconds: 300),
  });

  @override
  State<IdleTimeoutGuard> createState() => _IdleTimeoutGuardState();
}

class _IdleTimeoutGuardState extends State<IdleTimeoutGuard>
    with WidgetsBindingObserver {
  Timer? _timer;
  bool _dialogShowing = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _resetTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      _timer?.cancel();
    } else if (state == AppLifecycleState.resumed) {
      // ถ้า dialog เด้งอยู่แล้วตอนสลับแอปกลับมา ไม่ต้อง reset timer ทับ
      if (!_dialogShowing) _resetTimer();
    }
  }

  void _resetTimer() {
    if (_dialogShowing) return; // dialog เด้งอยู่ ไม่ต้องนับใหม่ทับ
    _timer?.cancel();
    _timer = Timer(widget.timeout, _onIdleTimeout);
  }

  void _onIdleTimeout() {
    if (_dialogShowing || !mounted) return;
    _dialogShowing = true;

    // เคลียร์แค่ step_up_token ตามเดิม ไม่แตะ access_token/refresh_token
    getIt<InMemorySession>().clearStepUp();

    // ⚠️ ถ้ามี bottom sheet/dialog อื่นบังหน้านี้อยู่ (เช่น ใบเสร็จรายการ,
    // รายละเอียดหุ้น) ต้องปิดก่อน ไม่งั้น sheet เตือนนี้จะเด้งซ้อนทับของเดิม
    //
    // เช็คด้วย ModalRoute.isCurrent ของ "หน้านี้เอง" — ถ้ามีอะไรมาบังหน้านี้
    // (sheet/dialog ที่ถูก push ทับ) isCurrent จะเป็น false pop ครั้งเดียวก็พอ
    // เพราะรู้แน่ว่ามีแค่ตัวที่บังอยู่ ไม่แตะ route ของ GoRouter เลย
    //
    // ⚠️ เคยลองใช้ popUntil((route) => route is PageRoute) มาก่อน แต่ไปชน
    // กับ route ของ GoRouter จน context ของหน้านี้เสียไปด้วย — sheet เตือน
    // (ซึ่งสำคัญกว่า) ไม่ขึ้นเลย ห้ามกลับไปใช้ popUntil ไล่ type ของ route แบบนั้นอีก
    final ownRoute = ModalRoute.of(context);
    if (ownRoute != null && !ownRoute.isCurrent) {
      Navigator.of(context).pop();
    }

    // ⚠️ ใช้ bottom sheet ทรงเดียวกับ _YearWheelSheet ใน YearSelector
    showModalBottomSheet<void>(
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
                    Icon(
                      Icons.timer_off_outlined,
                      size: 40,
                      color: AppColors.primary,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'คุณไม่ได้ใช้งานเป็นเวลานาน',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 18,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'กรุณาใส่รหัส PIN อีกครั้งเพื่อใช้งานต่อ',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(0, 52),
                          backgroundColor: AppColors.primary,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        onPressed: () async {
                          Navigator.of(
                            sheetContext,
                          ).pop(); // ปิด sheet นี้เท่านั้น
                          _dialogShowing = false;

                          // ⚠️ push ตรงไปหน้า PIN แทน go เพื่อไม่เด้งผ่าน Welcome/Home
                          if (!mounted) return;
                          await context.push<bool>(AppRoutes.pinEntry);
                          // ไม่ต้องเช็ค return value — ไม่ผ่านก็แค่ยังไม่มี step_up_token
                          if (mounted) _resetTimer();
                        },
                        child: const Text(
                          'ตกลง',
                          style: TextStyle(
                            color: AppColors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) => _resetTimer(),
      child: widget.child,
    );
  }
}

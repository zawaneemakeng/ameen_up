import 'package:ameenx/core/router/app_router.dart';
import 'package:ameenx/core/theme/app_colors.dart';
import 'package:ameenx/core/theme/app_text_styles.dart';
import 'package:ameenx/core/update/app_upgrader.dart';
import 'package:flutter/material.dart';
import 'package:upgrader/upgrader.dart';

/// บังคับอัปเดต — มีเวอร์ชันใหม่บนสโตร์เมื่อไหร่ ปิดกั้นทั้งแอปจนกว่าจะอัปเดต
///
/// ⚠️ ปิดไม่ได้ทุกทาง: ไม่มีปุ่มปิด, แตะนอก sheet ไม่ปิด, ลากลงไม่ปิด,
/// ปุ่ม back ของ Android ก็ไม่ปิด (PopScope)
///
/// ⚠️ sheet ถูกเปิดบน Navigator ของ go_router (appRouter.routerDelegate.navigatorKey)
/// ไม่ใช่ context ของ widget นี้ — ดูเหตุผลที่ _navContext
class ForceUpdateGate extends StatefulWidget {
  final Widget child;

  const ForceUpdateGate({super.key, required this.child});

  @override
  State<ForceUpdateGate> createState() => _ForceUpdateGateState();
}

class _ForceUpdateGateState extends State<ForceUpdateGate>
    with WidgetsBindingObserver {
  bool _sheetOpen = false;
  int _navRetries = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// กลับเข้าแอปหลังไปสโตร์ -> เช็คใหม่ ถ้าอัปเดตแล้ว sheet จะปิดเอง
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _check();
  }

  /// ⚠️ ต้องใช้ context ของ Navigator ที่ go_router สร้าง ไม่ใช่ context ของ widget นี้
  ///
  /// builder ของ MaterialApp.router ถูกเรียก "เหนือ" Router (ดู WidgetsApp:
  /// builder(context, routing) โดย routing = Router.withConfig) ทำให้ context ที่
  /// ForceUpdateGate ได้รับไม่มี Navigator เป็น ancestor เลยแม้แต่ตัวเดียว
  /// showModalBottomSheet จึงโยน "No Navigator widget found" ทิ้งไปเงียบๆ
  /// ทั้งที่ upgrader ตอบ isUpdateAvailable: true แล้ว
  BuildContext? get _navContext =>
      appRouter.routerDelegate.navigatorKey.currentContext;

  Future<void> _check() async {
    bool outdated;
    try {
      await appUpgrader.initialize();
      outdated = appUpgrader.isUpdateAvailable();
    } catch (_) {
      // ยังไม่ publish ขึ้นสโตร์ / เน็ตมีปัญหา -> ห้ามปิดกั้นผู้ใช้เด็ดขาด
      // เพราะจะกลายเป็นแอปเปิดไม่ได้ทั้งที่ไม่มีอะไรให้อัปเดตจริง
      outdated = false;
    }
    if (!mounted) return;

    final navContext = _navContext;
    if (navContext == null) {
      // Navigator ของ go_router ยังไม่ถูก build (เฟรมแรกสุด) -> ลองใหม่เฟรมถัดไป
      if (outdated && _navRetries < 20) {
        _navRetries++;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _check();
        });
      }
      return;
    }
    if (!navContext.mounted) return;
    _navRetries = 0;

    if (outdated && !_sheetOpen) {
      _open(navContext);
    } else if (!outdated && _sheetOpen) {
      Navigator.of(navContext).pop();
      _sheetOpen = false;
    }
  }

  void _open(BuildContext navContext) {
    _sheetOpen = true;
    showModalBottomSheet<void>(
      context: navContext,
      // context นี้คือ Navigator ตัวนอกสุดของ go_router อยู่แล้ว
      useRootNavigator: false,
      isDismissible: false, // แตะนอก sheet ไม่ปิด
      enableDrag: false, // ลากลงไม่ปิด
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.55),
      builder: (_) => const _ForceUpdateSheet(),
    ).whenComplete(() => _sheetOpen = false);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class _ForceUpdateSheet extends StatelessWidget {
  const _ForceUpdateSheet();

  @override
  Widget build(BuildContext context) {
    final storeVersion = appUpgrader.currentAppStoreVersion;

    // canPop: false = ปุ่ม back ของ Android ปิด sheet ไม่ได้
    return PopScope(
      canPop: false,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            clipBehavior: Clip.antiAlias,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset(
                    'assets/icon/megaphone.png',
                    width: 96,
                    height: 96,
                  ),

                  const SizedBox(height: 16),
                  Text(
                    'มีเวอร์ชันใหม่พร้อมใช้งาน',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.s18.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    storeVersion == null
                        ? 'กรุณาอัปเดตเป็นเวอร์ชันล่าสุดเพื่อใช้งานต่อ'
                        : 'กรุณาอัปเดตเป็นเวอร์ชัน $storeVersion เพื่อใช้งานต่อ',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.s14.copyWith(
                      color: AppColors.textSecondary,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, 52),
                        backgroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      onPressed: appUpgrader.sendUserToAppStore,
                      child: Text(
                        'อัปเดตเลย',
                        style: AppTextStyles.s16.copyWith(
                          color: AppColors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

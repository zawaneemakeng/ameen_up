import 'package:ameenx/core/network/connection_error_kind.dart';
import 'package:ameenx/core/router/app_router.dart';
import 'package:ameenx/core/router/app_routes.dart';
import 'package:ameenx/core/theme/app_colors.dart';
import 'package:ameenx/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';

/// ข้อความตามสาเหตุ — สิ่งที่ผู้ใช้ต้องทำต่อไม่เหมือนกัน จึงห้ามใช้ข้อความเดียวกันทุกเคส
/// (เน็ตตัวเอง / รอระบบกลับมา / แจ้งสหกรณ์)
({String title, String message}) _textsFor(
  ConnectionErrorKind kind,
  bool hasRetry,
) => switch (kind) {
  ConnectionErrorKind.offline => (
    title: 'เชื่อมต่ออินเทอร์เน็ตไม่ได้',
    message: hasRetry
        ? 'กรุณาตรวจสอบการเชื่อมต่อของคุณ \nแล้วลองใหม่อีกครั้ง'
        : 'กรุณาตรวจสอบการเชื่อมต่อของคุณ \nแล้วเปิดแอปใหม่อีกครั้ง',
  ),
  // ไม่มีสองแบบเหมือน kind อื่น — ปิดปรับปรุงบังคับปุ่ม "รับทราบ" ที่ไม่มี retry เสมอ
  // (ดู isMaintenance ใน showConnectionErrorDialog) hasRetry จึงเป็น false ตลอด
  // ข้อความจึงเขียนแบบ "ไว้ค่อยกลับมาใหม่" ไม่ใช่ "กดลองใหม่"
  ConnectionErrorKind.maintenance => (
    title: 'ขออภัย ไม่สามารถใช้งานได้ในขณะนี้',
    message: 'แอปปิดปรับปรุงชั่วคราว \nกรุณาลองใหม่อีกครั้งในภายหลัง',
  ),
  ConnectionErrorKind.serverError => (
    title: 'เกิดเหตุขัดข้องชั่วคราว',
    message: hasRetry
        ? 'กรุณาลองใหม่อีกครั้ง \nหากยังไม่ได้ กรุณาติดต่อสหกรณ์'
        : 'กรุณาเปิดแอปใหม่อีกครั้ง \nหากยังไม่ได้ กรุณาติดต่อสหกรณ์',
  ),
};

// ⚠️ ตัวกันซ้ำระดับโมดูล — ตอน server ดับ request หลายตัวพังพร้อมกัน และ dialog
// ถูกเรียกจากคนละที่ (SplashPage เรียกเอง + listener กลางใน app.dart) เคยได้ซ้อนกัน 2 ใบ
//
// ⚠️ ห้ามใช้กติกา "ใครมาก่อนได้ก่อน" เฉยๆ — ใบที่ไม่มี onRetry มีปุ่มเดียวคือ "ตกลง"
// ซึ่งเด้งกลับหน้า welcome ถ้ามันมาก่อนแล้วบังใบของ Splash ผู้ใช้จะถูกพากลับไปเริ่มใหม่
// ทั้งที่ Splash มีปุ่ม "ลองใหม่" ให้อยู่ ใบที่มี retry จึงต้องแทนที่ใบที่ไม่มีได้เสมอ
bool _isShowing = false;
bool _showingHasRetry = false;
BuildContext? _showingSheetContext;
int _showToken = 0;

/// ⚠️ กันอาการ "กดรับทราบแล้วเหมือนไม่มีอะไรเกิดขึ้น" — พอปิด sheet แล้วเด้งไป
/// welcome, Intro ยิง member/me + home-background ทันทีตอน build
/// (ดู intro.dart) ตอน server ปิดปรับปรุงมันพังทั้งคู่ -> interceptor ส่ง
/// event -> dialog ใบใหม่เด้งทับภายในเสี้ยววินาที ผู้ใช้จึงเห็นเหมือนปุ่มกดไม่ติด
///
/// หน่วงเฉพาะใบที่ "ไม่มีปุ่มลองใหม่" (ใบ auto ที่มาจาก interceptor) — ใบที่ผู้ใช้
/// กดลองใหม่เองจาก Splash ยังเด้งได้ทันทีตามปกติ
DateTime? _suppressAutoUntil;

/// 502/503 ตอบกลับเร็ว (server ยังอยู่ แค่ปิดปรับปรุง) 5 วินาทีจึงพอคลุม request
/// ชุดที่ Intro ยิงตอนเปิดหน้า
const Duration _acknowledgeCooldown = Duration(seconds: 5);

/// เคลียร์ state ระดับโมดูลให้แต่ละเทสต์เริ่มจากศูนย์ (production ไม่ต้องเรียก)
@visibleForTesting
void resetConnectionErrorDialogState() {
  _isShowing = false;
  _showingHasRetry = false;
  _showingSheetContext = null;
  _showToken = 0;
  _suppressAutoUntil = null;
}

Future<void> showConnectionErrorDialog(
  BuildContext context, {
  VoidCallback? onRetry,
  ConnectionErrorKind kind = ConnectionErrorKind.maintenance,
}) {
  // ⚠️ ปิดปรับปรุง = กดลองใหม่ไปก็ไม่ช่วยอะไร ระบบยังไม่กลับมาอยู่ดี จึงบังคับเป็น
  // ปุ่ม "รับทราบ" ที่พากลับหน้า welcome ไม่ว่าผู้เรียกจะส่ง onRetry มาหรือไม่ —
  // ต้องคิดค่านี้ก่อนตัวกันซ้ำข้างล่าง เพราะมันใช้ hasRetry ตัดสินว่าใบไหนสำคัญกว่า
  final isMaintenance = kind == ConnectionErrorKind.maintenance;
  final hasRetry = onRetry != null && !isMaintenance;

  // เพิ่งกดรับทราบไป -> ใบ auto ที่ตามมาติดๆ คือ request ของหน้าใหม่ที่พังตามกัน
  // ไม่ใช่เหตุการณ์ใหม่ที่ผู้ใช้ต้องรู้ซ้ำ
  final suppressUntil = _suppressAutoUntil;
  if (!hasRetry &&
      suppressUntil != null &&
      DateTime.now().isBefore(suppressUntil)) {
    return Future<void>.value();
  }

  if (_isShowing) {
    // ใบที่โชว์อยู่ดีกว่าหรือเท่ากัน -> ไม่ต้องเปิดซ้อน
    if (!hasRetry || _showingHasRetry) return Future<void>.value();

    // ใบใหม่มี retry แต่ใบเดิมไม่มี -> ปิดใบเดิมทิ้งแล้วเปิดใบใหม่แทน
    final previous = _showingSheetContext;
    if (previous != null && previous.mounted) Navigator.of(previous).pop();
  }

  // token กันเคสสลับใบ: whenComplete ของใบเก่าจะวิ่งหลังใบใหม่ตั้งค่าไปแล้ว
  // ถ้าไม่เช็ค token มันจะไปล้างสถานะของใบใหม่ทิ้ง
  final token = ++_showToken;
  _isShowing = true;
  _showingHasRetry = hasRetry;

  final texts = _textsFor(kind, hasRetry);

  return showModalBottomSheet<void>(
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
      // เก็บไว้เผื่อต้องปิดใบนี้ทิ้งเพื่อเปิดใบที่มีปุ่ม "ลองใหม่" แทน
      _showingSheetContext = sheetContext;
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
                  Image.asset(
                    'assets/image/server-down.png',
                    width: 50,
                    height: 50,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    texts.title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    texts.message,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.s12.copyWith(
                      color: AppColors.textSecondary,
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
                      onPressed: () {
                        if (hasRetry) {
                          Navigator.of(sheetContext).pop();
                          onRetry.call();
                          return;
                        }

                        // ⚠️ ใบที่ไม่มีปุ่มลองใหม่ ("รับทราบ" ของเคสปิดปรับปรุง และ
                        // "ตกลง" ของเคสอื่น) เคยสั่ง SystemNavigator.pop() ปิดแอปทิ้ง
                        // ซึ่งบน iOS ไม่ทำอะไรเลย — sheet ก็ปิดไม่ได้ด้วย (isDismissible
                        // false + canPop false) ปุ่มจึงเหมือนกดไม่ติด ผู้ใช้ติดค้างคา
                        // dialog ทางเดียวคือ kill แอปเอง
                        //
                        // ปิด sheet แล้วพากลับหน้า welcome แทน — เป็นหน้าเริ่มต้นที่ไม่ต้อง
                        // มี session ผู้ใช้กดเริ่มใหม่ได้เองเมื่อระบบ/เน็ตกลับมา
                        _suppressAutoUntil = DateTime.now().add(
                          _acknowledgeCooldown,
                        );
                        Navigator.of(sheetContext, rootNavigator: true).pop();
                        // รอให้ sheet ปิดจริงก่อนสลับ route — pattern เดียวกับ
                        // splash_page.dart ที่เคยเจอปัญหา dialog ผูกกับ context
                        // ที่กำลังถูกทิ้ง
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          appRouter.go(AppRoutes.welcome);
                        });
                      },
                      child: Text(
                        hasRetry
                            ? 'ลองใหม่'
                            : isMaintenance
                            ? 'รับทราบ'
                            : 'ตกลง',
                        style: const TextStyle(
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
  ).whenComplete(() {
    // ใบที่ถูกแทนที่ไปแล้วห้ามล้างสถานะของใบที่มาแทน
    if (_showToken != token) return;
    _isShowing = false;
    _showingHasRetry = false;
    _showingSheetContext = null;
  });
}

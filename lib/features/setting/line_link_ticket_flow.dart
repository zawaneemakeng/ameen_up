import 'package:ameenx/core/di/injection.dart';
import 'package:ameenx/core/error/auth_exceptions.dart';
import 'package:ameenx/core/router/app_routes.dart';
import 'package:ameenx/core/router/step_up_navigation.dart';
import 'package:ameenx/data/models/line_link_models.dart';
import 'package:ameenx/features/setting/domain/repo/line_link_repository.dart';
import 'package:ameenx/widget/app_action_sheet.dart';
import 'package:ameenx/widget/app_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// ปลายทางของ deep link `ameenx://line-link?t=<ticket>` — ยืนยัน -> PIN -> ผูก -> บอกผล
///
/// ⚠️ ห้ามผูกให้เงียบๆ โดยไม่ถาม ผู้ใช้อาจกดลิงก์ที่คนอื่นส่งต่อมาในแชท การผูกคือการ
/// ยอมให้บัญชี LINE นั้นได้รับการแจ้งเตือนความเคลื่อนไหวของบัญชีสมาชิกนี้
Future<void> handleLineLinkTicket(BuildContext context, String ticket) async {
  final confirmed = await showAppActionSheet(
    context,
    icon: Icons.link_rounded,
    title: 'เชื่อมต่อ LINE',
    message:
        'ยืนยันการเชื่อมบัญชี LINE ที่คุณกดปุ่มลงทะเบียนไว้ '
        'เข้ากับบัญชีสมาชิกนี้\n\n'
        'หลังเชื่อมแล้วสหกรณ์จะแจ้งความเคลื่อนไหวไปที่ LINE ของคุณ',
    confirmLabel: 'เชื่อมต่อ',
    cancelLabel: 'ไม่ใช่ตอนนี้',
  );
  if (confirmed != true || !context.mounted) return;

  // ผูกช่องทางภายนอกเข้าบัญชี = เรื่อง sensitive ขอ PIN ก่อนเหมือนเมนูการเงินอื่น
  // (เพิ่งผ่าน PIN มาจากหน้า Home จะไม่ถูกถามซ้ำ — ดู ensureStepUp)
  final unlocked = await ensureStepUp(context);
  if (!unlocked || !context.mounted) return;

  LineLinkClaimResult result;
  try {
    result = await getIt<LineLinkRepository>().claim(ticket);
  } on AppException catch (e) {
    if (context.mounted) {
      showAppSnackBar(context, message: e.message, type: AppSnackBarType.error);
    }
    return;
  } catch (_) {
    if (context.mounted) {
      showAppSnackBar(
        context,
        message: 'เชื่อมต่อ LINE ไม่สำเร็จ กรุณาลองใหม่',
        type: AppSnackBarType.error,
      );
    }
    return;
  }

  if (!context.mounted) return;

  if (!result.linked) {
    showAppSnackBar(
      context,
      message: _failureMessage(result.reason),
      type: AppSnackBarType.error,
    );
    return;
  }

  final name = result.lineDisplayName;
  showAppSnackBar(
    context,
    message: name == null
        ? 'เชื่อมต่อ LINE สำเร็จแล้ว'
        : 'เชื่อมต่อ LINE ของ $name สำเร็จแล้ว',
    type: AppSnackBarType.success,
  );

  // พาไปหน้าตั้งค่า LINE ให้เห็นสถานะจริงที่เพิ่งเปลี่ยน ไม่ใช่เชื่อว่าสำเร็จจาก snackbar อย่างเดียว
  context.push(AppRoutes.lineLink);
}

/// ตั๋วใช้ไม่ได้ไม่ใช่ error ของระบบ — บอกให้ตรงว่าต้องทำอะไรต่อ
String _failureMessage(String reason) => switch (reason) {
  'expired' => 'ลิงก์หมดอายุแล้ว กรุณากดปุ่ม "ลงทะเบียน" ใน LINE ใหม่อีกครั้ง',
  'used' => 'ลิงก์นี้ถูกใช้ไปแล้ว กรุณากดปุ่ม "ลงทะเบียน" ใน LINE ใหม่อีกครั้ง',
  _ => 'ลิงก์ไม่ถูกต้อง กรุณากดปุ่ม "ลงทะเบียน" ใน LINE ใหม่อีกครั้ง',
};

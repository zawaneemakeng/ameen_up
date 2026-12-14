import 'package:ameenx/core/di/injection.dart';
import 'package:ameenx/core/router/app_routes.dart';
import 'package:ameenx/features/verify_identity/domain/repositories/auth_repository.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// เรียกอันนี้แทน context.push(routePath) ตรงๆ ทุกครั้งที่จะเข้าเมนู sensitive — ถ้ามี step_up_token ที่ยังไม่หมดอายุ เข้าเมนูตรงๆ เลย ไม่ถาม PIN ซ้ำ
Future<void> stepUpNavigation(BuildContext context, String routePath) async {
  final authRepository = getIt<AuthRepository>();

  if (authRepository.hasValidStepUp) {
    context.push(routePath);
    return;
  }

  final stepUpSuccess = await context.push<bool>(AppRoutes.pinEntry);
  if (!context.mounted) return;

  if (stepUpSuccess == true) {
    context.push(routePath);
  }
}

/// ⚠️ กันเคส widget หลายตัวเรียก ensureStepUp() พร้อมกันแล้ว push หน้า PIN ซ้อนกัน — ใช้ Future ตัวเดียวร่วมกัน
Future<bool>? _pendingStepUp;

/// เช็ค + ขอ step-up ถ้าจำเป็น คืน true ถ้าพร้อมเข้าเมนู sensitive ได้แล้ว (ไม่ navigate เอง)
Future<bool> ensureStepUp(BuildContext context) async {
  final authRepository = getIt<AuthRepository>();

  if (authRepository.hasValidStepUp) return true;

  // มี widget อื่นกำลังขอ step-up ค้างอยู่แล้ว -> รอผลจากคำขอเดิมแทน
  if (_pendingStepUp != null) {
    return _pendingStepUp!;
  }

  final future = _requestStepUp(context);
  _pendingStepUp = future;
  try {
    return await future;
  } finally {
    _pendingStepUp = null; // เคลียร์เสมอ ไม่ว่าจะสำเร็จ/ล้มเหลว/error
  }
}

Future<bool> _requestStepUp(BuildContext context) async {
  final stepUpSuccess = await context.push<bool>(AppRoutes.pinEntry);
  if (!context.mounted) return false;
  return stepUpSuccess == true;
}

/// ใช้กับหน้าที่ navigate แบบ push route ปกติ (ไม่ใช่ IndexedStack/BottomNav)
Future<void> navigateToSensitiveMenu(
  BuildContext context,
  String routePath,
) async {
  final unlocked = await ensureStepUp(context);
  if (unlocked && context.mounted) {
    context.push(routePath);
  }
}

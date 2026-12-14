import 'package:ameenx/core/error/auth_exceptions.dart';
import 'package:dio/dio.dart';

extension DioConnectionErrorX on DioException {
  bool get isConnectionError =>
      type == DioExceptionType.connectionTimeout ||
      type == DioExceptionType.receiveTimeout ||
      type == DioExceptionType.sendTimeout ||
      type == DioExceptionType.connectionError;
}

/// nginx/proxy ตอบแทนเองเมื่อ app ข้างหลังล่มหรือปิดปรับปรุง — ลองใหม่ทีหลังหายเอง
const _maintenanceStatuses = {502, 503, 504};

extension DioFailureX on DioException {
  bool get isServerMaintenance =>
      _maintenanceStatuses.contains(response?.statusCode);

  /// status ที่ service ไม่ได้ดักเอง — 500 เป็นหลัก รวม 404/4xx ที่ไม่มีความหมายเฉพาะ
  bool get isServerError =>
      response?.statusCode != null && !isServerMaintenance;

  /// บรรทัดสุดท้ายของ _mapError() หลังเช็ค status เฉพาะทางของตัวเองแล้ว
  ///
  /// ⚠️ service ที่ status กลุ่มนี้มีความหมายเฉพาะ (เช่น /line-link/create-code ใช้
  /// 503 = ยังไม่ตั้งค่า LINE) ต้องเช็คเองก่อน ไม่งั้นโดนกลืนเป็น "ปิดปรับปรุง"
  /// ทั้งที่กดใหม่กี่รอบก็ไม่หาย
  AppException get commonFailure {
    if (isConnectionError) return const NetworkException();
    if (isServerMaintenance) return const ServerMaintenanceException();
    if (isServerError) return const ServerErrorException();
    return const UnknownAppException(); // parse พัง / cancel / ไม่รู้จัก
  }
}

extension DioRateLimitX on DioException {
  /// แปลง 429 เป็น [RateLimitedException] โดยอ่านเวลารอจาก header `Retry-After`
  ///
  /// server ส่งมาเป็นจำนวนวินาทีเสมอ (headers_enabled=True ใน app/core/rate_limit.py)
  /// อ่านไม่ได้ก็ fallback 60 วิ — RATE_LIMIT_* ทุกตัวเป็นรายนาที รอ 60 วิปลอดภัยเสมอ
  RateLimitedException get rateLimited {
    final raw = response?.headers.value('retry-after');
    final seconds = int.tryParse(raw ?? '');

    // กันค่าเพี้ยน — ทุก limit เป็นรายนาที ไม่ควรเกิน 60
    final safe = (seconds == null || seconds <= 0 || seconds > 60)
        ? 60
        : seconds;
    return RateLimitedException.after(Duration(seconds: safe));
  }
}

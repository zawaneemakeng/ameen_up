import 'dart:async';

import 'package:injectable/injectable.dart';

/// สาเหตุที่ session หมดไป แยกไว้ให้ UI โชว์ข้อความถูกต้องตามจริง
enum SessionExpiredReason {
  /// refresh_token หมดอายุตามเวลาปกติ (ไม่เกี่ยวกับอุปกรณ์อื่น)
  expired,

  /// token ไม่ถูกต้อง/ไม่พบในระบบ (เช่น เคสทั่วไปที่ไม่เข้า 2 เคสบน)
  invalid,

  /// กรอก PIN ผิดครบ 5 ครั้งติดต่อกัน — backend เคลียร์ token ทั้งหมด บังคับยืนยันตัวตนใหม่
  pinLocked,
}

/// Interceptor ไม่สั่ง navigate ตรงๆ ส่ง event ให้ bloc บนสุด listen แล้วเคลียร์ storage + เด้งไปหน้า verify-identity
@singleton
class SessionExpiredNotifier {
  final _controller = StreamController<SessionExpiredReason>.broadcast();

  Stream<SessionExpiredReason> get onSessionExpired => _controller.stream;

  void notifySessionExpired(SessionExpiredReason reason) {
    if (!_controller.isClosed) _controller.add(reason);
  }

  void dispose() => _controller.close();
}

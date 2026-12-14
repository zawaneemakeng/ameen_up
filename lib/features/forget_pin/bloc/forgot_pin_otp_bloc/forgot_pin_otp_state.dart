part of 'forgot_pin_otp_bloc.dart';

sealed class ForgotPinOtpState extends Equatable {
  const ForgotPinOtpState();
  @override
  List<Object?> get props => [];
}

class ForgotPinOtpInitial extends ForgotPinOtpState {
  const ForgotPinOtpInitial();
}

/// กำลังสั่ง SMS gateway ส่งรหัส (ยังกรอกไม่ได้)
class ForgotPinOtpSending extends ForgotPinOtpState {
  const ForgotPinOtpSending();
}

/// ส่งรหัสสำเร็จ พร้อมให้กรอก — [expiresIn] เอาไปตั้งนาฬิกานับถอยหลัง
///
/// ⚠️ มี [_ts] เพื่อให้ Equatable มองว่าเป็นคนละ state ทุกครั้งที่ขอรหัสใหม่
/// ไม่งั้นกดส่งใหม่แล้วได้ค่าเดิมเป๊ะ นาฬิกาจะไม่รีเซ็ต
class ForgotPinOtpReady extends ForgotPinOtpState {
  final String phoneMasked;
  final int expiresIn;
  final DateTime _ts;

  ForgotPinOtpReady({required this.phoneMasked, required this.expiresIn})
    : _ts = DateTime.now();

  @override
  List<Object?> get props => [phoneMasked, expiresIn, _ts];
}

/// สั่งส่งรหัสไม่สำเร็จ (gateway ล่ม/เน็ตหลุด) — ไม่นับเป็นการกรอกผิด กดส่งใหม่ได้เลย
class ForgotPinOtpSendFailure extends ForgotPinOtpState {
  final String message;

  /// มีค่า = ติด rate limit — หน้าจอต้องกันไม่ให้กดส่งใหม่จนกว่าจะครบเวลานี้
  final Duration? retryAfter;

  final DateTime _ts;

  ForgotPinOtpSendFailure(this.message, {this.retryAfter})
    : _ts = DateTime.now();

  @override
  List<Object?> get props => [message, retryAfter, _ts];
}

/// กำลังตรวจรหัสที่กรอกกับ gateway
class ForgotPinOtpLoading extends ForgotPinOtpState {
  const ForgotPinOtpLoading();
}

class ForgotPinOtpSuccess extends ForgotPinOtpState {
  final String provisionToken;
  const ForgotPinOtpSuccess(this.provisionToken);

  @override
  List<Object?> get props => [provisionToken];
}

/// รหัสหมดอายุ/ถูกใช้ไปแล้ว — ต้องกดขอรหัสใหม่ ไม่นับเป็นการกรอกผิด
class ForgotPinOtpExpired extends ForgotPinOtpState {
  final String message;
  final DateTime _ts;

  ForgotPinOtpExpired(this.message) : _ts = DateTime.now();

  @override
  List<Object?> get props => [message, _ts];
}

class ForgotPinOtpFailure extends ForgotPinOtpState {
  final String message;

  /// true เมื่อผิดครบ 3 ครั้ง หรือ token หมดอายุ ต้องกลับไป step A ใหม่
  final bool mustRestartFlow;

  /// มีค่า = ติด rate limit ให้หน้าจอนับถอยหลังแล้วปิดปุ่มไว้จนครบ (ไม่ใช่การกรอกผิด)
  final Duration? retryAfter;

  const ForgotPinOtpFailure(
    this.message, {
    this.mustRestartFlow = false,
    this.retryAfter,
  });

  @override
  List<Object?> get props => [message, mustRestartFlow, retryAfter];
}

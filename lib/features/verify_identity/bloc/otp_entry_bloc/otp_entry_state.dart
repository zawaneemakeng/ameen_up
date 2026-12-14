part of 'otp_entry_bloc.dart';

sealed class OtpEntryState extends Equatable {
  const OtpEntryState();
  @override
  List<Object?> get props => [];
}

class OtpEntryInitial extends OtpEntryState {
  const OtpEntryInitial();
}

/// กำลังสั่ง SMS gateway ส่งรหัส (ยังกรอกไม่ได้)
class OtpEntrySending extends OtpEntryState {
  const OtpEntrySending();
}

/// ส่งรหัสสำเร็จ พร้อมให้กรอก — [expiresIn] เอาไปตั้งนาฬิกานับถอยหลัง
///
/// ⚠️ มี [_ts] เพื่อให้ Equatable มองว่าเป็นคนละ state ทุกครั้งที่ขอรหัสใหม่ (ต่อให้
/// phoneMasked/expiresIn เท่าเดิมเป๊ะ) ไม่งั้นกดส่งใหม่แล้วนาฬิกาไม่รีเซ็ต
class OtpEntryReady extends OtpEntryState {
  final String phoneMasked;
  final int expiresIn;
  final DateTime _ts;

  OtpEntryReady({required this.phoneMasked, required this.expiresIn})
    : _ts = DateTime.now();

  @override
  List<Object?> get props => [phoneMasked, expiresIn, _ts];
}

/// สั่งส่งรหัสไม่สำเร็จ (gateway ล่ม/เน็ตหลุด) — ไม่นับเป็นการกรอกผิด กดส่งใหม่ได้เลย
class OtpEntrySendFailure extends OtpEntryState {
  final String message;

  /// มีค่า = ติด rate limit — หน้าจอต้องกันไม่ให้กดส่งใหม่จนกว่าจะครบเวลานี้
  final Duration? retryAfter;

  final DateTime _ts;

  OtpEntrySendFailure(this.message, {this.retryAfter}) : _ts = DateTime.now();

  @override
  List<Object?> get props => [message, retryAfter, _ts];
}

/// กำลังตรวจรหัสที่กรอกกับ gateway
class OtpEntryLoading extends OtpEntryState {
  const OtpEntryLoading();
}

class OtpEntrySuccess extends OtpEntryState {
  final String provisionToken;
  final bool isNewUser;

  const OtpEntrySuccess({
    required this.provisionToken,
    required this.isNewUser,
  });

  @override
  List<Object?> get props => [provisionToken, isNewUser];
}

/// รหัสหมดอายุ/ถูกใช้ไปแล้ว — ต้องกดขอรหัสใหม่ ไม่นับเป็นการกรอกผิด
class OtpEntryExpired extends OtpEntryState {
  final String message;
  final DateTime _ts;

  OtpEntryExpired(this.message) : _ts = DateTime.now();

  @override
  List<Object?> get props => [message, _ts];
}

class OtpEntryFailure extends OtpEntryState {
  final String message;

  /// true เมื่อผิดครบ 3 ครั้ง หรือ token หมดอายุ ต้องกลับไป step 1 ใหม่
  final bool mustRestartFlow;

  /// มีค่า = ติด rate limit ให้หน้าจอนับถอยหลังแล้วปิดปุ่มไว้จนครบ (ไม่ใช่การกรอกผิด)
  final Duration? retryAfter;

  const OtpEntryFailure(
    this.message, {
    this.mustRestartFlow = false,
    this.retryAfter,
  });

  @override
  List<Object?> get props => [message, mustRestartFlow, retryAfter];
}

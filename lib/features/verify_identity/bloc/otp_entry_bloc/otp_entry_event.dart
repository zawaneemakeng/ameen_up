part of 'otp_entry_bloc.dart';

sealed class OtpEntryEvent extends Equatable {
  const OtpEntryEvent();
  @override
  List<Object?> get props => [];
}

/// สั่งส่ง OTP — ยิงตอนเข้าหน้าครั้งแรก และตอนกด "ส่งรหัสใหม่"
class OtpRequested extends OtpEntryEvent {
  const OtpRequested();
}

class OtpSubmitted extends OtpEntryEvent {
  final String otp;
  const OtpSubmitted(this.otp);

  @override
  List<Object?> get props => [otp];
}

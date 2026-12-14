part of 'forgot_pin_otp_bloc.dart';

sealed class ForgotPinOtpEvent extends Equatable {
  const ForgotPinOtpEvent();
  @override
  List<Object?> get props => [];
}

/// สั่งส่ง OTP — ยิงตอนเข้าหน้าครั้งแรก และตอนกด "ส่งรหัสใหม่"
class ForgotPinOtpRequested extends ForgotPinOtpEvent {
  const ForgotPinOtpRequested();
}

class ForgotPinOtpSubmitted extends ForgotPinOtpEvent {
  final String otp;
  const ForgotPinOtpSubmitted(this.otp);

  @override
  List<Object?> get props => [otp];
}

part of 'forgot_pin_idcard_bloc.dart';

sealed class ForgotPinIdCardState extends Equatable {
  const ForgotPinIdCardState();
  @override
  List<Object?> get props => [];
}

class ForgotPinIdCardInitial extends ForgotPinIdCardState {
  const ForgotPinIdCardInitial();
}

class ForgotPinIdCardLoading extends ForgotPinIdCardState {
  const ForgotPinIdCardLoading();
}

class ForgotPinIdCardSuccess extends ForgotPinIdCardState {
  const ForgotPinIdCardSuccess();
}

class ForgotPinIdCardFailure extends ForgotPinIdCardState {
  final String message;

  /// มีค่า = ติด rate limit ให้หน้าจอนับถอยหลังแล้วปิดปุ่มไว้จนครบ (ไม่ใช่การกรอกผิด)
  final Duration? retryAfter;

  const ForgotPinIdCardFailure(this.message, {this.retryAfter});

  @override
  List<Object?> get props => [message, retryAfter];
}

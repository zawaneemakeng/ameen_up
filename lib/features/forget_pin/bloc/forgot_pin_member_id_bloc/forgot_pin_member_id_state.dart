part of 'forgot_pin_member_id_bloc.dart';

sealed class ForgotPinMemberIdState extends Equatable {
  const ForgotPinMemberIdState();
  @override
  List<Object?> get props => [];
}

class ForgotPinMemberIdInitial extends ForgotPinMemberIdState {
  const ForgotPinMemberIdInitial();
}

class ForgotPinMemberIdLoading extends ForgotPinMemberIdState {
  const ForgotPinMemberIdLoading();
}

class ForgotPinMemberIdSuccess extends ForgotPinMemberIdState {
  const ForgotPinMemberIdSuccess();
}

class ForgotPinMemberIdFailure extends ForgotPinMemberIdState {
  final String message;

  /// true เมื่อ forgot_pin_id_card_token หมดอายุ/ไม่ถูกต้อง -> ต้องกลับ step A ใหม่
  final bool mustRestartFlow;

  /// มีค่า = ติด rate limit ให้หน้าจอนับถอยหลังแล้วปิดปุ่มไว้จนครบ (ไม่ใช่การกรอกผิด)
  final Duration? retryAfter;

  const ForgotPinMemberIdFailure(
    this.message, {
    this.mustRestartFlow = false,
    this.retryAfter,
  });

  @override
  List<Object?> get props => [message, mustRestartFlow, retryAfter];
}

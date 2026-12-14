part of 'forgot_pin_idcard_bloc.dart';

sealed class ForgotPinIdCardEvent extends Equatable {
  const ForgotPinIdCardEvent();
  @override
  List<Object?> get props => [];
}

class ForgotPinIdCardSubmitted extends ForgotPinIdCardEvent {
  final String idCard;
  const ForgotPinIdCardSubmitted(this.idCard);
  @override
  List<Object?> get props => [idCard];
}

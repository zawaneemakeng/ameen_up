part of 'forgot_pin_member_id_bloc.dart';

sealed class ForgotPinMemberIdEvent extends Equatable {
  const ForgotPinMemberIdEvent();
  @override
  List<Object?> get props => [];
}

class ForgotPinMemberIdSubmitted extends ForgotPinMemberIdEvent {
  final String memId;
  const ForgotPinMemberIdSubmitted(this.memId);
  @override
  List<Object?> get props => [memId];
}

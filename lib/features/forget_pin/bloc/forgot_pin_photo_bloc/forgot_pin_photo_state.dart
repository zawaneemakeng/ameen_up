part of 'forgot_pin_photo_bloc.dart';

sealed class ForgotPinPhotoState extends Equatable {
  const ForgotPinPhotoState();
  @override
  List<Object?> get props => [];
}

class ForgotPinPhotoIdle extends ForgotPinPhotoState {
  const ForgotPinPhotoIdle();
}

class ForgotPinPhotoSubmitting extends ForgotPinPhotoState {
  const ForgotPinPhotoSubmitting();
}

class ForgotPinPhotoResult extends ForgotPinPhotoState {
  final bool matched;
  const ForgotPinPhotoResult(this.matched);
  @override
  List<Object?> get props => [matched];
}

class ForgotPinPhotoOcrEmpty extends ForgotPinPhotoState {
  final DateTime _ts;
  ForgotPinPhotoOcrEmpty() : _ts = DateTime.now();

  @override
  List<Object?> get props => [_ts];
}

class ForgotPinPhotoFailure extends ForgotPinPhotoState {
  final String message;
  final bool mustRestartFlow;
  final DateTime _ts;

  ForgotPinPhotoFailure(this.message, {this.mustRestartFlow = false})
    : _ts = DateTime.now();

  @override
  List<Object?> get props => [message, mustRestartFlow, _ts];
}

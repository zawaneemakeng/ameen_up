part of 'forgot_pin_photo_bloc.dart';

sealed class ForgotPinPhotoEvent extends Equatable {
  const ForgotPinPhotoEvent();
  @override
  List<Object?> get props => [];
}

class ForgotPinPhotoAndOcrReady extends ForgotPinPhotoEvent {
  final String imagePath;
  final String ocrIdCard;

  const ForgotPinPhotoAndOcrReady({
    required this.imagePath,
    required this.ocrIdCard,
  });

  @override
  List<Object?> get props => [imagePath, ocrIdCard];
}

class ForgotPinPhotoRetakeRequested extends ForgotPinPhotoEvent {
  const ForgotPinPhotoRetakeRequested();
}

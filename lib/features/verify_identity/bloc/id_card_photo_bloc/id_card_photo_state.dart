part of 'id_card_photo_bloc.dart';

sealed class IdCardPhotoState extends Equatable {
  const IdCardPhotoState();
  @override
  List<Object?> get props => [];
}

class IdCardPhotoIdle extends IdCardPhotoState {
  const IdCardPhotoIdle();
}

class IdCardPhotoSubmitting extends IdCardPhotoState {
  const IdCardPhotoSubmitting();
}

/// backend ตอบกลับมาแล้ว (ไม่ว่า matched หรือไม่) — ให้ widget โชว์ bottom sheet
class IdCardPhotoResult extends IdCardPhotoState {
  final String ocrIdCard;
  final bool matched;

  const IdCardPhotoResult({required this.ocrIdCard, required this.matched});

  @override
  List<Object?> get props => [ocrIdCard, matched];
}

class IdCardPhotoOcrEmpty extends IdCardPhotoState {
  final DateTime _ts;
  IdCardPhotoOcrEmpty() : _ts = DateTime.now();

  @override
  List<Object?> get props => [_ts];
}

class IdCardPhotoFailure extends IdCardPhotoState {
  final String message;
  final bool mustRestartFlow;
  final DateTime _ts;

  IdCardPhotoFailure(this.message, {this.mustRestartFlow = false})
    : _ts = DateTime.now();

  @override
  List<Object?> get props => [message, mustRestartFlow, _ts];
}

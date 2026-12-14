part of 'id_card_photo_bloc.dart';

sealed class IdCardPhotoEvent extends Equatable {
  const IdCardPhotoEvent();
  @override
  List<Object?> get props => [];
}

class PhotoAndOcrReady extends IdCardPhotoEvent {
  final String imagePath;
  final String ocrIdCard; // '' ถ้าอ่านไม่ออก

  const PhotoAndOcrReady({required this.imagePath, required this.ocrIdCard});

  @override
  List<Object?> get props => [imagePath, ocrIdCard];
}

class PhotoRetakeRequested extends IdCardPhotoEvent {
  const PhotoRetakeRequested();
}

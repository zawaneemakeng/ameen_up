part of 'profile_photo_cubit.dart';

sealed class ProfilePhotoState extends Equatable {
  const ProfilePhotoState();
  @override
  List<Object?> get props => [];
}

class ProfilePhotoInitial extends ProfilePhotoState {
  const ProfilePhotoInitial();
}

class ProfilePhotoLoading extends ProfilePhotoState {
  const ProfilePhotoLoading();
}

class ProfilePhotoLoaded extends ProfilePhotoState {
  final String? photoBase64;
  const ProfilePhotoLoaded(this.photoBase64);

  @override
  List<Object?> get props => [photoBase64];
}

/// กำลังอัปโหลดรูปใหม่ — ยังโชว์รูปเดิม (ถ้ามี) ค้างไว้ระหว่างรอผล
class ProfilePhotoUploading extends ProfilePhotoState {
  final String? currentPhotoBase64;
  const ProfilePhotoUploading(this.currentPhotoBase64);

  @override
  List<Object?> get props => [currentPhotoBase64];
}

class ProfilePhotoFailure extends ProfilePhotoState {
  final String message;
  final String? currentPhotoBase64;
  const ProfilePhotoFailure(this.message, this.currentPhotoBase64);

  @override
  List<Object?> get props => [message, currentPhotoBase64];
}

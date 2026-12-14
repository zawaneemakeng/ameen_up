import 'package:ameenx/core/error/auth_exceptions.dart';
import 'package:ameenx/features/member/domain/repositories/member_photo_repository.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

part 'profile_photo_state.dart';

@injectable
class ProfilePhotoCubit extends Cubit<ProfilePhotoState> {
  final MemberPhotoRepository _repository;

  ProfilePhotoCubit(this._repository) : super(const ProfilePhotoInitial());

  String? get _currentPhoto => switch (state) {
    ProfilePhotoLoaded(:final photoBase64) => photoBase64,
    ProfilePhotoUploading(:final currentPhotoBase64) => currentPhotoBase64,
    ProfilePhotoFailure(:final currentPhotoBase64) => currentPhotoBase64,
    _ => null,
  };

  Future<void> load() async {
    emit(const ProfilePhotoLoading());
    try {
      final res = await _repository.getPhoto();
      emit(ProfilePhotoLoaded(res.photoBase64));
    } on AppException catch (e) {
      emit(ProfilePhotoFailure(e.message, _currentPhoto));
    } catch (_) {
      emit(ProfilePhotoFailure('ไม่สามารถโหลดรูปโปรไฟล์ได้', _currentPhoto));
    }
  }

  /// [imageBase64] ต้องบีบอัด/ย่อขนาดมาก่อนแล้ว คืน true ถ้าอัปโหลดสำเร็จ
  Future<bool> upload(String imageBase64) async {
    final previous = _currentPhoto;
    emit(ProfilePhotoUploading(previous));
    try {
      final res = await _repository.upload(imageBase64);
      emit(ProfilePhotoLoaded(res.photoBase64));
      return true;
    } on AppException catch (e) {
      emit(ProfilePhotoFailure(e.message, previous));
      return false;
    } catch (_) {
      emit(
        ProfilePhotoFailure(
          'อัปโหลดรูปไม่สำเร็จ กรุณาลองใหม่อีกครั้ง',
          previous,
        ),
      );
      return false;
    }
  }
}

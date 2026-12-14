import 'package:ameenx/data/models/member_photo_models.dart';
import 'package:ameenx/data/services/member_photo_service.dart';
import 'package:ameenx/features/member/domain/repositories/member_photo_repository.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: MemberPhotoRepository)
class MemberPhotoRepositoryImpl implements MemberPhotoRepository {
  final MemberPhotoService _service;

  MemberPhotoRepositoryImpl(this._service);

  @override
  Future<MemberPhotoResponse> getPhoto() => _service.getPhoto();

  @override
  Future<MemberPhotoResponse> upload(String imageBase64) =>
      _service.upload(imageBase64);
}

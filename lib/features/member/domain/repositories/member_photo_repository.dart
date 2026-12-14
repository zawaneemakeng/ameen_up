import 'package:ameenx/data/models/member_photo_models.dart';

abstract class MemberPhotoRepository {
  Future<MemberPhotoResponse> getPhoto();

  /// [imageBase64] ต้องถูกบีบอัด/ย่อขนาดมาก่อนแล้วจากฝั่ง client เสมอ
  Future<MemberPhotoResponse> upload(String imageBase64);
}

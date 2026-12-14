class MemberPhotoResponse {
  final String? photoBase64; // null = ยังไม่เคยอัปโหลดรูป
  const MemberPhotoResponse({this.photoBase64});

  factory MemberPhotoResponse.fromJson(Map<String, dynamic> json) {
    return MemberPhotoResponse(photoBase64: json['photo_base64'] as String?);
  }
}

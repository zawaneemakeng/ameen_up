// image_url เป็น path relative ต้องต่อกับ Env.mediaBaseUrl ก่อนเสมอ
import 'package:ameenx/core/env/env.dart';

class HomeBackgroundItem {
  final String id;
  final String imageUrl;
  final int displayOrder;
  final String? name;
  final String? description;
  final int? imageWidth;
  final int? imageHeight;

  /// ข้อความ 3 บรรทัดล่างหน้า Welcome — admin แก้เองต่อรูป, null/ว่าง = ไม่แสดงบรรทัดนั้น
  final String? tagline1;
  final String? tagline2;
  final String? tagline3;

  const HomeBackgroundItem({
    required this.id,
    required this.imageUrl,
    required this.displayOrder,
    this.name,
    this.description,
    this.imageWidth,
    this.imageHeight,
    this.tagline1,
    this.tagline2,
    this.tagline3,
  });

  /// บรรทัดที่มีข้อความจริง ตามลำดับ (ตัดบรรทัดว่างทิ้ง)
  List<String> get taglines => [
    tagline1,
    tagline2,
    tagline3,
  ].map((t) => t?.trim() ?? '').where((t) => t.isNotEmpty).toList();

  factory HomeBackgroundItem.fromJson(Map<String, dynamic> json) {
    return HomeBackgroundItem(
      id: json['id'] as String,
      imageUrl: Env.resolveMediaUrl(json['image_url'] as String),
      // API ไม่ได้ส่ง display_order มาเลย (ไม่มีทั้งใน schema และคอลัมน์ DB — มีแต่ของ
      // loan/welfare promotion) เดิมเขียน `as int` ตรงๆ ทำให้ null as int โยน TypeError
      // แล้ว cubit ดักด้วย catch (_) ซ่อนพื้นหลังเงียบๆ รูปจึงไม่เคยขึ้น ลำดับการแสดง
      // backend เรียงมาให้ใน ORDER BY แล้ว ค่านี้ไม่ได้ใช้เรียงอะไรฝั่งแอป
      displayOrder: json['display_order'] as int? ?? 0,
      name: json['name'] as String?,
      description: json['description'] as String?,
      imageWidth: json['image_width'] as int?,
      imageHeight: json['image_height'] as int?,
      tagline1: json['tagline_1'] as String?,
      tagline2: json['tagline_2'] as String?,
      tagline3: json['tagline_3'] as String?,
    );
  }
}

class HomeBackgroundListResponse {
  final List<HomeBackgroundItem> items;
  const HomeBackgroundListResponse({required this.items});

  factory HomeBackgroundListResponse.fromJson(Map<String, dynamic> json) {
    return HomeBackgroundListResponse(
      items: (json['items'] as List)
          .map((e) => HomeBackgroundItem.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

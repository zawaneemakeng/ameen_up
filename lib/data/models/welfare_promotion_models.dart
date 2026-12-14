// POST /welfare-promotions/list — สวัสดิการแนะนำ (public อ่านอย่างเดียว)
// image_url เป็น relative ต้อง resolveMediaUrl เสมอ
import 'package:ameenx/core/env/env.dart';

class WelfarePromotionItem {
  final String id;
  final String title;
  final String description;

  /// null = ยังไม่ได้อัปโหลดรูปให้รายการนี้ ฝั่ง UI ต้องมี placeholder
  final String? imageUrl;

  /// รายละเอียดบนการ์ด — null ได้ทุกตัว ต้องซ่อนแถวนั้นไม่ใช่โชว์ค่าว่าง
  final double? amount;
  final String? conditions;
  final String? requiredDocuments;
  final String? contactNote;

  final int displayOrder;

  const WelfarePromotionItem({
    required this.id,
    required this.title,
    required this.description,
    this.imageUrl,
    this.amount,
    this.conditions,
    this.requiredDocuments,
    this.contactNote,
    this.displayOrder = 0,
  });

  factory WelfarePromotionItem.fromJson(Map<String, dynamic> json) {
    return WelfarePromotionItem(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      imageUrl: (json['image_url'] as String?) != null
          ? Env.resolveMediaUrl(json['image_url'] as String)
          : null,
      amount: (json['amount'] as num?)?.toDouble(),
      conditions: json['conditions'] as String?,
      requiredDocuments: json['required_documents'] as String?,
      contactNote: json['contact_note'] as String?,
      displayOrder: json['display_order'] as int? ?? 0,
    );
  }
}

class WelfarePromotionListResponse {
  final List<WelfarePromotionItem> items;
  const WelfarePromotionListResponse({required this.items});

  factory WelfarePromotionListResponse.fromJson(Map<String, dynamic> json) {
    return WelfarePromotionListResponse(
      items: (json['items'] as List<dynamic>)
          .map((e) => WelfarePromotionItem.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

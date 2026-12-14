import 'package:ameenx/core/env/env.dart';

// POST /taawun-promotions/list — ตะอาวุน (public อ่านอย่างเดียว)
// สหกรณ์ที่ไม่มีข้อมูลตะอาวุน server ตอบ items: [] (ไม่ error)

class TaawunPromotionItem {
  final String id;
  final String title;
  final String description;

  /// รูปโปสเตอร์ (URL เต็มแล้ว) — null = ยังไม่มีรูป ต้องซ่อนส่วนรูป
  final String? imageUrl;

  /// server แยกเป็นข้อๆ มาให้แล้ว — null = ไม่มีข้อมูล ต้องซ่อนหัวข้อนั้น
  final List<String>? conditions;
  final List<String>? requiredDocuments;
  final List<String>? applicationSteps;
  final String? contactNote;

  final int displayOrder;

  const TaawunPromotionItem({
    required this.id,
    required this.title,
    required this.description,
    this.imageUrl,
    this.conditions,
    this.requiredDocuments,
    this.applicationSteps,
    this.contactNote,
    this.displayOrder = 0,
  });

  static List<String>? _strings(dynamic v) =>
      (v as List<dynamic>?)?.map((e) => e as String).toList();

  factory TaawunPromotionItem.fromJson(Map<String, dynamic> json) {
    final imageUrl = json['image_url'] as String?;
    return TaawunPromotionItem(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      // server ส่ง path (/static/taawun-promotions/x.jpg) ต้องเติม host เอง
      imageUrl: imageUrl != null ? Env.resolveMediaUrl(imageUrl) : null,
      conditions: _strings(json['conditions']),
      requiredDocuments: _strings(json['required_documents']),
      applicationSteps: _strings(json['application_steps']),
      contactNote: json['contact_note'] as String?,
      displayOrder: json['display_order'] as int? ?? 0,
    );
  }
}

class TaawunPromotionListResponse {
  final List<TaawunPromotionItem> items;
  const TaawunPromotionListResponse({required this.items});

  factory TaawunPromotionListResponse.fromJson(Map<String, dynamic> json) {
    return TaawunPromotionListResponse(
      items: (json['items'] as List<dynamic>)
          .map((e) => TaawunPromotionItem.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

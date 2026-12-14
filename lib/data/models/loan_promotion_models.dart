// POST /loan-promotions/list (public) — image_url เป็น relative ต้อง resolveMediaUrl
import 'package:ameenx/core/env/env.dart';

class LoanPromotionItem {
  final String id;
  final String title;
  final String description;

  /// code ประเภทสินเชื่อ (RECCODE) — fallback หารูป asset ตอน imageUrl เป็น null
  final String? reccode;

  /// URL รูปเต็ม (resolve แล้ว) — null = ยังไม่มีรูปอัปโหลด ให้ fallback ไป asset
  final String? imageUrl;

  /// อัตรากำไร (%) ต่อปี — ห้ามเรียก "ดอกเบี้ย" (แอปสหกรณ์อิสลาม)
  final double? profitRate;
  final double? maxAmount; // วงเงินสูงสุด (บาท)
  final int? maxInstallments; // จำนวนงวดสูงสุด (เดือน)

  final String? conditions; // คุณสมบัติผู้กู้/เงื่อนไข
  final String? requiredDocuments; // เอกสารที่ต้องเตรียม
  final String? contactNote; // ข้อความติดต่อเฉพาะรายการนี้

  final int displayOrder;

  const LoanPromotionItem({
    required this.id,
    required this.title,
    required this.description,
    this.reccode,
    this.imageUrl,
    this.profitRate,
    this.maxAmount,
    this.maxInstallments,
    this.conditions,
    this.requiredDocuments,
    this.contactNote,
    required this.displayOrder,
  });

  factory LoanPromotionItem.fromJson(Map<String, dynamic> json) {
    return LoanPromotionItem(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      reccode: json['reccode'] as String?,
      imageUrl: (json['image_url'] as String?) != null
          ? Env.resolveMediaUrl(json['image_url'] as String)
          : null,
      profitRate: (json['profit_rate'] as num?)?.toDouble(),
      maxAmount: (json['max_amount'] as num?)?.toDouble(),
      maxInstallments: json['max_installments'] as int?,
      conditions: json['conditions'] as String?,
      requiredDocuments: json['required_documents'] as String?,
      contactNote: json['contact_note'] as String?,
      displayOrder: json['display_order'] as int,
    );
  }
}

class LoanPromotionListResponse {
  final List<LoanPromotionItem> items;
  const LoanPromotionListResponse({required this.items});

  factory LoanPromotionListResponse.fromJson(Map<String, dynamic> json) {
    return LoanPromotionListResponse(
      items: (json['items'] as List)
          .map((e) => LoanPromotionItem.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

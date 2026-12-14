// image_url เป็น relative ต้อง resolveMediaUrl เสมอ (externalUrl เป็นลิงก์นอกอยู่แล้ว ไม่ต้องแก้)
import 'package:ameenx/core/env/env.dart';

class NewsListItem {
  final String id;
  final String title;
  final String? coverImageUrl;
  final String? externalUrl;
  final DateTime createdAt;

  const NewsListItem({
    required this.id,
    required this.title,
    this.coverImageUrl,
    this.externalUrl,
    required this.createdAt,
  });

  factory NewsListItem.fromJson(Map<String, dynamic> json) {
    return NewsListItem(
      id: json['id'] as String,
      title: json['title'] as String,
      coverImageUrl: (json['cover_image_url'] as String?) != null
          ? Env.resolveMediaUrl(json['cover_image_url'] as String)
          : null,
      externalUrl: json['external_url'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }
}

class NewsListResponse {
  final List<NewsListItem> items;
  const NewsListResponse({required this.items});

  factory NewsListResponse.fromJson(Map<String, dynamic> json) {
    return NewsListResponse(
      items: (json['items'] as List)
          .map((e) => NewsListItem.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class NewsDetail {
  final String id;
  final String title;
  final String description;
  final List<String> imageUrls;
  final String? externalUrl;
  final DateTime createdAt;

  const NewsDetail({
    required this.id,
    required this.title,
    required this.description,
    required this.imageUrls,
    this.externalUrl,
    required this.createdAt,
  });

  factory NewsDetail.fromJson(Map<String, dynamic> json) {
    return NewsDetail(
      id: json['id'] as String,
      title: json['title'] as String,
      // field เปลี่ยนจาก "detail" เป็น "description" ให้ตรงกับ column จริงใน DB
      description: json['description'] as String,
      imageUrls: (json['image_urls'] as List)
          .cast<String>()
          .map(Env.resolveMediaUrl)
          .toList(),
      externalUrl: json['external_url'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }
}

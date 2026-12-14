import 'package:flutter/foundation.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:url_launcher/url_launcher.dart';

/// จัดการการ "ให้คะแนนแอป" จากหน้า Setting
///
/// ลำดับการทำงาน:
/// 1. ลองเปิด in-app review sheet (StoreKit บน iOS / Google Play In-App Review)
///    — ไม่ต้องออกจากแอป แต่ OS เป็นคนตัดสินใจว่าจะโชว์ให้หรือไม่
///    (iOS จำกัดจำนวนครั้งต่อปี, Play มี quota ของตัวเอง)
/// 2. ถ้า OS ไม่โชว์ sheet ให้ (หรืออุปกรณ์ไม่รองรับ) → เปิดหน้า store ตรง ๆ
class AppReviewService {
  AppReviewService._();

  /// App Store ID ของ AmeenX
  /// https://apps.apple.com/th/app/ameenx/id6805287960
  static const String appStoreId = '6805287960';

  /// Android applicationId (ดู android/app/build.gradle.kts)
  static const String androidPackageName = 'com.ameennakhon.ameenxapp';

  static final InAppReview _inAppReview = InAppReview.instance;

  /// เรียกจาก onTap ของเมนู "ให้คะแนนแอป"
  ///
  /// คืนค่า `true` เมื่อเปิด review sheet หรือหน้า store ได้สำเร็จ
  static Future<bool> rateApp() async {
    // 1) in-app review sheet
    try {
      if (await _inAppReview.isAvailable()) {
        await _inAppReview.requestReview();
        return true;
      }
    } catch (e, s) {
      debugPrint('AppReviewService.requestReview failed: $e\n$s');
    }

    // 2) fallback — เปิดหน้า store
    return openStoreListing();
  }

  /// เปิดหน้า store ของแอปโดยตรง (ไม่ผ่าน in-app review sheet)
  static Future<bool> openStoreListing() async {
    try {
      await _inAppReview.openStoreListing(appStoreId: appStoreId);
      return true;
    } catch (e) {
      debugPrint('AppReviewService.openStoreListing failed: $e');
    }

    // 3) fallback สุดท้าย — ยิง url ตรงด้วย url_launcher
    final uri = Uri.parse(_storeUrl);
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (e) {
      debugPrint('AppReviewService.launchUrl failed: $e');
      return false;
    }
  }

  static String get _storeUrl {
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      // action=write-review เปิดฟอร์มเขียนรีวิวให้เลย
      return 'https://apps.apple.com/th/app/id$appStoreId?action=write-review';
    }
    return 'https://play.google.com/store/apps/details?id=$androidPackageName';
  }
}

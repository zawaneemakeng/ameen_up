import 'package:ameenx/data/models/notification_setting_models.dart';

abstract class NotificationSettingRepository {
  Future<NotificationSetting> get();

  /// ส่งเฉพาะสวิตช์ที่เปลี่ยน — คืนค่าชุดเต็มล่าสุดจาก server กลับมา
  Future<NotificationSetting> update(UpdateNotificationSettingRequest request);
}

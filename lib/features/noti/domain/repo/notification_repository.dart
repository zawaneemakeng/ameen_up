import 'package:ameenx/data/models/notification_models.dart';

abstract class NotificationRepository {
  /// รายการแจ้งเตือนของสมาชิก (ใหม่สุดก่อน) + จำนวนที่ยังไม่อ่าน
  Future<NotificationListResponse> getList();

  /// ทำเครื่องหมายว่าอ่านแล้ว 1 รายการ — คืนจำนวนที่ยังไม่อ่านที่เหลือ
  Future<int> markAsRead(String notificationId);

  Future<void> markAllAsRead();
}

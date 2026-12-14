import 'dart:async';
import 'dart:io' show Platform;

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:injectable/injectable.dart';

import '../../data/services/device_token_service.dart';
import '../storage/in_memory_session.dart';

/// การกด notification หนึ่งครั้ง — [notificationId] คือรายการในกล่องแจ้งเตือน
/// (เป็น null ได้ ถ้า push นั้น backend ไม่ได้แนบ notification_id มา)
class NotificationTap {
  final String? notificationId;

  const NotificationTap({required this.notificationId});
}

/// จัดการ FCM ฝั่ง client: permission, token, ลงทะเบียนกับ backend, foreground message
@lazySingleton
class PushNotificationService {
  final DeviceTokenService _deviceTokenService;
  final InMemorySession _session;

  bool _listenersAttached = false;

  final _localNotifications = FlutterLocalNotificationsPlugin();

  /// ⚠️ ต้องตรงกับ default_notification_channel_id ใน AndroidManifest.xml
  static const _channelId = 'ameenx_default';

  /// importance ต้อง max — ต่ำกว่านี้ Android ไม่เด้ง heads-up ขึ้นแค่ในลิ้นชักเงียบๆ
  static const _channel = AndroidNotificationChannel(
    _channelId,
    'การแจ้งเตือนทั่วไป',
    description: 'ข่าวสาร ความเคลื่อนไหวบัญชี และการแจ้งเตือนความปลอดภัย',
    importance: Importance.max,
  );

  /// แจ้งว่ามี push เข้ามาตอนแอปเปิดอยู่ (broadcast, lazySingleton จึงไม่ต้องปิด controller)
  final _foregroundMessages = StreamController<RemoteMessage>.broadcast();

  Stream<RemoteMessage> get onForegroundMessage => _foregroundMessages.stream;

  /// แจ้งว่าผู้ใช้กด notification (broadcast เหมือนกัน)
  final _notificationTaps = StreamController<NotificationTap>.broadcast();

  Stream<NotificationTap> get onNotificationTap => _notificationTaps.stream;

  /// ⚠️ การกดเกิดได้ตั้งแต่ก่อน UI พร้อม (เปิดแอปจากสถานะปิดสนิท) ห้าม navigate ทันที
  /// เก็บค้างไว้ให้ Layout มาหยิบหลังผ่าน step-up — pattern เดียวกับ DeepLinkService
  NotificationTap? _pendingTap;

  NotificationTap? get pendingTap => _pendingTap;

  /// กัน getInitialMessage() กับ onMessageOpenedApp ส่งข้อความเดียวกันเข้ามาซ้ำ
  String? _lastHandledMessageId;

  PushNotificationService(this._deviceTokenService, this._session);

  String get _platform => Platform.isIOS ? 'ios' : 'android';

  /// เรียกครั้งเดียวตอน main() — ขอ permission + ผูก listener ไว้ก่อน ยังไม่ต้องมี token
  Future<void> initialize() async {
    if (_listenersAttached) return;
    _listenersAttached = true;

    await _initLocalNotifications();

    await FirebaseMessaging.instance.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    // iOS ไม่ขึ้น banner ของระบบตอนแอปเปิดอยู่ ถ้าไม่สั่งบรรทัดนี้ (default = ไม่โชว์อะไรเลย)
    // Android ขึ้นเองอยู่แล้ว เรียกซ้ำก็ไม่มีผล
    await FirebaseMessaging.instance.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );

    // token เปลี่ยนได้ (reinstall/หมดอายุ) ต้อง re-register แต่เฉพาะตอนมี access_token
    FirebaseMessaging.instance.onTokenRefresh.listen((_) {
      if (_session.hasAccessToken) {
        registerCurrentToken();
      }
    });

    FirebaseMessaging.onMessage.listen((message) {
      debugPrint(
        '[FCM foreground] ${message.messageId}: ${message.notification?.title}',
      );
      // ⚠️ Android ไม่แสดง notification ให้เองตอนแอปเปิดอยู่ ต้องแสดงเอง
      // iOS ห้ามยิงซ้ำ — setForegroundNotificationPresentationOptions ข้างบน
      // สั่งให้ระบบโชว์แบนเนอร์ให้แล้ว ยิง _showLocal อีกจะได้แบนเนอร์ 2 ใบซ้อนกัน
      if (Platform.isAndroid) _showLocal(message);
      _foregroundMessages.add(message);
    });

    // กด notification ตอนแอปค้างอยู่เบื้องหลัง
    FirebaseMessaging.onMessageOpenedApp.listen(_handleRemoteTap);

    // เปิดแอปขึ้นมาจากสถานะปิดสนิทด้วยการกด notification
    // ต้องอ่านทีหลัง onMessageOpenedApp เสมอ ไม่งั้นข้อความที่เข้ามาระหว่างนี้หลุด
    final initialMessage = await FirebaseMessaging.instance.getInitialMessage();
    if (initialMessage != null) _handleRemoteTap(initialMessage);
  }

  /// การกดที่มาจาก notification ของ FCM เอง (background / เปิดแอปจากที่ปิดสนิท)
  void _handleRemoteTap(RemoteMessage message) {
    final messageId = message.messageId;
    if (messageId != null && messageId == _lastHandledMessageId) return;
    _lastHandledMessageId = messageId;

    _handleTap(message.data['notification_id'] as String?);
  }

  void _handleTap(String? notificationId) {
    debugPrint('[FCM] ผู้ใช้กด notification: $notificationId');

    final tap = NotificationTap(notificationId: notificationId);
    _pendingTap = tap;
    if (!_notificationTaps.isClosed) _notificationTaps.add(tap);
  }

  /// หยิบการกดที่ค้างอยู่ไปใช้ (อ่านแล้วล้างทิ้ง) — null = ไม่มีค้าง
  NotificationTap? takePendingTap() {
    final tap = _pendingTap;
    _pendingTap = null;
    return tap;
  }

  /// สร้าง channel + ผูก handler ตอนผู้ใช้กด notification
  Future<void> _initLocalNotifications() async {
    await _localNotifications.initialize(
      settings: const InitializationSettings(
        // ต้องเป็นไอคอนขาวบนพื้นโปร่งใส ไม่ใช่ ic_launcher (จะกลายเป็นสี่เหลี่ยมขาว)
        android: AndroidInitializationSettings('@drawable/ic_notification'),
        // iOS ขอ permission ผ่าน firebase_messaging ไปแล้ว
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
      // local notification ที่เราโชว์เองตอน foreground — FCM ไม่รู้เรื่องการกดนี้
      onDidReceiveNotificationResponse: (response) =>
          _handleTap(response.payload),
    );

    // สร้างล่วงหน้า ไม่รอข้อความแรก — ผู้ใช้จะได้เห็นชื่อ channel ที่อ่านรู้เรื่อง
    // ในตั้งค่าเครื่องตั้งแต่ติดตั้งเสร็จ แทนที่จะเป็น "Miscellaneous"
    await _localNotifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(_channel);
  }

  /// แสดง notification เองสำหรับข้อความที่เข้ามาตอนแอปเปิดอยู่
  void _showLocal(RemoteMessage message) {
    final notification = message.notification;
    if (notification == null) return; // silent push อัปเดต badge ไม่ต้องแสดง

    _localNotifications.show(
      // hashCode ของ messageId — ข้อความเดิมที่ FCM ส่งซ้ำจะทับกันแทนที่จะโผล่ซ้อน
      // ⚠️ ต้อง & 0x7FFFFFFF — Android รับ id เป็น 32-bit signed เท่านั้น
      // hashCode ติดลบจะโดน validateId() โยน error ทิ้งทั้งการแจ้งเตือน
      id: (message.messageId?.hashCode ??
              DateTime.now().millisecondsSinceEpoch) &
          0x7FFFFFFF,
      title: notification.title,
      body: notification.body,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          _channel.id,
          _channel.name,
          channelDescription: _channel.description,
          importance: Importance.max,
          priority: Priority.high,
          icon: '@drawable/ic_notification',
          // ไม่ใส่ = ข้อความถูกตัดเหลือบรรทัดเดียว ของเรายาวเกิน 1 บรรทัดเสมอ
          styleInformation: BigTextStyleInformation(notification.body ?? ''),
        ),
        iOS: const DarwinNotificationDetails(),
      ),
      payload: message.data['notification_id'] as String?,
    );
  }

  /// ลงทะเบียน token กับ backend — พลาดแล้วเงียบ ไม่ throw ต่อ เพราะไม่ควรทำให้ login/bootstrap ล้มตาม
  Future<void> registerCurrentToken() async {
    if (!_session.hasAccessToken) {
      debugPrint('[FCM] ข้าม registerCurrentToken — ยังไม่มี access_token');
      return;
    }

    try {
      final token = await FirebaseMessaging.instance.getToken();

      // getToken() คืน null ได้เงียบๆ ต้อง log ไม่งั้นหาสาเหตุที่ตาราง token ว่างไม่เจอ
      if (token == null) {
        debugPrint(
          '[FCM] getToken() คืน null — ลงทะเบียนไม่ได้ '
          '(iOS Simulator / ยังไม่เปิด Push Notifications capability / '
          'ยังไม่ได้อัปโหลด APNs key เข้า Firebase)',
        );
        return;
      }

      await _deviceTokenService.register(fcmToken: token, platform: _platform);
      debugPrint(
        '[FCM] ลงทะเบียน token สำเร็จ ($_platform): '
        '${token.substring(0, 12)}...',
      );
    } catch (e) {
      debugPrint('[FCM] registerCurrentToken failed: $e');
    }
  }
}

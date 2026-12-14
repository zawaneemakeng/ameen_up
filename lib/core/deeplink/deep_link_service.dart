import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:injectable/injectable.dart';

/// รับ deep link ที่เปิดแอปเข้ามา เก็บไว้ให้หน้าที่พร้อมมาหยิบไปใช้
///
/// ตอนนี้มีทางเดียว: ปุ่มในริชเมนู LINE -> `ameenx://line-link?t=<ticket>`
///
/// ⚠️ ลิงก์มาถึงตอนไหนก็ได้ รวมถึงตอนยังไม่ล็อกอิน จึงห้ามใช้ทันทีที่ได้รับ —
/// เก็บเป็นตั๋วค้างไว้ให้ Layout หยิบไปทำต่อหลังผ่าน PIN
const _scheme = 'ameenx';
const _host = 'line-link';
const _ticketParam = 't';

/// แกะตั๋วผูก LINE ออกจาก URI — คืน null ถ้าไม่ใช่ลิงก์ของเรื่องนี้
/// (แยกเป็นฟังก์ชันล้วนเพื่อเทสต์ได้โดยไม่ต้องมี platform channel)
String? parseLineLinkTicket(Uri uri) {
  // scheme/host จาก OS เป็นตัวพิมพ์เล็กอยู่แล้ว แต่ normalize ไว้กันเคสที่ประกอบ URI เอง
  if (uri.scheme.toLowerCase() != _scheme) return null;
  if (uri.host.toLowerCase() != _host) return null;

  final ticket = uri.queryParameters[_ticketParam]?.trim();
  if (ticket == null || ticket.isEmpty) return null;
  return ticket;
}

@singleton
class DeepLinkService {
  final AppLinks _appLinks = AppLinks();
  final _ticketController = StreamController<String>.broadcast();

  StreamSubscription<Uri>? _subscription;
  String? _pendingTicket;

  /// ตั๋วเดิมที่รับมาแล้ว — บางแพลตฟอร์มส่ง initial link ซ้ำทั้งทาง getInitialLink()
  /// และ stream ถ้าไม่กันจะ claim ซ้ำแล้วได้ "ลิงก์ถูกใช้ไปแล้ว"
  String? _lastSeenTicket;

  /// ตั๋วที่ยังไม่ได้ทำอะไรต่อ — null = ไม่มีค้าง
  String? get pendingTicket => _pendingTicket;

  /// ตั๋วใหม่ที่เพิ่งเข้ามาตอนแอปเปิดอยู่
  Stream<String> get onTicket => _ticketController.stream;

  Future<void> start() async {
    // ต่อ stream ก่อนอ่าน initial link เสมอ — ลิงก์ที่เข้ามาระหว่างนี้จะได้ไม่หลุด
    _subscription ??= _appLinks.uriLinkStream.listen(
      _handleUri,
      // ลิงก์พังไม่ควรทำให้แอปล้ม
      onError: (_) {},
    );

    final initial = await _appLinks.getInitialLink();
    if (initial != null) _handleUri(initial);
  }

  /// หยิบตั๋วไปใช้ (อ่านแล้วล้างทิ้ง) — ตั๋วใช้ได้ครั้งเดียวอยู่แล้วฝั่ง server
  String? takePendingTicket() {
    final ticket = _pendingTicket;
    _pendingTicket = null;
    return ticket;
  }

  void _handleUri(Uri uri) {
    final ticket = parseLineLinkTicket(uri);
    if (ticket == null || ticket == _lastSeenTicket) return;

    _lastSeenTicket = ticket;
    _pendingTicket = ticket;
    if (!_ticketController.isClosed) _ticketController.add(ticket);
  }

  void dispose() {
    _subscription?.cancel();
    _subscription = null;
    _ticketController.close();
  }
}

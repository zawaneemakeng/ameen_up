// แกะตั๋วผูก LINE จาก deep link — ameenx://line-link?t=<ticket>
// (ปุ่ม "ลงทะเบียน" ในริชเมนู LINE -> เว็บ redirect -> ลิงก์นี้)
import 'package:ameenx/core/deeplink/deep_link_service.dart';
import 'package:ameenx/data/models/line_link_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('parseLineLinkTicket', () {
    test('ลิงก์ปกติ -> ได้ตั๋ว', () {
      expect(
        parseLineLinkTicket(Uri.parse('ameenx://line-link?t=abc123')),
        'abc123',
      );
    });

    test('ตั๋วที่มีอักขระของ token_urlsafe (- และ _) ต้องไม่เพี้ยน', () {
      const ticket = 'D0_TTAB8coXk7hri-sXP_1nqC';
      expect(
        parseLineLinkTicket(Uri.parse('ameenx://line-link?t=$ticket')),
        ticket,
      );
    });

    test('มี query อื่นปนมาก็ยังอ่านได้', () {
      expect(
        parseLineLinkTicket(Uri.parse('ameenx://line-link?utm=line&t=xyz')),
        'xyz',
      );
    });

    test('scheme อื่น -> null (ห้ามรับลิงก์ของคนอื่น)', () {
      expect(parseLineLinkTicket(Uri.parse('https://line-link?t=abc')), isNull);
    });

    test('host อื่นของเราเอง -> null', () {
      expect(parseLineLinkTicket(Uri.parse('ameenx://payment?t=abc')), isNull);
    });

    test('ไม่มีพารามิเตอร์ t -> null', () {
      expect(parseLineLinkTicket(Uri.parse('ameenx://line-link')), isNull);
    });

    test('t ว่าง/มีแต่ช่องว่าง -> null', () {
      expect(parseLineLinkTicket(Uri.parse('ameenx://line-link?t=')), isNull);
      expect(
        parseLineLinkTicket(Uri.parse('ameenx://line-link?t=%20')),
        isNull,
      );
    });

    test('ตัวพิมพ์ใหญ่ใน scheme/host ก็ต้องรับได้', () {
      expect(parseLineLinkTicket(Uri.parse('AMEENX://LINE-LINK?t=abc')), 'abc');
    });
  });

  group('LineLinkClaimResult.fromJson', () {
    test('สำเร็จ — อ่านชื่อ LINE และ masked id ได้', () {
      final result = LineLinkClaimResult.fromJson(const {
        'linked': true,
        'reason': 'ok',
        'line_display_name': 'Ameen',
        'line_user_id_masked': 'U••••2192',
      });

      expect(result.linked, isTrue);
      expect(result.reason, 'ok');
      expect(result.lineDisplayName, 'Ameen');
      expect(result.lineUserIdMasked, 'U••••2192');
    });

    test('ตั๋วใช้ไม่ได้ — ไม่มีชื่อมาด้วย ต้อง parse ผ่าน', () {
      final result = LineLinkClaimResult.fromJson(const {
        'linked': false,
        'reason': 'expired',
        'line_display_name': null,
        'line_user_id_masked': null,
      });

      expect(result.linked, isFalse);
      expect(result.reason, 'expired');
      expect(result.lineDisplayName, isNull);
    });
  });
}

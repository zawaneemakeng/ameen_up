// ทดสอบ cubit ผูกบัญชี LINE — เน้นเคสที่พังเงียบ: refresh ตอนกลับจาก LINE,
// error ซ้ำต้องเด้ง snackbar ได้ทุกครั้ง, และ expires_at ต้องคิดจากนาฬิกาเครื่อง
import 'package:ameenx/core/error/auth_exceptions.dart';
import 'package:ameenx/data/models/line_link_models.dart';
import 'package:ameenx/features/setting/bloc/line_link_cubit.dart';
import 'package:ameenx/features/setting/domain/repo/line_link_repository.dart';
import 'package:flutter_test/flutter_test.dart';

LineLinkStatus _status({
  bool linked = false,
  String status = 'none',
  bool hasPendingCode = false,
  DateTime? linkedAt,
  LineLinkCode? pendingCode,
}) => LineLinkStatus(
  linked: linked,
  status: status,
  linkedAt: linkedAt,
  hasPendingCode: hasPendingCode,
  pendingCode: pendingCode,
);

LineLinkCode _code(String code) => LineLinkCode(
  code: code,
  messageText: 'ผูกบัญชี $code',
  deepLink: 'https://line.me/R/oaMessage/%40759dylhd/?x',
  addFriendUrl: 'https://line.me/R/ti/p/%40759dylhd',
  expiresAt: DateTime.now().add(const Duration(minutes: 10)),
);

/// fake ที่คุมผลของแต่ละ method ได้ทีละครั้ง — override เฉพาะที่ใช้ ที่เหลือ noSuchMethod
class _FakeLineLinkRepository implements LineLinkRepository {
  List<LineLinkStatus> statusQueue;
  Object? createCodeError;
  Object? unlinkError;
  int statusCalls = 0;
  int createCodeCalls = 0;
  int unlinkCalls = 0;

  _FakeLineLinkRepository({List<LineLinkStatus>? statuses})
    : statusQueue = statuses ?? [_status()];

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();

  @override
  Future<LineLinkStatus> status() async {
    statusCalls++;
    // ตัวสุดท้ายค้างไว้ ให้เรียกซ้ำได้เรื่อยๆ โดยไม่ต้องเติมคิว
    return statusQueue.length == 1
        ? statusQueue.first
        : statusQueue.removeAt(0);
  }

  @override
  Future<LineLinkCode> createCode() async {
    createCodeCalls++;
    if (createCodeError != null) throw createCodeError!;
    return LineLinkCode(
      code: 'K7QX2M9ABC',
      messageText: 'ผูกบัญชี K7QX2M9ABC',
      deepLink: 'https://line.me/R/oaMessage/%40759dylhd/?x',
      addFriendUrl: 'https://line.me/R/ti/p/%40759dylhd',
      expiresAt: DateTime.now().add(const Duration(minutes: 10)),
    );
  }

  @override
  Future<bool> unlink() async {
    unlinkCalls++;
    if (unlinkError != null) throw unlinkError!;
    return true;
  }
}

void main() {
  group('LineLinkCubit', () {
    test('load สำเร็จ -> Loaded', () async {
      final cubit = LineLinkCubit(_FakeLineLinkRepository());
      await cubit.load();
      expect(cubit.state, isA<LineLinkLoaded>());
    });

    test('503 -> Failure ที่กดลองใหม่ไม่ได้', () async {
      final repo = _FakeLineLinkRepository();
      repo.statusQueue = [];
      final cubit = _CubitWithStatusError(const LineNotConfiguredException());
      await cubit.load();
      final state = cubit.state;
      expect(state, isA<LineLinkFailure>());
      expect((state as LineLinkFailure).retryable, isFalse);
    });

    test('error ทั่วไป -> Failure ที่ลองใหม่ได้', () async {
      final cubit = _CubitWithStatusError(const NetworkException());
      await cubit.load();
      expect((cubit.state as LineLinkFailure).retryable, isTrue);
    });

    test('createCode สำเร็จ -> เก็บรหัสไว้ใน state', () async {
      final cubit = LineLinkCubit(_FakeLineLinkRepository());
      await cubit.load();
      await cubit.createCode();

      final state = cubit.state as LineLinkLoaded;
      expect(state.code?.code, 'K7QX2M9ABC');
      expect(state.isBusy, isFalse);
    });

    test('createCode พลาด -> ไม่ทับทั้งหน้า แค่ตั้ง actionError', () async {
      final repo = _FakeLineLinkRepository()
        ..createCodeError = const NetworkException();
      final cubit = LineLinkCubit(repo);
      await cubit.load();
      await cubit.createCode();

      final state = cubit.state;
      expect(state, isA<LineLinkLoaded>()); // ยังเป็น Loaded ไม่ใช่ Failure
      expect((state as LineLinkLoaded).actionError, isNotNull);
      expect(state.code, isNull);
    });

    test(
      'error เดิมซ้ำสองครั้งต้อง emit ทั้งสองครั้ง (snackbar ต้องเด้งซ้ำได้)',
      () async {
        final repo = _FakeLineLinkRepository()
          ..createCodeError = const NetworkException();
        final cubit = LineLinkCubit(repo);
        await cubit.load();

        final seen = <LineLinkState>[];
        final sub = cubit.stream.listen(seen.add);

        await cubit.createCode();
        await cubit.createCode();
        // ⚠️ stream ของ bloc ส่ง event แบบ async — cancel ทันทีจะทำให้ event ตัวสุดท้าย
        // ตกหล่นแล้วเทสต์ fail ทั้งที่ cubit ทำงานถูก
        await Future<void>.delayed(Duration.zero);
        await sub.cancel();

        // ถ้า errorNonce หายไป state สองรอบจะ == กัน แล้ว bloc จะกลืนอันที่สองทิ้ง
        final errorStates = seen
            .whereType<LineLinkLoaded>()
            .where((s) => s.actionError != null)
            .toList();
        expect(errorStates.length, 2);
        expect(errorStates[0].errorNonce, isNot(errorStates[1].errorNonce));
      },
    );

    test('refreshSilently: ผูกสำเร็จแล้วต้องซ่อนรหัสทิ้ง', () async {
      final repo = _FakeLineLinkRepository(
        statuses: [
          _status(),
          _status(linked: true, status: 'linked', linkedAt: DateTime.now()),
        ],
      );
      final cubit = LineLinkCubit(repo);
      await cubit.load();
      await cubit.createCode();
      expect((cubit.state as LineLinkLoaded).code, isNotNull);

      await cubit.refreshSilently();

      final state = cubit.state as LineLinkLoaded;
      expect(state.status.linked, isTrue);
      expect(
        state.code,
        isNull,
        reason: 'ผูกแล้วรหัสหมดหน้าที่ ต้องไม่ค้างบนจอ',
      );
    });

    test(
      'load: รหัสที่ยังใช้ได้จาก server ต้องกลับมาโชว์เอง (เข้าหน้าใหม่ไม่ต้องขอรหัสใหม่)',
      () async {
        final repo = _FakeLineLinkRepository(
          statuses: [
            _status(
              status: 'pending',
              hasPendingCode: true,
              pendingCode: _code('PENDING123'),
            ),
          ],
        );
        final cubit = LineLinkCubit(repo);
        await cubit.load();

        final state = cubit.state as LineLinkLoaded;
        expect(state.code?.code, 'PENDING123');
        expect(repo.createCodeCalls, 0, reason: 'ไม่ควรต้องขอรหัสใหม่');
      },
    );

    test(
      'refreshSilently: ห้ามทับรหัสที่อยู่บนจอด้วยของ server (ผู้ใช้อาจกำลังก๊อบอยู่)',
      () async {
        final repo = _FakeLineLinkRepository(
          statuses: [
            _status(),
            _status(
              status: 'pending',
              hasPendingCode: true,
              pendingCode: _code('OTHER99999'),
            ),
          ],
        );
        final cubit = LineLinkCubit(repo);
        await cubit.load();
        await cubit.createCode();
        await cubit.refreshSilently();

        expect((cubit.state as LineLinkLoaded).code?.code, 'K7QX2M9ABC');
      },
    );

    test('refreshSilently: จอยังไม่มีรหัส ต้องรับของ server มาโชว์', () async {
      final repo = _FakeLineLinkRepository(
        statuses: [
          _status(),
          _status(
            status: 'pending',
            hasPendingCode: true,
            pendingCode: _code('PENDING123'),
          ),
        ],
      );
      final cubit = LineLinkCubit(repo);
      await cubit.load();
      expect((cubit.state as LineLinkLoaded).code, isNull);

      await cubit.refreshSilently();

      expect((cubit.state as LineLinkLoaded).code?.code, 'PENDING123');
    });

    test('refreshSilently ห้ามเปลี่ยนเป็น Failure ตอนเน็ตหลุด', () async {
      final repo = _FakeLineLinkRepository();
      final cubit = LineLinkCubit(repo);
      await cubit.load();

      repo.statusQueue = []; // เรียกครั้งถัดไปจะโยน RangeError ออกมา
      await cubit.refreshSilently();

      expect(
        cubit.state,
        isA<LineLinkLoaded>(),
        reason: 'สลับแอปแล้วเน็ตหลุดไม่ควรทำให้ทั้งหน้ากลายเป็น error',
      );
    });

    test('unlink สำเร็จ -> อ่านสถานะจริงจาก server กลับมา', () async {
      final repo = _FakeLineLinkRepository(
        statuses: [
          _status(linked: true, status: 'linked'),
          _status(status: 'revoked'),
        ],
      );
      final cubit = LineLinkCubit(repo);
      await cubit.load();
      await cubit.unlink();

      final state = cubit.state as LineLinkLoaded;
      expect(repo.unlinkCalls, 1);
      expect(state.status.linked, isFalse);
      expect(state.status.status, 'revoked');
    });

    test('กดรัวระหว่าง isBusy ต้องไม่ยิงซ้ำ', () async {
      final repo = _FakeLineLinkRepository();
      final cubit = LineLinkCubit(repo);
      await cubit.load();

      // ไม่ await อันแรก แล้วยิงอันที่สองทันที = จำลองการกดรัว
      final first = cubit.createCode();
      await cubit.createCode();
      await first;

      expect(repo.createCodeCalls, 1);
    });
  });

  group('LineLinkCode.fromJson', () {
    test(
      'คิด expiresAt จาก expires_in_seconds ไม่ใช่ expires_at ของ server',
      () {
        // นาฬิกาเครื่องผู้ใช้เพี้ยนไป 1 ปี ก็ยังต้องได้ ~10 นาทีจากตอนนี้
        final code = LineLinkCode.fromJson({
          'code': 'K7QX2M9ABC',
          'message_text': 'ผูกบัญชี K7QX2M9ABC',
          'deep_link': 'https://line.me/R/oaMessage/%40759dylhd/?x',
          'add_friend_url': 'https://line.me/R/ti/p/%40759dylhd',
          'expires_at': '2020-01-01T00:00:00+00:00',
          'expires_in_seconds': 600,
        });

        final remaining = code.expiresAt.difference(DateTime.now());
        expect(remaining.inSeconds, greaterThan(595));
        expect(remaining.inSeconds, lessThanOrEqualTo(600));
      },
    );
  });

  group('LineLinkStatus.fromJson', () {
    test('linked_at เป็น null ได้', () {
      final status = LineLinkStatus.fromJson({
        'linked': false,
        'status': 'none',
        'linked_at': null,
        'has_pending_code': false,
      });
      expect(status.linkedAt, isNull);
      expect(status.linked, isFalse);
    });

    test('อ่านสถานะ linked ครบ พร้อมโปรไฟล์', () {
      final status = LineLinkStatus.fromJson({
        'linked': true,
        'status': 'linked',
        'linked_at': '2026-09-08T14:36:07.379412+07:00',
        'has_pending_code': false,
        'line_display_name': 'GGTOPIA',
        'line_user_id_masked': 'U\u2022\u2022\u2022\u20222192',
      });
      expect(status.linked, isTrue);
      expect(status.linkedAt, isNotNull);
      expect(status.lineDisplayName, 'GGTOPIA');
      expect(status.lineUserIdMasked, 'U\u2022\u2022\u2022\u20222192');
    });

    test(
      'pending_code -> รหัสที่ยังใช้ได้ (นับถอยหลังจาก expires_in_seconds เหมือนกัน)',
      () {
        final status = LineLinkStatus.fromJson({
          'linked': false,
          'status': 'pending',
          'linked_at': null,
          'has_pending_code': true,
          'pending_code': {
            'code': 'K7QX2M9ABC',
            'message_text': 'ผูกบัญชี K7QX2M9ABC',
            'deep_link': 'https://line.me/R/oaMessage/%40759dylhd/?x',
            'add_friend_url': 'https://line.me/R/ti/p/%40759dylhd',
            'expires_at': '2020-01-01T00:00:00+00:00',
            'expires_in_seconds': 420,
          },
        });

        expect(status.hasPendingCode, isTrue);
        expect(status.pendingCode?.code, 'K7QX2M9ABC');
        expect(status.pendingCode?.messageText, 'ผูกบัญชี K7QX2M9ABC');
        // นาฬิกาเครื่องเพี้ยนก็ยังต้องเหลือ ~7 นาที ไม่ใช่หมดอายุไปแล้วตั้งแต่ปี 2020
        final remaining = status.pendingCode!.expiresAt.difference(
          DateTime.now(),
        );
        expect(remaining.inSeconds, greaterThan(415));
        expect(remaining.inSeconds, lessThanOrEqualTo(420));
      },
    );

    test(
      'ไม่มี pending_code (รหัสหมดอายุ/ไม่ได้ตั้งค่า LINE) -> null ไม่ใช่ crash',
      () {
        final status = LineLinkStatus.fromJson({
          'linked': false,
          'status': 'pending',
          'linked_at': null,
          'has_pending_code': false,
          'pending_code': null,
        });
        expect(status.pendingCode, isNull);
      },
    );

    test('ไม่มีโปรไฟล์ก็ต้อง parse ผ่าน (server ดึงชื่อไม่สำเร็จ)', () {
      final status = LineLinkStatus.fromJson({
        'linked': true,
        'status': 'linked',
        'linked_at': null,
        'has_pending_code': false,
        'line_display_name': null,
        'line_user_id_masked': null,
      });
      expect(status.linked, isTrue);
      expect(status.lineDisplayName, isNull);
    });
  });
}

/// cubit ที่ repository โยน error ตอนเรียก status() — ใช้ทดสอบ load() ล้วนๆ
class _CubitWithStatusError extends LineLinkCubit {
  _CubitWithStatusError(Object error) : super(_ThrowingRepository(error));
}

class _ThrowingRepository implements LineLinkRepository {
  final Object error;
  _ThrowingRepository(this.error);

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();

  @override
  Future<LineLinkStatus> status() async => throw error;
}

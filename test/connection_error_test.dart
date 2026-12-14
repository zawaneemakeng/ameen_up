// แยกสาเหตุที่คุยกับ server ไม่ได้ออกเป็น 3 กลุ่ม — เน็ต / ปิดปรับปรุง / ระบบขัดข้อง
// (ก่อนหน้านี้ทุกอย่างกลายเป็น UnknownAppException แล้วเด้ง "ระบบปิดปรับปรุง" เหมือนกันหมด)
import 'dart:async';

import 'package:ameenx/core/error/auth_exceptions.dart';
import 'package:ameenx/core/error/dio_error_helper.dart';
import 'package:ameenx/core/network/connection_error_dialog.dart';
import 'package:ameenx/core/network/connection_error_kind.dart';
import 'package:ameenx/core/network/server_unreachable_interceptor.dart';
import 'package:ameenx/core/network/server_unreachable_notifier.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

final _options = RequestOptions(path: '/x');

DioException _status(int code) => DioException(
  requestOptions: _options,
  type: DioExceptionType.badResponse,
  response: Response(requestOptions: _options, statusCode: code),
);

DioException _type(DioExceptionType type) =>
    DioException(requestOptions: _options, type: type);

void main() {
  group('ต่อ server ไม่ติด -> NetworkException', () {
    for (final type in [
      DioExceptionType.connectionError,
      DioExceptionType.connectionTimeout,
      DioExceptionType.receiveTimeout,
      DioExceptionType.sendTimeout,
    ]) {
      test('$type', () {
        expect(_type(type).commonFailure, isA<NetworkException>());
      });
    }
  });

  group('ปลายทางล่ม/ปิดปรับปรุง -> ServerMaintenanceException', () {
    for (final code in [502, 503, 504]) {
      test('$code', () {
        expect(_status(code).commonFailure, isA<ServerMaintenanceException>());
        expect(_status(code).isServerMaintenance, isTrue);
      });
    }
  });

  group('server ตอบสิ่งที่แอปไม่รู้จัก -> ServerErrorException', () {
    for (final code in [500, 404, 400, 418]) {
      test('$code', () {
        expect(_status(code).commonFailure, isA<ServerErrorException>());
        expect(_status(code).isServerMaintenance, isFalse);
      });
    }
  });

  test('พังแบบไม่มี response (parse error) -> UnknownAppException', () {
    expect(
      _type(DioExceptionType.unknown).commonFailure,
      isA<UnknownAppException>(),
    );
  });

  test('ข้อความของแต่ละกลุ่มต้องไม่ซ้ำกัน ไม่งั้นแยกไปก็เท่านั้น', () {
    final messages = {
      const NetworkException().message,
      const ServerMaintenanceException().message,
      const ServerErrorException().message,
      const UnknownAppException().message,
    };
    expect(messages.length, 4);
  });

  group('interceptor: เคสไหนเด้ง dialog เต็มจอ', _interceptorTests);

  group('dialog: ปุ่มที่ไม่มี "ลองใหม่"', _acknowledgeButtonTests);

  test(
    'เน็ตล่มต้องมาก่อน status — DioException ที่มีทั้งสองอย่างนับเป็นเรื่องเน็ต',
    () {
      final both = DioException(
        requestOptions: _options,
        type: DioExceptionType.connectionError,
        response: Response(requestOptions: _options, statusCode: 502),
      );
      expect(both.commonFailure, isA<NetworkException>());
    },
  );
}

/// interceptor เป็นตัวตัดสินว่าเคสไหน "เด้ง dialog เต็มจอ" — 500 ต้องไม่เด้ง
void _interceptorTests() {
  late ServerUnreachableNotifier notifier;
  late ServerUnreachableInterceptor interceptor;
  late List<ConnectionErrorKind> seen;

  setUp(() {
    notifier = ServerUnreachableNotifier();
    interceptor = ServerUnreachableInterceptor(notifier);
    seen = [];
    notifier.onServerUnreachable.listen(seen.add);
  });

  Future<void> fire(DioException e) async {
    // ⚠️ handler.next() ของ dio ส่ง error ต่อผ่าน Completer ที่ในเทสต์ไม่มีใคร await
    // ไม่ครอบ zone ไว้ error จะกลายเป็น unhandled แล้วเทสต์ตกทั้งที่ logic ถูก
    await runZonedGuarded(() async {
      interceptor.onError(e, ErrorInterceptorHandler());
      await Future<void>.delayed(Duration.zero); // stream เป็น async
    }, (error, stack) {});
  }

  test('เน็ตหลุด -> เด้ง dialog แบบ offline', () async {
    await fire(_type(DioExceptionType.connectionError));
    expect(seen, [ConnectionErrorKind.offline]);
  });

  test('503 -> เด้ง dialog แบบปิดปรับปรุง', () async {
    await fire(_status(503));
    expect(seen, [ConnectionErrorKind.maintenance]);
  });

  test('500 -> ไม่เด้ง dialog (ให้ ErrorView ในหน้านั้นบอกแทน)', () async {
    await fire(_status(500));
    expect(seen, isEmpty);
  });

  test('404 -> ไม่เด้ง dialog', () async {
    await fire(_status(404));
    expect(seen, isEmpty);
  });

  test('request ที่ขอข้ามไว้ (503 ของ LINE) -> ไม่เด้ง dialog', () async {
    final skipped = DioException(
      requestOptions: RequestOptions(
        path: '/line-link/create-code',
        extra: {'skipGlobalConnectionDialog': true},
      ),
      type: DioExceptionType.badResponse,
      response: Response(
        requestOptions: RequestOptions(path: '/line-link/create-code'),
        statusCode: 503,
      ),
    );
    await fire(skipped);
    expect(seen, isEmpty);
  });
}

/// ปุ่ม "รับทราบ"/"ตกลง" เคยสั่ง SystemNavigator.pop() ซึ่ง iOS ไม่ทำอะไรเลย
/// ตอนนี้ต้องปิด sheet แล้วพาไป welcome — และห้ามให้ใบใหม่เด้งทับทันทีจนดูเหมือน
/// กดไม่ติด (Intro ยิง request ที่พังต่อตอน server ปิดปรับปรุง)
void _acknowledgeButtonTests() {
  const maintenanceTitle = 'ขออภัย ไม่สามารถใช้งานได้ในขณะนี้';

  setUp(resetConnectionErrorDialogState);

  /// จอเปล่าๆ ที่เปิด dialog ได้ตามสั่ง — ไม่ผูกกับ appRouter เพราะเทสต์นี้
  /// สนใจแค่พฤติกรรมของ sheet
  Future<void> pumpHost(
    WidgetTester tester, {
    required void Function(BuildContext context) onTap,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => onTap(context),
              child: const Text('เปิด'),
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('กดรับทราบ -> sheet ปิด ไม่ค้างคาจอ', (tester) async {
    await pumpHost(
      tester,
      onTap: (context) => showConnectionErrorDialog(context),
    );

    await tester.tap(find.text('เปิด'));
    await tester.pumpAndSettle();
    tester.takeException(); // asset รูป server-down โหลดใน test env ไม่ได้
    expect(find.text(maintenanceTitle), findsOneWidget);

    await tester.tap(find.text('รับทราบ'));
    await tester.pumpAndSettle();
    expect(find.text(maintenanceTitle), findsNothing);
  });

  testWidgets(
    'ใบ auto ที่เด้งตามมาทันทีต้องถูกกลืน (ไม่งั้นดูเหมือนกดไม่ติด)',
    (tester) async {
      await pumpHost(
        tester,
        onTap: (context) => showConnectionErrorDialog(context),
      );

      await tester.tap(find.text('เปิด'));
      await tester.pumpAndSettle();
      tester.takeException();
      await tester.tap(find.text('รับทราบ'));
      await tester.pumpAndSettle();

      // request ชุดของหน้าใหม่พังตามกันมา
      await tester.tap(find.text('เปิด'));
      await tester.pumpAndSettle();
      expect(find.text(maintenanceTitle), findsNothing);
    },
  );

  testWidgets('ใบที่ผู้ใช้กดลองใหม่เองยังต้องเด้งได้ แม้เพิ่งกดรับทราบไป', (
    tester,
  ) async {
    // 2 ปุ่ม: ใบ auto (ไม่มี retry, มาจาก interceptor) กับใบที่ Splash เรียกพร้อม retry
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: Column(
              children: [
                TextButton(
                  onPressed: () => showConnectionErrorDialog(
                    context,
                    kind: ConnectionErrorKind.serverError,
                  ),
                  child: const Text('เปิด-auto'),
                ),
                TextButton(
                  onPressed: () => showConnectionErrorDialog(
                    context,
                    kind: ConnectionErrorKind.serverError,
                    onRetry: () {},
                  ),
                  child: const Text('เปิด-retry'),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('เปิด-auto'));
    await tester.pumpAndSettle();
    tester.takeException(); // asset รูป server-down โหลดใน test env ไม่ได้
    await tester.tap(find.text('ตกลง'));
    await tester.pumpAndSettle();

    // ใบ auto ใบถัดไปถูกกลืน
    await tester.tap(find.text('เปิด-auto'));
    await tester.pumpAndSettle();
    expect(find.text('ตกลง'), findsNothing);

    // แต่ใบที่มีปุ่มลองใหม่ต้องไม่ถูก cooldown กลืน
    await tester.tap(find.text('เปิด-retry'));
    await tester.pumpAndSettle();
    tester.takeException();
    expect(find.text('ลองใหม่'), findsOneWidget);
  });
}

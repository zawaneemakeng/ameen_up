import 'package:ameenx/core/error/auth_exceptions.dart';
import 'package:ameenx/features/verify_identity/bloc/otp_entry_bloc/otp_entry_bloc.dart';
import 'package:ameenx/features/verify_identity/domain/repositories/auth_repository.dart';
import 'package:ameenx/widget/rate_limit_notice.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// fake ที่โยน error ตามที่กำหนด — override เฉพาะ method ที่ทดสอบ ที่เหลือปล่อย noSuchMethod
class _FakeAuthRepository implements AuthRepository {
  final Object errorToThrow;
  int verifyOtpCalls = 0;

  _FakeAuthRepository(this.errorToThrow);

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();

  @override
  Future<({String provisionToken, bool isNewUser})> verifyOtp(
    String otp,
  ) async {
    verifyOtpCalls++;
    throw errorToThrow;
  }

  @override
  Future<({String phoneMasked, int expiresIn})> requestOtp() async =>
      throw errorToThrow;
}

void main() {
  group('OtpEntryBloc — rate limit ต้องไม่ถูกนับเป็น "กรอก OTP ผิด"', () {
    test(
      'โดน rate limit ซ้ำเกิน maxAttempts ก็ยังต้องไม่บังคับเริ่ม flow ใหม่',
      () async {
        final repo = _FakeAuthRepository(
          const RateLimitedException(retryAfter: Duration(seconds: 42)),
        );
        final bloc = OtpEntryBloc(repo);

        // ยิงเกินจำนวนครั้งสูงสุด (3) ไปเลย
        for (var i = 0; i < OtpEntryBloc.maxAttempts + 2; i++) {
          bloc.add(const OtpSubmitted('123456'));
          await Future<void>.delayed(const Duration(milliseconds: 10));
        }

        final state = bloc.state;
        expect(state, isA<OtpEntryFailure>());
        final failure = state as OtpEntryFailure;

        // นี่คือบั๊กที่แก้: เดิม RateLimitedException ตกเข้า `on AppException`
        // แล้ว _attemptCount++ ทำให้ครบ 3 ครั้งโดนเด้งกลับ step 1 ทั้งที่ไม่เคยกรอกผิดเลย
        expect(failure.mustRestartFlow, isFalse);
        expect(failure.retryAfter, const Duration(seconds: 42));
        await bloc.close();
      },
    );

    test(
      'OTP ผิดจริง ยังต้องนับ attempt แล้วบังคับเริ่มใหม่เมื่อครบ',
      () async {
        final repo = _FakeAuthRepository(const InvalidOtpException());
        final bloc = OtpEntryBloc(repo);

        for (var i = 0; i < OtpEntryBloc.maxAttempts; i++) {
          bloc.add(const OtpSubmitted('123456'));
          await Future<void>.delayed(const Duration(milliseconds: 10));
        }

        final failure = bloc.state as OtpEntryFailure;
        expect(failure.mustRestartFlow, isTrue);
        expect(failure.retryAfter, isNull);
        await bloc.close();
      },
    );
  });

  group('RateLimitNotice', () {
    testWidgets('โชว์ข้อความ + เวลาที่เหลือ', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: RateLimitNotice(
              retryAt: DateTime.now().add(const Duration(seconds: 45)),
              onExpired: () {},
            ),
          ),
        ),
      );

      expect(find.textContaining('ทำรายการถี่เกินไป'), findsOneWidget);
      expect(find.textContaining('00:4'), findsOneWidget);
    });

    testWidgets('ไม่โชว์อะไรเลยเมื่อไม่ได้ติด limit', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: RateLimitNotice(retryAt: null, onExpired: () {}),
          ),
        ),
      );
      expect(find.textContaining('ทำรายการถี่เกินไป'), findsNothing);
    });

    testWidgets('ครบเวลาแล้วซ่อนตัว + เรียก onExpired', (tester) async {
      var expiredCalled = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: RateLimitNotice(
              retryAt: DateTime.now().add(const Duration(seconds: 1)),
              onExpired: () => expiredCalled = true,
            ),
          ),
        ),
      );
      expect(find.textContaining('ทำรายการถี่เกินไป'), findsOneWidget);

      // ⚠️ ต้องขยับ "สองนาฬิกา" พร้อมกัน:
      //   - runAsync: ปล่อยให้เวลาจริงเดิน เพราะ widget คำนวณจาก DateTime.now()
      //   - pump(duration): ขยับนาฬิกาปลอมของ tester ให้ Timer.periodic ใน widget ยิง
      // ขาดอย่างใดอย่างหนึ่งแล้ว onExpired จะไม่ถูกเรียก
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 1500)),
      );
      await tester.pump(const Duration(seconds: 1));

      expect(expiredCalled, isTrue);
      expect(find.textContaining('ทำรายการถี่เกินไป'), findsNothing);
    });

    testWidgets('เหลือไม่ถึง 1 วินาที ต้องยังโชว์อยู่ (ไม่ปัดเศษทิ้ง)', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: RateLimitNotice(
              retryAt: DateTime.now().add(const Duration(milliseconds: 400)),
              onExpired: () {},
            ),
          ),
        ),
      );
      // ต้องยังโชว์ และปัดขึ้นเป็น 00:01 ให้ตรงกับที่ปุ่มยังถูกปิดอยู่
      expect(find.textContaining('ทำรายการถี่เกินไป'), findsOneWidget);
      expect(find.textContaining('00:01'), findsOneWidget);
    });

    test('isBlocked บอกได้ถูกว่ายังต้องปิดปุ่มอยู่ไหม', () {
      expect(RateLimitNotice.isBlocked(null), isFalse);
      expect(
        RateLimitNotice.isBlocked(
          DateTime.now().subtract(const Duration(seconds: 1)),
        ),
        isFalse,
      );
      expect(
        RateLimitNotice.isBlocked(
          DateTime.now().add(const Duration(seconds: 30)),
        ),
        isTrue,
      );
    });
  });
}

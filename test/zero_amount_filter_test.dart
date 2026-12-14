// รายการยอด 0.00 ต้องไม่โผล่ในประวัติ — ทั้งของบัญชีเงินฝากและของสินเชื่อ
// (แถวปรับปรุงของระบบหลัก ไม่ใช่เงินเข้า-ออกจริง)
import 'package:ameenx/data/models/loan_payment_models.dart';
import 'package:ameenx/data/models/nobook_transaction_models.dart';
import 'package:ameenx/data/models/recent_activity_models.dart';
import 'package:ameenx/data/models/share_payment_models.dart';
import 'package:ameenx/features/accounts/bloc/nobook_transaction_cubit.dart';
import 'package:ameenx/features/accounts/domain/repo/nobook_transaction_repository.dart';
import 'package:ameenx/features/home/cubit/recent_activity_cubit/recent_activity_cubit.dart';
import 'package:ameenx/features/home/domain/repository/recent_activity_repository.dart';
import 'package:ameenx/features/loan/bloc/loan_payment_cubit.dart';
import 'package:ameenx/features/loan/domain/repo/loan_payment_repository.dart';
import 'package:ameenx/features/share/cubit/share_payment_cubit/share_payment_cubit.dart';
import 'package:ameenx/features/share/domain/repositories/share_payment_repository.dart';
import 'package:flutter_test/flutter_test.dart';

AccountTransactionItem _deposit(double amount) => AccountTransactionItem(
  currDate: DateTime(2026, 9, 1),
  depCash: amount,
  isDeposit: true,
  label: 'ฝากเงิน',
);

AccountTransactionItem _withdraw(double amount) => AccountTransactionItem(
  currDate: DateTime(2026, 9, 2),
  wdlCash: amount,
  isDeposit: false,
  label: 'ถอนเงิน',
);

class _FakeAccountRepo implements AccountTransactionRepository {
  final List<AccountTransactionItem> items;
  _FakeAccountRepo(this.items);

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();

  @override
  Future<AccountHistoryListResponse> getHistory({
    required String accountNo,
    required int year,
    required int month,
  }) async => AccountHistoryListResponse(
    accountNo: accountNo,
    year: year,
    month: month,
    items: items,
  );
}

class _FakeLoanRepo implements LoanPaymentRepository {
  final List<LoanPaymentItem> items;
  _FakeLoanRepo(this.items);

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();

  @override
  Future<LoanHistoryListResponse> getHistory({
    required String lcontId,
    required int year,
  }) async =>
      LoanHistoryListResponse(lcontId: lcontId, year: year, items: items);
}

class _FakeShareRepo implements SharePaymentRepository {
  final List<SharePaymentItem> items;
  _FakeShareRepo(this.items);

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();

  @override
  Future<ShareHistoryListResponse> getHistory(int year) async =>
      ShareHistoryListResponse(year: year, items: items);
}

class _FakeRecentActivityRepo implements RecentActivityRepository {
  final List<RecentActivityItem> items;
  _FakeRecentActivityRepo(this.items);

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();

  @override
  Future<List<RecentActivityItem>> getRecentActivity({
    int? year,
    int limit = 12,
    int offset = 0,
  }) async => items;
}

SharePaymentItem _sharePayment(double? amount) => SharePaymentItem(
  slipNo: 'S$amount',
  tmpYear: '2569',
  tmpMonth: '09',
  tmpShareBht: amount,
);

RecentActivityItem _activity(double? amount, {String label = 'ฝากเงิน'}) =>
    RecentActivityItem(
      category: RecentActivityCategory.account,
      label: label,
      amount: amount,
      date: DateTime(2026, 9, 1),
    );

void main() {
  group('ประวัติของบัญชี', () {
    test('ตัดแถวยอด 0.00 ทิ้ง เหลือเฉพาะรายการที่มีเงินจริง', () async {
      final cubit = AccountTransactionCubit(
        _FakeAccountRepo([
          _deposit(1500),
          _deposit(0), // แถวปรับปรุง
          _withdraw(0), // แถวปรับปรุง
          _withdraw(200),
        ]),
      );

      await cubit.load(accountNo: '123', year: 2026, month: 9);

      final state = cubit.state as AccountTransactionLoaded;
      expect(state.items.length, 2);
      expect(state.items.map((e) => e.amount), [1500, -200]);
    });

    test(
      'ทั้งเดือนมีแต่แถว 0.00 -> ได้ลิสต์ว่าง (จอ "ยังไม่มีรายการ")',
      () async {
        final cubit = AccountTransactionCubit(
          _FakeAccountRepo([_deposit(0), _withdraw(0)]),
        );

        await cubit.load(accountNo: '123', year: 2026, month: 9);

        expect((cubit.state as AccountTransactionLoaded).items, isEmpty);
      },
    );

    test('เศษทศนิยมจิ๋วที่ปัดแล้วเป็น 0.00 ก็ตัดทิ้งเหมือนกัน', () async {
      final cubit = AccountTransactionCubit(
        _FakeAccountRepo([_deposit(0.0001), _deposit(0.01)]),
      );

      await cubit.load(accountNo: '123', year: 2026, month: 9);

      final state = cubit.state as AccountTransactionLoaded;
      expect(state.items.length, 1);
      expect(state.items.single.amount, 0.01);
    });
  });

  group('ประวัติการชำระสินเชื่อ', () {
    test('ตัดงวดที่ยอดเป็น 0.00 และงวดที่ไม่มียอดมาเลย', () async {
      final cubit = LoanPaymentCubit(
        _FakeLoanRepo(const [
          LoanPaymentItem(sumSal: 3200),
          LoanPaymentItem(sumSal: 0),
          LoanPaymentItem(sumSal: null),
          LoanPaymentItem(sumSal: 1800),
        ]),
      );

      await cubit.load(lcontId: 'L1', year: 2026);

      final state = cubit.state as LoanPaymentLoaded;
      expect(state.items.map((e) => e.sumSal), [3200, 1800]);
    });
  });

  group('ประวัติการชำระหุ้น', () {
    test('ตัดงวดที่ยอดเป็น 0.00 และงวดที่ไม่มียอด', () async {
      final cubit = SharePaymentCubit(
        _FakeShareRepo([
          _sharePayment(500),
          _sharePayment(0),
          _sharePayment(null),
          _sharePayment(1000),
        ]),
      );

      await cubit.load(year: 2026);

      final state = cubit.state as SharePaymentLoaded;
      expect(state.items.map((e) => e.tmpShareBht), [500, 1000]);
    });
  });

  group('รายการล่าสุดหน้าแรก', () {
    test('ตัดรายการยอด 0.00 และรายการที่ไม่มียอด ทุกหมวด', () async {
      final cubit = RecentActivityCubit(
        _FakeRecentActivityRepo([
          _activity(2500),
          _activity(0),
          _activity(null, label: 'รายการไม่มียอด'),
          _activity(-800, label: 'ถอนเงิน'),
        ]),
      );

      await cubit.load(year: 2026);

      final state = cubit.state as RecentActivityLoaded;
      expect(state.items.map((e) => e.amount), [2500, -800]);
    });
  });
}

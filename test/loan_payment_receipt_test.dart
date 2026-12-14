// ใบเสร็จชำระสินเชื่อ — เน้นว่าเลขที่ใบเสร็จมาจาก lreg_recno และยอดแยกต้น/กำไรถูก
import 'package:ameenx/data/models/loan_payment_models.dart';
import 'package:ameenx/features/loan/page/loan_payment_receipt_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('เรนเดอร์ครบและเลขที่ใบเสร็จมาจาก lreg_recno', (tester) async {
    tester.view.physicalSize = const Size(390 * 2, 950 * 2);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: LoanPaymentReceiptPage(
          item: LoanPaymentItem(
            lpdDate: DateTime(2026, 7, 5, 11, 4),
            sumSal: 5000,
            lregRecno: '000054/15',
            lpdSal: 4200,
            lpdInte: 800,
            lcontBalAmount: 95000,
            brNo: '001',
            brName: 'สหกรณ์ออมทรัพย์ อัล-อะมีน จำกัด',
          ),
          lcontId: 'ฉ.000054/2015',
          memberName: 'อัลอามีน ณ นคร',
          memberNo: '0010109999',
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('000054/15'), findsOneWidget);
    expect(find.text('ฉ.000054/2015'), findsOneWidget);
    expect(find.text('฿4,200.00'), findsOneWidget, reason: 'ชำระเงินต้น');
    expect(find.text('฿800.00'), findsOneWidget, reason: 'ชำระกำไร');
    expect(find.text('฿95,000.00'), findsOneWidget, reason: 'ยอดคงเหลือ');
    expect(find.text('0010109999'), findsOneWidget);
    expect(find.text('บันทึกรูป'), findsOneWidget);
    expect(find.text('แชร์'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('field ที่เป็น null ต้องไม่พัง', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: LoanPaymentReceiptPage(
          item: const LoanPaymentItem(),
          lcontId: 'ฉ.000001/2020',
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('-'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}

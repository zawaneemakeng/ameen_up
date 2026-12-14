import 'package:ameenx/data/models/share_payment_models.dart';
import 'package:ameenx/features/share/page/share_payment_receipt_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('เรนเดอร์ใบเสร็จได้ไม่ overflow', (tester) async {
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final item = SharePaymentItem(
      slipNo: 'SL-2569-004821',
      tmpYear: '2026',
      tmpMonth: '09',
      tmpShareQty: 12,
      tmpShareBht: 1200,
      tmpDateRec: DateTime(2026, 9, 10, 10, 2),
      shrSumBth: 145600.50,
      brNo: '001',
      brName: 'สาขาสำนักงานใหญ่',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: SharePaymentReceiptPage(item: item, memberNo: '0010109999'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('สหกรณ์ออมทรัพย์ อัล-อะมีน จำกัด'), findsOneWidget);
    expect(find.text('ใบเสร็จรับเงิน (อย่างย่อ)'), findsOneWidget);
    expect(find.text('SL-2569-004821'), findsOneWidget);
    expect(find.text('12 หุ้น'), findsOneWidget);
    expect(find.textContaining('1,200.00'), findsWidgets);
    expect(find.textContaining('145,600.50'), findsOneWidget);
    expect(
      find.text('09/2569'),
      findsOneWidget,
      reason: 'API ส่ง ค.ศ. 2026 หน้าจอต้องแปลงเป็น พ.ศ. 2569',
    );
    expect(
      find.text('0010109999'),
      findsOneWidget,
      reason: 'ใบเสร็จโชว์เลขสมาชิกเต็ม ไม่ปิดบังเหมือนหน้าอื่น',
    );
    expect(
      find.text('สาขาสำนักงานใหญ่'),
      findsOneWidget,
      reason: 'ต้องโชว์สาขา',
    );
    expect(find.text('บันทึกรูป'), findsOneWidget);
    expect(find.text('แชร์'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('field ที่เป็น null ต้องไม่พัง', (tester) async {
    const item = SharePaymentItem(
      slipNo: 'SL-0001',
      tmpYear: '2026',
      tmpMonth: '01',
      brNo: '001',
    );
    await tester.pumpWidget(
      MaterialApp(home: SharePaymentReceiptPage(item: item)),
    );
    await tester.pumpAndSettle();
    expect(find.text('SL-0001'), findsOneWidget);
    expect(find.text('-'), findsWidgets);
    expect(
      find.text('สาขา 001'),
      findsOneWidget,
      reason: 'ไม่มีชื่อสาขาต้อง fallback เป็นเลขสาขา ไม่ใช่หายไป',
    );
    expect(tester.takeException(), isNull);
  });
}

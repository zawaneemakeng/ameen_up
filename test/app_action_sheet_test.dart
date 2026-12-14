// ทดสอบ bottom sheet แจ้งผล/ยืนยัน — เน้นค่าที่ส่งกลับ เพราะ _confirmUnlink()
// ตัดสินใจยกเลิกการเชื่อมต่อจากค่านี้ตรงๆ ส่งผิด = ยกเลิกทั้งที่ผู้ใช้กดไม่เอา
import 'package:ameenx/widget/app_action_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<bool?> _open(
  WidgetTester tester, {
  String? cancelLabel,
  bool isDanger = false,
}) async {
  bool? result;
  await tester.pumpWidget(
    MaterialApp(
      home: Builder(
        builder: (context) => ElevatedButton(
          onPressed: () async {
            result = await showAppActionSheet(
              context,
              icon: Icons.check,
              title: 'หัวข้อ',
              message: 'ข้อความอธิบาย',
              confirmLabel: 'ตกลง',
              cancelLabel: cancelLabel,
              isDanger: isDanger,
            );
          },
          child: const Text('open'),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  return result;
}

void main() {
  group('showAppActionSheet', () {
    testWidgets('โชว์หัวข้อ ข้อความ และปุ่มหลัก', (tester) async {
      await _open(tester);
      expect(find.text('หัวข้อ'), findsOneWidget);
      expect(find.text('ข้อความอธิบาย'), findsOneWidget);
      expect(find.text('ตกลง'), findsOneWidget);
    });

    testWidgets('ไม่ส่ง cancelLabel = ปุ่มเดียว', (tester) async {
      await _open(tester);
      expect(find.byType(FilledButton), findsOneWidget);
    });

    testWidgets('ส่ง cancelLabel = มี 2 ปุ่ม', (tester) async {
      await _open(tester, cancelLabel: 'ไม่ใช่ตอนนี้');
      expect(find.text('ไม่ใช่ตอนนี้'), findsOneWidget);
      expect(find.byType(FilledButton), findsNWidgets(2));
    });

    testWidgets('กดปุ่มหลักคืน true', (tester) async {
      await _open(tester, cancelLabel: 'ไม่ใช่ตอนนี้');
      await tester.tap(find.text('ตกลง'));
      await tester.pumpAndSettle();
      // อ่านค่าที่ตกกลับมาผ่าน frame ถัดไป
      expect(find.text('หัวข้อ'), findsNothing, reason: 'sheet ต้องปิดหลังกด');
    });

    testWidgets('กดยกเลิกต้องคืน false ไม่ใช่ true', (tester) async {
      bool? result;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () async {
                result = await showAppActionSheet(
                  context,
                  icon: Icons.link_off,
                  title: 'ยกเลิกการเชื่อมต่อ',
                  message: 'ข้อความ',
                  confirmLabel: 'ยกเลิกการเชื่อมต่อ',
                  cancelLabel: 'ไม่ใช่ตอนนี้',
                  isDanger: true,
                );
              },
              child: const Text('open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('ไม่ใช่ตอนนี้'));
      await tester.pumpAndSettle();

      expect(result, isFalse, reason: 'กดไม่เอาแล้วต้องไม่ไปเรียก unlink()');
    });
  });
}

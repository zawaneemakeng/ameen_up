// ดึงลงรีเฟรช — widget กลางที่ทุกหน้าใช้ (lib/widget/app_refresh.dart)
import 'package:ameenx/widget/app_refresh.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('AppRefreshFill รับลูกที่มี Expanded ได้ ไม่พัง', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppRefresh(
            onRefresh: () async {},
            child: const AppRefreshFill(
              child: Column(
                children: [
                  Expanded(child: Center(child: Text('ไม่มีบัญชีเงินฝาก'))),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(find.text('ไม่มีบัญชีเงินฝาก'), findsOneWidget);
  });

  testWidgets('ดึงลงบนจอว่าง (เนื้อหาสั้นกว่าจอ) ต้องเรียก onRefresh', (
    tester,
  ) async {
    var called = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppRefresh(
            onRefresh: () async => called++,
            child: const AppRefreshFill(
              child: Center(child: Text('ยังไม่มีรายการ')),
            ),
          ),
        ),
      ),
    );

    await tester.fling(find.text('ยังไม่มีรายการ'), const Offset(0, 300), 1000);
    await tester.pumpAndSettle();

    expect(called, 1);
  });

  testWidgets('ดึงลงบน ListView ที่ไม่ได้ตั้ง physics เองก็ต้องได้', (
    tester,
  ) async {
    var called = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppRefresh(
            onRefresh: () async => called++,
            // สั้นกว่าจอ — ถ้าไม่มี AlwaysScrollableScrollPhysics จะดึงไม่ลง
            child: ListView(children: const [Text('รายการเดียว')]),
          ),
        ),
      ),
    );

    await tester.fling(find.text('รายการเดียว'), const Offset(0, 300), 1000);
    await tester.pumpAndSettle();

    expect(called, 1);
  });
}

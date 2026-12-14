import 'package:ameenx/features/loan/page/loan_promotion_view.dart';
import 'package:flutter/material.dart';

/// หน้าของเมนู "แนะนำสินเชื่อ" บนหน้าแรก — โชว์ผลิตภัณฑ์สินเชื่อที่เปิดให้ยื่นกู้อยู่
///
/// ⚠️ ใช้ LoanPromotionView ตัวเดียวกับที่ LoanContactPage เอาไปแสดงแทน
/// "ไม่พบสัญญาสินเชื่อ" — เปิดจากเมนูต้องปิดหัวข้อ "คุณยังไม่มีสัญญาสินเชื่อ" ทิ้ง
/// เพราะคนที่มีสัญญาอยู่แล้วก็เข้ามาดูรายการแนะนำได้
///
/// endpoint ของรายการแนะนำเป็น public (ดู api_endpoints.dart) จึงไม่ต้องผ่าน step-up
class LoanPromotionPage extends StatelessWidget {
  const LoanPromotionPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('แนะนำสินเชื่อ')),
      body: const SafeArea(
        child: LoanPromotionView(showNoContractTitle: false),
      ),
    );
  }
}

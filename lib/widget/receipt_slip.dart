import 'package:ameenx/core/theme/app_colors.dart';
import 'package:ameenx/core/theme/app_text_styles.dart';
import 'package:ameenx/core/utils/number_format.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

// ชิ้นส่วนกระดาษสลิปที่ใช้ร่วมกันระหว่างใบเสร็จหุ้นกับใบเสร็จสินเชื่อ
// แยกออกมาจาก share_payment_receipt_page.dart ตอนทำใบเสร็จใบที่สอง
// ถ้าก็อปไปทั้งไฟล์ พอแก้ทรงสลิปทีต้องไล่แก้ทุกใบแล้วมักลืมใบใดใบหนึ่ง

class ReceiptSlipPaper extends StatelessWidget {
  final Widget child;

  final GlobalKey captureKey;

  const ReceiptSlipPaper({
    super.key,
    required this.child,
    required this.captureKey,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const _TornEdge(flip: false),
        RepaintBoundary(
          key: captureKey,
          child: Container(
            width: double.infinity,
            color: AppColors.white,
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
            child: child,
          ),
        ),
        const _TornEdge(flip: true),
      ],
    );
  }
}

class _TornEdge extends StatelessWidget {
  /// true = หยักคว่ำ (ขอบล่างของสลิป)
  final bool flip;
  const _TornEdge({required this.flip});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 8,
      width: double.infinity,
      child: CustomPaint(painter: _TornEdgePainter(flip: flip)),
    );
  }
}

class _TornEdgePainter extends CustomPainter {
  final bool flip;
  const _TornEdgePainter({required this.flip});

  /// ความกว้างฟันที่อยากได้ — ของจริงถูกปรับให้หารความกว้างลงตัว (ดู paint)
  static const _preferredTooth = 12.0;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = AppColors.white;
    final path = Path();

    // ⚠️ ห้ามใช้ความกว้างฟันตายตัวแล้ววนจนเกิน size.width — ถ้าหารไม่ลงตัว
    // ฟันซี่สุดท้ายจะวาดล้นออกนอกขอบกระดาษ (CustomPaint ไม่ได้ clip ให้)
    // คำนวณจำนวนซี่ก่อน แล้วหารความกว้างจริงกลับมาเป็นขนาดซี่ จึงพอดีขอบเสมอ
    final count = (size.width / _preferredTooth).round().clamp(1, 400);
    final tooth = size.width / count;

    path.moveTo(0, flip ? 0 : size.height);
    for (var i = 0; i < count; i++) {
      final start = i * tooth;
      path.lineTo(start + tooth / 2, flip ? size.height : 0);
      path.lineTo(start + tooth, flip ? 0 : size.height);
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_TornEdgePainter oldDelegate) => oldDelegate.flip != flip;
}

class ReceiptSlipDivider extends StatelessWidget {
  const ReceiptSlipDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: LayoutBuilder(
        builder: (context, constraints) {
          const dashWidth = 4.0;
          const gapWidth = 3.0;
          final count = (constraints.maxWidth / (dashWidth + gapWidth)).floor();
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(
              count,
              (_) => Container(
                width: dashWidth,
                height: 1,
                color: AppColors.divider,
              ),
            ),
          );
        },
      ),
    );
  }
}

class ReceiptSlipRow extends StatelessWidget {
  final String label;
  final String value;
  const ReceiptSlipRow({super.key, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ⚠️ label ยอมย่อ/ตัดท้ายได้ แต่ value ห้ามแตกบรรทัด — ในสลิปตัวเลขที่
          // ถูกตัดกลางอ่านผิดได้ง่าย (145,600.50 กลายเป็น 145, / 600.50 คนละความหมาย)
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.s12.copyWith(color: AppColors.textSecondary),
            ),
          ),
          const Gap(12),
          // ⚠️ ต้อง Flexible + softWrap:false — ค่ายาวๆ (ชื่อสาขา/เลขที่สัญญา)
          // ทำให้ Row ล้นขอบถ้าไม่ยอมให้ย่อ แต่ห้ามแตกบรรทัดเพราะตัวเลขที่ถูกตัดกลาง
          // อ่านผิดได้ (145,600.50 -> 145, / 600.50 คนละจำนวน) จึงใช้ ellipsis แทน
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              softWrap: false,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.s12.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600,
                // ตัวเลขในสลิปต้องเรียงคอลัมน์ตรงกัน ไม่งั้นอ่านยอดเทียบกันยาก
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// จำนวนเงินบนสลิป — ตัวเลขเรียงคอลัมน์ตรงกัน และไม่แตกบรรทัดเด็ดขาด
class ReceiptSlipAmount extends StatelessWidget {
  final double? value;
  final TextStyle style;
  const ReceiptSlipAmount(this.value, {super.key, required this.style});

  @override
  Widget build(BuildContext context) {
    return Text(
      value == null ? '-' : '฿${formatter.format(value!)}',
      style: style.copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
    );
  }
}

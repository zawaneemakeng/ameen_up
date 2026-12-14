import 'package:ameenx/core/theme/app_colors.dart';
import 'package:ameenx/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';

/// แถว "ป้าย ... ค่า" ของกล่องรายละเอียด — ป้ายเทาซ้าย ค่าเข้มชิดขวา
///
/// เคยมีคลาส `_DetailRow` ก๊อปไว้ 4 ที่ (หน้าบัญชี, หน้าหุ้น, ชีตรายละเอียดหุ้น,
/// ประวัติผ่อนสินเชื่อ) ต่างกันแค่ว่าตรึงความกว้างป้ายกับบีบค่าเหลือบรรทัดเดียว
/// หรือไม่ — รวมมาเป็นตัวนี้ตัวเดียว คุมสไตล์แถวรายละเอียดทั้งแอปจากที่นี่
class DetailRow extends StatelessWidget {
  final String label;
  final String value;

  /// ตรึงความกว้างคอลัมน์ป้าย ให้ค่าของทุกแถวในกล่องเริ่มตรงกัน
  /// null = ป้ายกว้างเท่าข้อความ แล้วดันค่าไปชิดขวา
  final double? labelWidth;

  /// บีบค่าให้เหลือบรรทัดเดียวแล้วตัดท้ายด้วย …
  /// false = ค่ายาวตัดขึ้นบรรทัดใหม่ได้
  final bool singleLine;

  const DetailRow({
    super.key,
    required this.label,
    required this.value,
    this.labelWidth,
    this.singleLine = false,
  });

  /// แถวในกล่องที่มีหลายแถว — ตรึงป้าย [alignedLabelWidth] ให้ค่าเรียงเป็นคอลัมน์
  /// เดียวกัน และบีบค่าเหลือบรรทัดเดียว กันแถวสูงไม่เท่ากัน
  const DetailRow.aligned({super.key, required this.label, required this.value})
    : labelWidth = alignedLabelWidth,
      singleLine = true;

  /// ความกว้างคอลัมน์ป้ายของ [DetailRow.aligned]
  static const double alignedLabelWidth = 120;

  @override
  Widget build(BuildContext context) {
    final labelText = Text(
      label,
      style: AppTextStyles.s14.copyWith(
        color: AppColors.textSecondary,
        fontWeight: FontWeight.w500,
      ),
    );

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        labelWidth == null
            ? labelText
            : SizedBox(width: labelWidth, child: labelText),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: AppTextStyles.s14.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
            maxLines: singleLine ? 1 : null,
            overflow: singleLine ? TextOverflow.ellipsis : null,
          ),
        ),
      ],
    );
  }
}

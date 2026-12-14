import 'package:ameenx/core/theme/app_colors.dart';
import 'package:ameenx/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

/// 1 บรรทัดในใบเสร็จ — label ชิดซ้าย value ชิดขวา
class ReceiptRow {
  final String label;
  final String value;
  final Color? valueColor;

  const ReceiptRow(this.label, this.value, {this.valueColor});
}

/// ใบเสร็จย่อของรายการเดียว เปิดตอนแตะรายการในลิสต์
///
/// ใช้ร่วมกันระหว่างหน้าความเคลื่อนไหวบัญชีกับ "ทำรายการล่าสุด" หน้าแรก
/// ⚠️ อย่าก็อปโครงนี้ไปวางที่อื่นอีก — เคยมีสองชุดแล้วหน้าตาเพี้ยนออกจากกัน
Future<void> showTransactionReceiptSheet(
  BuildContext context, {
  required List<ReceiptRow> rows,
  String title = 'รายละเอียดรายการ',
}) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (_) => TransactionReceiptSheet(rows: rows, title: title),
  );
}

class TransactionReceiptSheet extends StatelessWidget {
  final List<ReceiptRow> rows;
  final String title;

  const TransactionReceiptSheet({
    super.key,
    required this.rows,
    this.title = 'รายละเอียดรายการ',
  });

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.85,
      ),
      // พื้นหลังขาว+มุมโค้งอยู่นอก SafeArea เพื่อให้ทาสีเต็มถึงขอบจอจริง
      child: DecoratedBox(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: SingleChildScrollView(
          child: SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: Column(
                spacing: 12,
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // ⚠️ drag handle บางๆ ตรงกลาง — บอก user ว่านี่คือ sheet ลากปิดได้
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.border,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),

                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.s16.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const Gap(8),

                  for (final row in rows) _ReceiptRowView(row),

                  const Gap(10),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ReceiptRowView extends StatelessWidget {
  final ReceiptRow row;

  const _ReceiptRowView(this.row);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            row.label,
            style: AppTextStyles.s14.copyWith(
              color: row.valueColor,
              fontWeight: FontWeight.w500,
            ),
          ),
          Flexible(
            child: Text(
              row.value,
              textAlign: TextAlign.right,
              style: AppTextStyles.s14.copyWith(
                color: row.valueColor,
                fontWeight: FontWeight.w600,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

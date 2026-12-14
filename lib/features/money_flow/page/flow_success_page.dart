import 'package:ameenx/core/router/app_routes.dart';
import 'package:ameenx/core/theme/app_colors.dart';
import 'package:ameenx/core/theme/app_text_styles.dart';
import 'package:ameenx/core/utils/thai_date_utils.dart';
import 'package:ameenx/features/money_flow/widgets/flow_widgets.dart';
import 'package:ameenx/widget/detail_row.dart';
import 'package:ameenx/widget/transaction_receipt_sheet.dart' show ReceiptRow;
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';

/// หน้าทำรายการสำเร็จ (สลิป) ใช้ร่วมกันทั้งโอนเงินและชำระเงิน
/// TODO: เลขที่รายการ/เวลาเป็น mock — ใช้ค่าจาก response ของ confirm เมื่อต่อ API
/// TODO: ปุ่มบันทึกสลิป / แชร์ ยังไม่ทำงาน
class FlowSuccessPage extends StatelessWidget {
  final String title;
  final double amount;
  final List<ReceiptRow> rows;

  const FlowSuccessPage({
    super.key,
    required this.title,
    required this.amount,
    required this.rows,
  });

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    return PopScope(
      canPop: false,
      child: FlowPageLayout(
        title: '',
        showBack: false,
        top: Column(
          children: [
            const CircleAvatar(
              radius: 32,
              backgroundColor: AppColors.success,
              child: Icon(Icons.check, color: Colors.white, size: 36),
            ),
            const Gap(12),
            Text(
              title,
              style: AppTextStyles.s18.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const Gap(2),
            Text(
              '${ThaiDateUtils.formatDateFull(now)} · '
              '${ThaiDateUtils.formatTime(now)} น.',
              style: AppTextStyles.s12.copyWith(color: AppColors.textSecondary),
            ),
          ],
        ),
        sheet: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
          children: [
            Row(
              children: [
                Image.asset('assets/logo/logo_tran.png', width: 56, height: 56),
                const Spacer(),
                Text(
                  baht(amount),
                  style: AppTextStyles.s24.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
            const Divider(height: 24, color: AppColors.divider),
            Column(
              spacing: 12,
              children: [
                for (final r in rows)
                  DetailRow.aligned(label: r.label, value: r.value),
                DetailRow.aligned(
                  label: 'เลขที่รายการ',
                  value: 'TX${now.millisecondsSinceEpoch ~/ 1000}',
                ),
              ],
            ),
            const Gap(20),
            Row(
              spacing: 10,
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.download_outlined, size: 18),
                    label: const Text('บันทึกสลิป'),
                  ),
                ),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.share_outlined, size: 18),
                    label: const Text('แชร์'),
                  ),
                ),
              ],
            ),
          ],
        ),
        bottom: FlowPrimaryButton(
          label: 'กลับหน้าหลัก',
          onPressed: () => context.go(AppRoutes.home),
        ),
      ),
    );
  }
}

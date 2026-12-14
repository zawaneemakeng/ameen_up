import 'package:ameenx/core/router/app_routes.dart';
import 'package:ameenx/core/theme/app_colors.dart';
import 'package:ameenx/core/theme/app_text_styles.dart';
import 'package:ameenx/core/utils/thai_date_utils.dart';
import 'package:ameenx/features/money_flow/widgets/flow_widgets.dart';
import 'package:ameenx/widget/detail_row.dart';
import 'package:ameenx/widget/home_menu_button.dart';
import 'package:ameenx/widget/transaction_receipt_sheet.dart' show ReceiptRow;
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';

/// หน้าทำรายการสำเร็จ (สลิป) ใช้ร่วมกันทั้งโอนเงินและชำระเงิน
/// TODO: เลขที่รายการ/เวลาเป็น mock — ใช้ค่าจาก response ของ confirm เมื่อต่อ API
/// TODO: ปุ่มบันทึกสลิป / แชร์ / รายการโปรด ยังไม่ทำงาน
class FlowSuccessPage extends StatelessWidget {
  final String title;
  final double amount;
  final List<ReceiptRow> rows;
  final FlowParty? from;
  final FlowParty? to;

  const FlowSuccessPage({
    super.key,
    required this.title,
    required this.amount,
    required this.rows,
    this.from,
    this.to,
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
            Center(
              child: Text(
                baht(amount),
                style: AppTextStyles.s24.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
            ),
            const Divider(height: 24, color: AppColors.divider),
            if (from != null && to != null) ...[
              FlowFromTo(from: from!, to: to!),
              const Gap(16),
            ],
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
          ],
        ),
        bottom: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ปุ่มวงกลมไอคอน + ชื่อ แบบเมนูหน้า Home (ย่อขนาด) วางติดปุ่มกลับหน้าหลัก
            Row(
              children: [
                Expanded(
                  child: HomeMenuButton(
                    icon: HugeIcons.strokeRoundedDownload04,
                    label: 'บันทึกสลิป',
                    onTap: () {},
                    backgroundColor: _actionCircleColor,
                    circleSize: 46,
                    height: null,
                  ),
                ),
                Expanded(
                  child: HomeMenuButton(
                    icon: HugeIcons.strokeRoundedShare08,
                    label: 'แชร์',
                    onTap: () {},
                    backgroundColor: _actionCircleColor,
                    circleSize: 46,
                    height: null,
                  ),
                ),
                Expanded(
                  child: HomeMenuButton(
                    icon: HugeIcons.strokeRoundedFavourite,
                    label: 'รายการโปรด',
                    onTap: () {},
                    backgroundColor: _actionCircleColor,
                    circleSize: 46,
                    height: null,
                  ),
                ),
              ],
            ),
            const Gap(12),
            FlowPrimaryButton(
              label: 'กลับหน้าหลัก',
              onPressed: () => context.go(AppRoutes.home),
            ),
          ],
        ),
      ),
    );
  }
}

/// พื้นวงกลมเทาของปุ่มบันทึกสลิป / แชร์ / รายการโปรด
const _actionCircleColor = AppColors.background;

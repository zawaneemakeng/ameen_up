import 'package:ameenx/core/router/app_routes.dart';
import 'package:ameenx/core/theme/app_colors.dart';
import 'package:ameenx/core/theme/app_text_styles.dart';
import 'package:ameenx/core/utils/thai_date_utils.dart';
import 'package:ameenx/features/money_flow/page/flow_success_page.dart';
import 'package:ameenx/features/money_flow/widgets/flow_widgets.dart';
import 'package:ameenx/widget/detail_row.dart';
import 'package:ameenx/widget/transaction_receipt_sheet.dart' show ReceiptRow;
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';

/// หน้า "ตรวจสอบและยืนยัน" ใช้ร่วมกันทั้งโอนเงินและชำระเงิน
///
/// ลำดับตาม nurul_plus: ฟอร์ม -> inquiry (หน้านี้) -> ใส่ PIN -> สำเร็จ
/// PIN ตรวจกับ backend จริงผ่าน StepUpBloc (หน้า PinEntryPage เดิม โหมดกดยกเลิกได้)
/// TODO: ตอนต่อ API — หลัง PIN ผ่านให้ยิง confirm จริงก่อนไปหน้าสำเร็จ
class FlowConfirmPage extends StatelessWidget {
  final double amount;
  final double fee;
  final List<ReceiptRow> rows;
  final String amountLabel;
  final String confirmLabel;
  final String successTitle;
  final String pinSubtitle;

  /// ต้นทาง/ปลายทาง — ใส่ทั้งคู่จะแสดงบล็อก จาก -> ไปยัง เหนือรายละเอียด
  final FlowParty? from;
  final FlowParty? to;

  const FlowConfirmPage({
    super.key,
    required this.amount,
    required this.rows,
    required this.pinSubtitle,
    this.fee = 0,
    this.amountLabel = 'จำนวนเงิน',
    this.confirmLabel = 'ยืนยัน',
    this.successTitle = 'ทำรายการสำเร็จ',
    this.from,
    this.to,
  });

  List<ReceiptRow> get _allRows => [
    ...rows,
    ReceiptRow('ค่าธรรมเนียม', baht(fee)),
  ];

  Future<void> _confirm(BuildContext context) async {
    final verified = await context.push<bool>(
      AppRoutes.pinEntry,
      extra: {'cancellable': true, 'subtitle': pinSubtitle},
    );
    if (verified != true || !context.mounted) return;

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => FlowSuccessPage(
          title: successTitle,
          amount: amount,
          rows: _allRows,
          from: from,
          to: to,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FlowPageLayout(
      title: 'ตรวจสอบและยืนยัน',
      top: Column(
        children: [
          Text(
            amountLabel,
            style: AppTextStyles.s14.copyWith(color: AppColors.textSecondary),
          ),
          const Gap(4),
          Text(
            baht(amount),
            style: AppTextStyles.s24.copyWith(
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
      sheet: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
        children: [
          const Gap(16),
          if (from != null && to != null) ...[
            FlowFromTo(from: from!, to: to!),
            const Gap(16),
          ],
          Column(
            spacing: 12,
            children: [
              for (final r in _allRows)
                DetailRow.aligned(label: r.label, value: r.value),
              DetailRow.aligned(
                label: 'วันที่ทำรายการ',
                value: ThaiDateUtils.formatDateFull(DateTime.now()),
              ),
            ],
          ),
        ],
      ),
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ติดปุ่มยืนยัน — เห็นตลอดไม่ว่ารายการจะยาวแค่ไหน
          Text(
            'โปรดตรวจสอบข้อมูลให้ถูกต้องก่อนยืนยัน',
            textAlign: TextAlign.center,
            style: AppTextStyles.s12.copyWith(
              color: AppColors.textSecondary,
              height: 1.5,
            ),
          ),
          const Gap(8),
          FlowPrimaryButton(
            label: confirmLabel,
            onPressed: () => _confirm(context),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              'ยกเลิก',
              style: AppTextStyles.s14.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

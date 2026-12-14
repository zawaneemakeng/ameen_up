import 'package:ameenx/core/router/app_routes.dart';
import 'package:ameenx/core/theme/app_colors.dart';
import 'package:ameenx/core/theme/app_text_styles.dart';
import 'package:ameenx/core/utils/thai_date_utils.dart';
import 'package:ameenx/data/models/loan_payment_models.dart';
import 'package:ameenx/features/loan/bloc/loan_payment_cubit.dart';
import 'package:ameenx/widget/app_refresh.dart';
import 'package:ameenx/widget/detail_row.dart';
import 'package:ameenx/widget/select_date_sheet/year_selector.dart';
import 'package:ameenx/widget/splash_loading_view.dart';
import 'package:ameenx/widget/error_view.dart';
import 'package:ameenx/core/utils/number_format.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';

class LoanPaymentHistoryView extends StatelessWidget {
  final String lcontId;

  /// สิ่งที่หน้าที่ครอบอยู่อยากโหลดใหม่พร้อมกันตอนผู้ใช้ดึงรีเฟรช
  /// (หน้าสัญญาสินเชื่อส่งการโหลดยอดในการ์ดมา — ไม่งั้นลิสต์ใหม่แต่ยอดค้างของเก่า)
  final Future<void> Function()? onRefreshExtra;

  const LoanPaymentHistoryView({
    super.key,
    required this.lcontId,
    this.onRefreshExtra,
  });

  Future<void> _refresh(BuildContext context, int year) {
    return Future.wait([
      context.read<LoanPaymentCubit>().load(lcontId: lcontId, year: year),
      if (onRefreshExtra != null) onRefreshExtra!(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<LoanPaymentCubit, LoanPaymentState>(
      listener: (context, state) {
        if (state is LoanPaymentFailure && state.needsStepUp) {
          _handleStepUpRequired(context, state.year);
        }
      },
      builder: (context, state) {
        final currentYear = switch (state) {
          LoanPaymentLoading(:final year) => year,
          LoanPaymentLoaded(:final year) => year,
          LoanPaymentFailure(:final year) => year,
          _ => DateTime.now().year,
        };

        return Column(
          children: [
            YearSelector(
              title: 'ประวัติการชำระ',
              selectedYear: currentYear,
              onChanged: (year) => context.read<LoanPaymentCubit>().load(
                lcontId: lcontId,
                year: year,
              ),
            ),

            Expanded(
              child: switch (state) {
                LoanPaymentLoading() ||
                LoanPaymentInitial() => const Center(child: LoadingView()),
                LoanPaymentLoaded(:final items) => AppRefresh(
                  onRefresh: () => _refresh(context, currentYear),
                  child: _PaymentListView(items, lcontId: lcontId),
                ),
                LoanPaymentFailure(:final message, :final needsStepUp) =>
                  needsStepUp
                      ? const Center(child: LoadingView())
                      : AppRefresh(
                          onRefresh: () => _refresh(context, currentYear),
                          child: AppRefreshFill(
                            child: ErrorView(
                              message: message,
                              onRetry: () => context
                                  .read<LoanPaymentCubit>()
                                  .load(lcontId: lcontId, year: currentYear),
                            ),
                          ),
                        ),
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> _handleStepUpRequired(BuildContext context, int year) async {
    final stepUpSuccess = await context.push<bool>(AppRoutes.pinEntry);
    if (!context.mounted) return;

    if (stepUpSuccess == true) {
      context.read<LoanPaymentCubit>().load(lcontId: lcontId, year: year);
    } else {
      context.pop();
    }
  }
}

class _PaymentListView extends StatelessWidget {
  final List<LoanPaymentItem> items;
  final String lcontId;
  const _PaymentListView(this.items, {required this.lcontId});

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 16,
          children: [
            Image.asset('assets/image/empty-box.png', width: 76, height: 76),
            Text(
              'ปีนี้ยังไม่มีรายการนะ',
              style: AppTextStyles.s14.copyWith(color: AppColors.textSecondary),
            ),
            Gap(50),
          ],
        ),
      );
    }

    // เรียงล่าสุดก่อน (ใหม่ -> เก่า) รายการที่ไม่มีวันที่ไปกองท้ายสุด
    // ⚠️ ไม่ group ตามวันแล้ว — ลิสต์เรียบแบบหน้าปันผล วันที่อยู่ในแต่ละแถวเอง
    final withDate = items.where((e) => e.lpdDate != null).toList()
      ..sort((a, b) => b.lpdDate!.compareTo(a.lpdDate!));
    final ordered = [...withDate, ...items.where((e) => e.lpdDate == null)];

    return ListView.separated(
      padding: const EdgeInsets.symmetric(vertical: 16),
      itemCount: ordered.length,
      separatorBuilder: (_, _) =>
          const Divider(height: 0.6, color: AppColors.divider),
      itemBuilder: (context, index) {
        final item = ordered[index];
        return _PaymentTile(
          item,
          lcontId: lcontId,
          dateLabel: item.lpdDate != null
              ? ThaiDateUtils.dateGroupLabel(item.lpdDate!)
              : 'ไม่ระบุวันที่',
        );
      },
    );
  }
}

class _PaymentTile extends StatelessWidget {
  final LoanPaymentItem item;
  final String lcontId;

  final String dateLabel;

  const _PaymentTile(
    this.item, {
    required this.dateLabel,
    required this.lcontId,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: () => _showReceiptSheet(context),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                spacing: 4,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    dateLabel,
                    style: AppTextStyles.s12.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  Text(
                    (item.remark != null && item.remark!.isNotEmpty)
                        ? item.remark!
                        : 'ชำระสินเชื่อ',
                    style: AppTextStyles.s14.copyWith(
                      color: AppColors.textField,
                    ),
                  ),
                ],
              ),
            ),
            const Gap(12),
            Text(
              item.sumSal != null ? '฿${formatter.format(item.sumSal!)}' : '-',
              style: AppTextStyles.s14.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(width: 4),
            const Icon(
              Icons.keyboard_arrow_down,
              size: 22,
              color: AppColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }

  void _showReceiptSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetContext) =>
          _LoanPaymentReceiptSheet(item: item, lcontId: lcontId),
    );
  }
}

class _LoanPaymentReceiptSheet extends StatelessWidget {
  final LoanPaymentItem item;
  final String lcontId;
  const _LoanPaymentReceiptSheet({required this.item, required this.lcontId});

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.85,
      ),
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

                  Column(
                    spacing: 4,
                    children: [
                      Text(
                        'รายละเอียดการชำระสินเชื่อ',
                        style: AppTextStyles.s16.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  const Gap(8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "เลขที่ใบเสร็จ",
                        style: AppTextStyles.s14.copyWith(
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      InkWell(
                        onTap: () {
                          // ⚠️ ต้องคว้า GoRouter ไว้ก่อน pop — หลัง pop แล้ว context
                          // ถูก deactivate การเรียก context.push() ต่อจะพัง
                          final router = GoRouter.of(context);
                          Navigator.of(context).pop();
                          router.push(
                            AppRoutes.loanPaymentReceipt,
                            extra: (item: item, lcontId: lcontId),
                          );
                        },
                        child: Row(
                          children: [
                            Text(
                              item.lregRecno ?? '-',
                              textAlign: TextAlign.right,
                              style: AppTextStyles.s14.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w600,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Icon(
                              Icons.arrow_forward_ios_rounded,
                              size: 16,
                              color: AppColors.primary,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  DetailRow(
                    label: 'จำนวนเงิน',
                    value: item.sumSal != null
                        ? '฿${formatter.format(item.sumSal!)}'
                        : '-',
                  ),
                  DetailRow(
                    label: 'วันที่ชำระ',
                    value: item.lpdDate != null
                        ? ThaiDateUtils.formatDateFull(item.lpdDate!)
                        : '-',
                  ),
                  if (item.remark != null && item.remark!.isNotEmpty) ...[
                    DetailRow(label: 'หมายเหตุ', value: item.remark!),
                  ],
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

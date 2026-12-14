import 'package:ameenx/core/di/injection.dart' show getIt;
import 'package:ameenx/core/router/app_routes.dart';
import 'package:ameenx/core/theme/app_colors.dart';
import 'package:ameenx/core/theme/app_text_styles.dart';
import 'package:ameenx/core/utils/thai_date_utils.dart';
import 'package:ameenx/data/models/share_payment_models.dart';
import 'package:ameenx/features/share/cubit/share_payment_cubit/share_payment_cubit.dart';
import 'package:ameenx/widget/app_refresh.dart';
import 'package:ameenx/widget/detail_row.dart';
import 'package:ameenx/widget/select_date_sheet/year_selector.dart';
import 'package:ameenx/widget/skeleton/share_payment_skeleton.dart';
import 'package:ameenx/widget/error_view.dart';
import 'package:ameenx/core/utils/number_format.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';

int toBuddhistYear(int ceYear) => ceYear + 543;

class SharePaymentPage extends StatelessWidget {
  /// สิ่งที่หน้าที่ครอบอยู่อยากโหลดใหม่พร้อมกันตอนผู้ใช้ดึงรีเฟรช
  /// (หน้าหุ้นของฉันส่งการโหลดยอดหุ้นด้านบนมา — ไม่งั้นลิสต์ใหม่แต่ยอดค้างของเก่า)
  final Future<void> Function()? onRefreshExtra;

  const SharePaymentPage({super.key, this.onRefreshExtra});

  Future<void> _refresh(BuildContext context, int year) {
    return Future.wait([
      context.read<SharePaymentCubit>().load(year: year),
      if (onRefreshExtra != null) onRefreshExtra!(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<SharePaymentCubit>()..load(),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: BlocConsumer<SharePaymentCubit, SharePaymentState>(
          listener: (context, state) {
            if (state is SharePaymentFailure && state.needsStepUp) {
              // step_up_token หมดอายุระหว่างอยู่หน้านี้พอดี -> เด้งกลับไปใส่ PIN ใหม่
              _handleStepUpRequired(context, state.year);
            }
          },
          builder: (context, state) {
            final currentYear = switch (state) {
              SharePaymentLoading(:final year) => year,
              SharePaymentLoaded(:final year) => year,
              SharePaymentFailure(:final year) => year,
              _ => DateTime.now().year,
            };

            return Column(
              children: [
                YearSelector(
                  title: 'ประวัติการชำระหุ้น',
                  selectedYear: currentYear,
                  onChanged: (year) {
                    context.read<SharePaymentCubit>().load(year: year);
                  },
                ),
                Expanded(
                  child: switch (state) {
                    SharePaymentLoading() || SharePaymentInitial() =>
                      const Center(child: SharePaymentSkeleton()),
                    SharePaymentLoaded(:final items) => Column(
                      children: [
                        Expanded(
                          child: AppRefresh(
                            onRefresh: () => _refresh(context, currentYear),
                            child: SharePaymentHistoryListView(items),
                          ),
                        ),
                      ],
                    ),
                    SharePaymentFailure(:final message, :final needsStepUp) =>
                      needsStepUp
                          ? const Center(child: SharePaymentSkeleton())
                          : AppRefresh(
                              onRefresh: () => _refresh(context, currentYear),
                              child: AppRefreshFill(
                                child: ErrorView(
                                  message: message,
                                  onRetry: () => context
                                      .read<SharePaymentCubit>()
                                      .load(year: currentYear),
                                ),
                              ),
                            ),
                  },
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Future<void> _handleStepUpRequired(BuildContext context, int year) async {
    final stepUpSuccess = await context.push<bool>(AppRoutes.pinEntry);
    if (!context.mounted) return;

    if (stepUpSuccess == true) {
      context.read<SharePaymentCubit>().load(year: year); // ลองปีเดิมซ้ำ
    } else {
      context.pop(); // ยกเลิก -> กลับไปหน้าก่อนหน้า
    }
  }
}

class SharePaymentHistoryListView extends StatelessWidget {
  final List<SharePaymentItem> items;
  const SharePaymentHistoryListView(this.items, {super.key});

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return const Center(child: Text('ไม่พบประวัติการชำระหุ้นในปีนี้'));
    }

    final withDate = items.where((e) => e.tmpDateRec != null).toList()
      ..sort((a, b) => b.tmpDateRec!.compareTo(a.tmpDateRec!));
    final ordered = [...withDate, ...items.where((e) => e.tmpDateRec == null)];

    return ListView.separated(
      padding: const EdgeInsets.all(2),
      itemCount: ordered.length,
      separatorBuilder: (_, _) =>
          const Divider(height: 0.6, color: AppColors.divider),
      itemBuilder: (context, index) {
        final item = ordered[index];
        return _HistoryCard(
          item,
          dateLabel: item.tmpDateRec != null
              ? ThaiDateUtils.dateGroupLabel(item.tmpDateRec!)
              : 'ไม่ระบุวันที่',
        );
      },
    );
  }
}

class _HistoryCard extends StatelessWidget {
  final SharePaymentItem item;

  /// วันที่ของรายการ (เช่น "วันนี้" / "10 ส.ค. 69") — เดิมอยู่เป็นหัวข้อกลุ่ม
  final String dateLabel;

  const _HistoryCard(this.item, {required this.dateLabel});

  @override
  Widget build(BuildContext context) {
    final time = item.tmpDateRec != null
        ? ThaiDateUtils.formatTime(item.tmpDateRec!)
        : null;

    return InkWell(
      borderRadius: BorderRadius.circular(12),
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
                    time != null ? dateLabel : dateLabel,
                    style: AppTextStyles.s12.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  Text(
                    'ชำระหุ้น',
                    style: AppTextStyles.s14.copyWith(
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),

            const Gap(12),
            Column(
              spacing: 4,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '$time น.',
                  style: AppTextStyles.s12.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                Text(
                  item.tmpShareBht != null
                      ? '฿${formatter.format(item.tmpShareBht!)}'
                      : '-',
                  style: AppTextStyles.s14.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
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
    showSharePaymentReceiptSheet(context, item: item);
  }
}

/// เปิด sheet รายละเอียดการชำระหุ้น 1 ใบ — ใช้ร่วมกันระหว่างหน้าประวัติหุ้นกับ
/// "ทำรายการล่าสุด" หน้าแรก ⚠️ อย่าก็อปโครงนี้ไปวางที่อื่นอีก เคยมีสองชุดแล้วหน้าตาเพี้ยน
Future<void> showSharePaymentReceiptSheet(
  BuildContext context, {
  required SharePaymentItem item,
}) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (sheetContext) => SharePaymentReceiptSheet(item: item),
  );
}

class SharePaymentReceiptSheet extends StatelessWidget {
  final SharePaymentItem item;
  const SharePaymentReceiptSheet({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.85,
      ),
      // พื้นหลังขาว + มุมโค้งอยู่นอก SafeArea เพื่อทาสีเต็มถึงขอบจอ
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

                  Column(
                    children: [
                      Text(
                        'รายละเอียดการชำระหุ้น',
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
                          Navigator.of(context).pop();
                          context.push(
                            AppRoutes.sharePaymentReceipt,
                            extra: item,
                          );
                        },
                        child: Row(
                          spacing: 2.0,
                          children: [
                            Text(
                              item.slipNo,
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
                    value: item.tmpShareBht != null
                        ? '฿${formatter.format(item.tmpShareBht!)}'
                        : '-',
                  ),
                  if (item.tmpShareQty != null) ...[
                    DetailRow(
                      label: 'จำนวนหุ้น',
                      value: '${item.tmpShareQty} หุ้น',
                    ),
                  ],
                  if (item.shrSumBth != null) ...[
                    DetailRow(
                      label: 'ยอดหุ้นสะสม',
                      value: '฿${formatter.format(item.shrSumBth!)}',
                    ),
                  ],
                  DetailRow(
                    label: 'วันที่ทำรายการ',
                    value: item.tmpDateRec != null
                        ? '${ThaiDateUtils.formatDateFull(item.tmpDateRec!)} ${ThaiDateUtils.formatTime(item.tmpDateRec!)}'
                        : '-',
                  ),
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

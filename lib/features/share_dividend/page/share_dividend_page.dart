import 'package:ameenx/core/router/app_routes.dart';
import 'package:ameenx/core/theme/app_colors.dart';
import 'package:ameenx/core/theme/app_text_styles.dart';
import 'package:ameenx/core/utils/thai_date_utils.dart';
import 'package:ameenx/data/models/share_dividend_models.dart';
import 'package:ameenx/features/share_dividend/cubit/share_dividend_cubit.dart';
import 'package:ameenx/widget/app_refresh.dart';
import 'package:ameenx/widget/app_topic.dart';
import 'package:ameenx/widget/bg_back.dart';
import 'package:ameenx/widget/skeleton/dividend_history_skeleton.dart';
import 'package:ameenx/widget/splash_loading_view.dart';
import 'package:ameenx/widget/error_view.dart';
import 'package:ameenx/core/utils/number_format.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/di/injection.dart';

class ShareDividendPage extends StatelessWidget {
  const ShareDividendPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<ShareDividendCubit>()..load(),
      child: Scaffold(
        body: Stack(
          children: [
            BGBack(title: 'เงินปันผลของฉัน'),
            Positioned.fill(
              child: Column(
                children: [
                  Expanded(
                    child: BlocConsumer<ShareDividendCubit, ShareDividendState>(
                      listener: (context, state) {
                        if (state is ShareDividendFailure &&
                            state.needsStepUp) {
                          _handleStepUpRequired(context);
                        }
                      },
                      builder: (context, state) {
                        final (header, body) = switch (state) {
                          ShareDividendLoading() || ShareDividendInitial() => (
                            const Column(
                              children: [Gap(100), _DividendSkeleton()],
                            ),
                            // หัวข้อเป็น label คงที่ โชว์ตรงๆ ไม่ต้อง skeleton
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                    4,
                                    4,
                                    4,
                                    10,
                                  ),
                                  child: Text(
                                    'ประวัติการจ่ายปันผล',
                                    style: AppTextStyles.s18.copyWith(
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ),
                                const Expanded(
                                  child: DividendHistorySkeleton(),
                                ),
                              ],
                            ),
                          ),
                          ShareDividendLoaded(:final items, :final hasMore) => (
                            // slot แรกคือ header เหนือการ์ดขาว ต้องเว้น Gap(100) เสมอ
                            items.isEmpty
                                ? const Column(children: [Gap(100)])
                                : Column(
                                    children: [
                                      const Gap(100),
                                      _DividendBalanceHeader(
                                        latest: items.first,
                                      ),
                                      const Gap(24),
                                    ],
                                  ),
                            items.isEmpty
                                ? const AppRefreshFill(
                                    child: _EmptyDividendView(),
                                  )
                                : DividendHistoryListView(
                                    items: items,
                                    hasMore: hasMore,

                                    onShowAll: () => context.push(
                                      AppRoutes.shareDividendHistory,
                                    ),
                                  ),
                          ),
                          // state นี้กับ Loaded ที่ items ว่าง = เรื่องเดียวกันในสายตาผู้ใช้
                          ShareDividendEmpty() => (
                            const Column(children: [Gap(100)]),
                            const AppRefreshFill(child: _EmptyDividendView()),
                          ),
                          ShareDividendFailure(
                            :final message,
                            :final needsStepUp,
                          ) =>
                            (
                              const SizedBox.shrink(),
                              needsStepUp
                                  ? const Center(child: LoadingView())
                                  : AppRefreshFill(
                                      child: ErrorView(
                                        message: message,
                                        onRetry: () => context
                                            .read<ShareDividendCubit>()
                                            .load(),
                                      ),
                                    ),
                            ),
                        };

                        return Column(
                          children: [
                            header,
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.all(16),
                                margin: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: AppRefresh(
                                  onRefresh: () =>
                                      context.read<ShareDividendCubit>().load(),
                                  child: body,
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleStepUpRequired(BuildContext context) async {
    final stepUpSuccess = await context.push<bool>(AppRoutes.pinEntry);
    if (!context.mounted) return;

    if (stepUpSuccess == true) {
      context.read<ShareDividendCubit>().load();
    } else {
      context.pop();
    }
  }
}

/// ยังไม่มีข้อมูลปันผล — ใช้ทั้ง ShareDividendEmpty และ Loaded ที่ items ว่าง
class _EmptyDividendView extends StatelessWidget {
  const _EmptyDividendView();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: const BoxDecoration(
              color: AppColors.background,
              shape: BoxShape.circle,
            ),

            child: const Icon(
              Icons.pie_chart_outline_rounded,
              size: 34,
              color: AppColors.primary,
            ),
          ),
          const Gap(14),
          Text(
            'ยังไม่มีข้อมูลเงินปันผล',
            style: AppTextStyles.s16.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const Gap(6),
          Text(
            'สหกรณ์จ่ายเงินปันผลปีละครั้ง\nเมื่อมีการจ่ายปันผลแล้วจะแสดงที่นี่',
            textAlign: TextAlign.center,
            style: AppTextStyles.s12.copyWith(
              color: AppColors.textSecondary,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

/// สไตล์เดียวกับ _ShareBalanceHeader ของหน้าหุ้น — โชว์/ซ่อนยอดปันผลปีล่าสุดได้
class _DividendBalanceHeader extends StatelessWidget {
  final ShareDividendData latest;

  const _DividendBalanceHeader({required this.latest});

  @override
  Widget build(BuildContext context) {
    final year = int.tryParse(latest.shrYear);
    final yearLabel = year != null
        ? ThaiDateUtils.toBuddhistYear(year).toString()
        : latest.shrYear;

    return Column(
      children: [
        const Gap(32),
        Text(
          'เงินปันผลล่าสุด ปี $yearLabel',
          style: AppTextStyles.s14.copyWith(color: AppColors.textSecondary),
        ),
        const Gap(8),
        Text(
          latest.shrSumupDiv != null
              ? '฿${formatter.format(latest.shrSumupDiv!)}'
              : '-',
          style: AppTextStyles.s24.copyWith(
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}

/// Skeleton ตอนกำลังโหลด — สไตล์เดียวกับ Test2 ของหน้าหุ้น
class _DividendSkeleton extends StatelessWidget {
  const _DividendSkeleton();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Gap(22),
        Text(
          'ปันผลล่าสุด (บาท)',
          style: AppTextStyles.s14.copyWith(color: AppColors.textSecondary),
        ),
        const Gap(8),
        Text(
          '••••••••',
          style: AppTextStyles.s24.copyWith(
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}

class DividendHistoryListView extends StatelessWidget {
  final List<ShareDividendData> items;
  final bool hasMore;
  final VoidCallback onShowAll;

  const DividendHistoryListView({
    required this.items,
    required this.hasMore,
    required this.onShowAll,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: 8,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            AppTopic(title: 'ประวัติการจ่ายปันผล'),
            if (hasMore)
              InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: onShowAll,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 4,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'ดูทั้งหมด',
                        style: AppTextStyles.s12.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 2),
                      const Icon(
                        Icons.chevron_right,
                        size: 18,
                        color: AppColors.primary,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
        Expanded(
          child: items.isEmpty
              ? const Center(child: Text('ไม่พบข้อมูลเงินปันผล'))
              : ListView.separated(
                  padding: EdgeInsets.zero,
                  itemCount: items.length,
                  separatorBuilder: (_, _) =>
                      const Divider(height: 0.6, color: AppColors.divider),
                  itemBuilder: (context, index) => _DividendCard(items[index]),
                ),
        ),
      ],
    );
  }
}

class _DividendCard extends StatelessWidget {
  final ShareDividendData data;
  const _DividendCard(this.data);

  @override
  Widget build(BuildContext context) {
    final year = int.tryParse(data.shrYear);
    final yearLabel = year != null
        ? ThaiDateUtils.toBuddhistYear(year).toString()
        : data.shrYear;

    // ปีที่ยังไม่ประกาศจ่ายปันผล — sumup เป็น null (เช่นปีปัจจุบันที่ยังไม่ถึงรอบจ่าย)
    // ไม่โชว์ "-" เพราะอ่านแล้วเหมือนข้อมูลหาย ทั้งที่เป็นสถานะปกติ
    final announced = data.shrSumupDiv != null;

    return Padding(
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
                  'เงินปันผลปี $yearLabel',
                  style: AppTextStyles.s14.copyWith(color: AppColors.textField),
                ),
                if (announced)
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: 'อัตราปันผล ',
                          style: AppTextStyles.s12.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                        TextSpan(
                          text: data.shrRateDiv != null
                              ? '${data.shrRateDiv!.toStringAsFixed(2)}%'
                              : '-',
                          style: AppTextStyles.s12.copyWith(
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  Text(
                    'ยังไม่ประกาศจ่ายปันผล',
                    style: AppTextStyles.s12.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
              ],
            ),
          ),
          const Gap(12),
          // ยอดเงินคือข้อมูลหลักของแถว ให้หนักกว่าข้อความซ้ายเพื่อให้ตากวาดเจอก่อน
          if (announced)
            Text(
              '฿${formatter.format(data.shrSumupDiv!)}',
              style: AppTextStyles.s14.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
        ],
      ),
    );
  }
}

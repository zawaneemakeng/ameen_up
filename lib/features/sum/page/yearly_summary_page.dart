import 'package:ameenx/core/di/injection.dart';
import 'package:ameenx/core/router/app_routes.dart';
import 'package:ameenx/core/theme/app_colors.dart';
import 'package:ameenx/core/theme/app_text_styles.dart';
import 'package:ameenx/core/utils/format_currency.dart';
import 'package:ameenx/data/models/yearly_summary_models.dart';
import 'package:ameenx/features/sum/cubit/yearly_summary_cubit.dart';
import 'package:ameenx/widget/app_bar_header.dart';
import 'package:ameenx/widget/app_refresh.dart';
import 'package:ameenx/widget/month_year_selector.dart';
import 'package:ameenx/widget/splash_loading_view.dart';
import 'package:ameenx/widget/error_view.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class YearlySummaryPage extends StatelessWidget {
  const YearlySummaryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<YearlySummaryCubit>()..load(),
      child: Scaffold(
        body: BlocConsumer<YearlySummaryCubit, YearlySummaryState>(
          listener: (context, state) {
            if (state is YearlySummaryFailure && state.needsStepUp) {
              _handleStepUpRequired(context, state.year, state.month);
            }
          },
          builder: (context, state) {
            final currentYear = switch (state) {
              YearlySummaryLoading(:final year) => year,
              YearlySummaryLoaded(:final summary) => summary.year,
              YearlySummaryFailure(:final year) => year,
              _ => DateTime.now().year,
            };
            final currentMonth = switch (state) {
              YearlySummaryLoading(:final month) => month,
              YearlySummaryLoaded(:final summary) => summary.month,
              YearlySummaryFailure(:final month) => month,
              _ => DateTime.now().month,
            };

            Future<void> reload() => context.read<YearlySummaryCubit>().load(
              year: currentYear,
              month: currentMonth,
            );

            final periodSelector = MonthYearSelector(
              title: 'รายจ่ายตามหมวด',
              selectedYear: currentYear,
              selectedMonth: currentMonth,
              onChanged: (year, month) => context
                  .read<YearlySummaryCubit>()
                  .load(year: year, month: month),
            );

            return Stack(
              fit: StackFit.expand,
              children: [
                const AppBarHeader(title: 'รวมค่าใช้จ่าย'),
                SafeArea(
                  child: Align(
                    alignment: Alignment.topLeft,
                    child: BackButton(onPressed: () => context.pop()),
                  ),
                ),
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 56, 14, 14),
                    child: Column(
                      children: [
                        if (state is YearlySummaryFailure && !state.needsStepUp)
                          periodSelector,
                        Expanded(
                          child: switch (state) {
                            YearlySummaryInitial() || YearlySummaryLoading() =>
                              const Center(child: LoadingView()),
                            YearlySummaryLoaded(:final summary) => AppRefresh(
                              onRefresh: reload,
                              child: _SummaryView(
                                summary,
                                periodSelector: periodSelector,
                              ),
                            ),
                            YearlySummaryFailure(
                              :final message,
                              :final needsStepUp,
                            ) =>
                              needsStepUp
                                  ? const Center(child: LoadingView())
                                  : AppRefresh(
                                      onRefresh: reload,
                                      child: AppRefreshFill(
                                        child: ErrorView(
                                          message: message,
                                          onRetry: reload,
                                        ),
                                      ),
                                    ),
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Future<void> _handleStepUpRequired(
    BuildContext context,
    int year,
    int month,
  ) async {
    final stepUpSuccess = await context.push<bool>(AppRoutes.pinEntry);
    if (!context.mounted) return;

    if (stepUpSuccess == true) {
      context.read<YearlySummaryCubit>().load(year: year, month: month);
    } else {
      context.read<YearlySummaryCubit>().cancelStepUp(year, month);
    }
  }
}

class _SummaryView extends StatelessWidget {
  final YearlySummaryResponse summary;

  final MonthYearSelector periodSelector;

  const _SummaryView(this.summary, {required this.periodSelector});

  @override
  Widget build(BuildContext context) {
    final categories = [
      (
        label: 'หุ้น',
        amount: summary.sharePaid,
        icon: HugeIcons.strokeRoundedUserGroup03,
        color: AppColors.textSecondary,
      ),
      (
        label: 'บัญชี (ถอนเงิน)',
        amount: summary.accountWithdraw,
        icon: HugeIcons.strokeRoundedCreditCard,
        color: AppColors.primary,
      ),
      (
        label: 'สินเชื่อ',
        amount: summary.loanPaid,
        icon: HugeIcons.strokeRoundedSaveMoneyDollar,
        color: const Color(0xFFFF9F45),
      ),
    ].where((category) => category.amount.abs() >= 0.005).toList();
    return ListView(
      padding: const EdgeInsets.only(top: 24, bottom: 12),
      children: [
        _TotalsHeader(summary),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              periodSelector,
              const SizedBox(height: 8),
              if (categories.isEmpty)
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      spacing: 14,
                      children: [
                        Gap(50),
                        Image.asset(
                          'assets/image/empty-box.png',
                          width: 80,
                          height: 80,
                        ),
                        Text(
                          'เดือนนี้ยังไม่มีรายการนะ',
                          style: AppTextStyles.s14.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                        Gap(50),
                      ],
                    ),
                  ),
                )
              else ...[
                const SizedBox(height: 10),
                ExcludeSemantics(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(7),
                    child: SizedBox(
                      height: 20,
                      child: Row(
                        spacing: 3,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (final category in categories)
                            Expanded(
                              flex: (category.amount.abs() * 100).round(),
                              child: ColoredBox(color: category.color),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                for (final category in categories)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          spacing: 8,
                          children: [
                            Center(
                              child: HugeIcon(
                                icon: category.icon,
                                size: 18,
                                color: category.color,
                              ),
                            ),

                            Text(category.label, style: AppTextStyles.s14),
                          ],
                        ),
                        Text(
                          '${numberFormatter.format(-category.amount)} บาท',
                          textAlign: TextAlign.end,
                          style: AppTextStyles.s14.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// หัวหน้าจอ: ค่าใช้จ่ายรวมของงวดเป็นตัวเลขหลัก แล้วเงินเข้ากับสุทธิเป็นช่องเล็ก
///
/// ⚠️ เงินเข้าไม่ใช่ "ค่าใช้จ่าย" — ของเดิมเอามาห้อยเป็นบรรทัดสีเขียวใต้ยอดเงินออก
/// เลยอ่านเหมือนเป็นส่วนหนึ่งของยอดเดียวกัน ทั้งที่เป็นอีกตัวเลขคนละเรื่อง
/// ต้องแยกเป็นช่องของตัวเองให้เห็นว่าเทียบกัน และคู่กับยอดสุทธิจึงมีความหมาย
class _TotalsHeader extends StatelessWidget {
  final YearlySummaryResponse summary;

  const _TotalsHeader(this.summary);

  @override
  Widget build(BuildContext context) {
    final net = summary.totalIn - summary.totalOut;

    return Column(
      children: [
        Text(
          // ชื่อหน้าคือ "รวมค่าใช้จ่าย" — ป้ายยอดหลักต้องเรียกชื่อเดียวกัน
          // ไม่ใช่ "รวมเงินออก" ที่เป็นศัพท์คนละชุดกับหัวข้อหน้า
          'ค่าใช้จ่ายรวม (บาท)',
          textAlign: TextAlign.center,
          style: AppTextStyles.s14.copyWith(color: AppColors.textSecondary),
        ),
        const SizedBox(height: 8),
        Text(
          '฿${formatCurrency(summary.totalOut)}',
          textAlign: TextAlign.center,
          style: AppTextStyles.s24.copyWith(
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _MiniStat(
                label: 'เงินเข้า',
                text: '฿${formatCurrency(summary.totalIn)}',
                color: AppColors.deposit,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _MiniStat(
                label: 'สุทธิ',
                // เครื่องหมายบอกทิศทางเอง ไม่ต้องให้ผู้ใช้ไปลบเทียบสองยอดข้างบน
                text: '${net < 0 ? '-' : '+'}฿${formatCurrency(net.abs())}',
                color: net < 0 ? AppColors.withdraw : AppColors.deposit,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String label;
  final String text;
  final Color color;

  const _MiniStat({
    required this.label,
    required this.text,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTextStyles.s12.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 2),
          Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.s16.copyWith(
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

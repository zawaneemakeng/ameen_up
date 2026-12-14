import 'package:ameenx/core/constants/loan_type_assets.dart';
import 'package:ameenx/core/di/injection.dart';
import 'package:ameenx/core/router/app_routes.dart';
import 'package:ameenx/core/theme/app_colors.dart';
import 'package:ameenx/core/theme/app_text_styles.dart';
import 'package:ameenx/core/utils/format_currency.dart';
import 'package:ameenx/core/utils/text_mask.dart';
import 'package:ameenx/core/utils/thai_date_utils.dart';
import 'package:ameenx/data/models/guarantee_models.dart';
import 'package:ameenx/data/models/loan_detail_models.dart';
import 'package:ameenx/features/loan/bloc/loan_detail_cubit.dart';
import 'package:ameenx/widget/app_refresh.dart';
import 'package:ameenx/widget/splash_loading_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';

class LoanDetailPage extends StatelessWidget {
  final String lcontId;
  const LoanDetailPage({super.key, required this.lcontId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<LoanDetailCubit>()..load(lcontId: lcontId),
      child: Scaffold(
        appBar: AppBar(title: Text('รายละเอียดสินเชื่อ')),
        body: BlocConsumer<LoanDetailCubit, LoanDetailState>(
          listener: (context, state) {
            if (state is LoanDetailFailure && state.needsStepUp) {
              _handleStepUpRequired(context);
            }
          },
          builder: (context, state) {
            return switch (state) {
              LoanDetailInitial() || LoanDetailLoading() => Column(
                children: [const Expanded(child: Center(child: LoadingView()))],
              ),
              LoanDetailLoaded(:final item) => Column(
                children: [
                  Expanded(
                    child: AppRefresh(
                      onRefresh: () => context.read<LoanDetailCubit>().load(
                        lcontId: lcontId,
                      ),
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                        child: Column(
                          children: [
                            _SummaryCard(item),
                            const SizedBox(height: 16),
                            _ContactInfoCard(item),
                            if (!item.collateral.isEmpty) ...[
                              const SizedBox(height: 16),
                              _CollateralCard(item.collateral),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              LoanDetailFailure(:final message, :final needsStepUp) => Column(
                children: [
                  const Gap(100),
                  if (!needsStepUp)
                    Expanded(
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(message, textAlign: TextAlign.center),
                              const SizedBox(height: 12),
                              FilledButton(
                                style: FilledButton.styleFrom(
                                  backgroundColor: Colors.transparent,
                                  foregroundColor: Theme.of(
                                    context,
                                  ).colorScheme.primary,
                                  minimumSize: const Size(0, 52),
                                ),
                                onPressed: () => context
                                    .read<LoanDetailCubit>()
                                    .load(lcontId: lcontId),
                                child: const Text('ลองใหม่'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                  else
                    const Expanded(child: Center(child: SplashLoadingView())),
                ],
              ),
            };
          },
        ),
      ),
    );
  }

  Future<void> _handleStepUpRequired(BuildContext context) async {
    final cubit = context.read<LoanDetailCubit>();
    final stepUpSuccess = await context.push<bool>(AppRoutes.pinEntry);
    if (!context.mounted) return;

    if (stepUpSuccess == true) {
      cubit.load(lcontId: lcontId);
    } else {
      context.pop();
    }
  }
}

class _SummaryCard extends StatelessWidget {
  final LoanDetailItem item;
  const _SummaryCard(this.item);

  @override
  Widget build(BuildContext context) {
    final percent = item.percentPaid ?? 0;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 52,
                height: 52,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.border,
                  shape: BoxShape.circle,
                ),
                child: Image.asset(
                  loanTypeAssetPathFor(item.reccode),
                  errorBuilder: (context, error, stackTrace) => const Icon(
                    Icons.account_balance_wallet_outlined,
                    color: AppColors.primary,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'สินเชื่อ${item.lsubName ?? 'สินเชื่อ'}',
                      style: AppTextStyles.s14.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      item.lcontId,
                      style: AppTextStyles.s12.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'ชำระแล้ว',
                style: AppTextStyles.s14.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              Text(
                '${percent.toStringAsFixed(1)}%',
                style: AppTextStyles.s14.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: (percent / 100).clamp(0, 1),
              minHeight: 8,
              backgroundColor: const Color(0xFFE5E7EB),
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'คงเหลือ ${numberFormatter.format(item.lcontAmountSal ?? 0)} บาท',
                style: AppTextStyles.s14.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ContactInfoCard extends StatelessWidget {
  final LoanDetailItem item;
  const _ContactInfoCard(this.item);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'ข้อมูลสัญญา',
            style: AppTextStyles.s16.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          _InfoRow(
            icon: Icons.attach_money,
            label: 'เงินต้น',
            value: item.lcontApproveSal != null
                ? '${numberFormatter.format(item.lcontApproveSal)} บาท'
                : '-',
          ),
          _InfoRow(
            icon: Icons.payments_outlined,
            label: 'ค่างวดต่อเดือน',
            value: item.lcontSal != null
                ? '${numberFormatter.format(item.lcontSal)} บาท'
                : '-',
            valueColor: AppColors.primary,
          ),

          _InfoRow(
            icon: Icons.calendar_today_outlined,
            label: 'วันเริ่มสัญญา',
            value: item.lcontDate != null
                ? ThaiDateUtils.formatDateFull(item.lcontDate!)
                : '-',
          ),
          _InfoRow(
            icon: Icons.event_available_outlined,
            label: 'วันสิ้นสุดสัญญา',
            value: item.lcontEndDate != null
                ? ThaiDateUtils.formatDateFull(item.lcontEndDate!)
                : '-',
          ),

          // ⚠️ แทนที่กราฟยอดชำระรายเดือนเดิมด้วยแถวเดียว โชว์แค่วันที่ล่าสุด
          _InfoRow(
            icon: Icons.history,
            label: 'วันที่ชำระล่าสุด',
            value: item.lastPaymentDate != null
                ? ThaiDateUtils.formatDateFull(item.lastPaymentDate!)
                : 'ยังไม่มีการชำระ',
          ),
          _InfoRow(
            icon: Icons.alarm,
            label: 'กำหนดชำระครั้งถัดไป',
            value: item.lnextDate != null
                ? ThaiDateUtils.formatDateFull(item.lnextDate!)
                : '-',
            valueColor: AppColors.primary,
            isLast: true,
          ),
        ],
      ),
    );
  }
}

/// หลักประกันของสัญญา — ผู้ค้ำ/เงินฝาก/หุ้น/โฉนด เรียงตามนี้ ประเภทไหนไม่มีก็ไม่โชว์
class _CollateralCard extends StatelessWidget {
  final LoanCollateral c;
  const _CollateralCard(this.c);

  static String? _baht(double? v) =>
      v == null ? null : '${numberFormatter.format(v)} บาท';

  @override
  Widget build(BuildContext context) {
    final entries = <_CollateralEntry>[
      for (final p in c.guarantors)
        _CollateralEntry(
          icon: Icons.person_outline,
          label: 'ผู้ค้ำประกัน',
          lines: [p.name ?? p.memId ?? '-'],
          amount: _baht(p.amount),
        ),
      for (final sv in c.savings)
        _CollateralEntry(
          icon: Icons.savings_outlined,
          label: 'ค้ำด้วยเงินฝาก',
          lines: [
            if (sv.accNo != null) 'บัญชี ${MaskUtil.accountNo(sv.accNo!)}',
          ],
          amount: _baht(sv.amount),
        ),
      for (final sh in c.shares)
        _CollateralEntry(
          icon: Icons.pie_chart_outline,
          label: 'ค้ำด้วยหุ้น',
          lines: const [],
          amount: _baht(sh.amount),
        ),
      for (final d in c.deeds)
        _CollateralEntry(
          icon: Icons.landscape_outlined,
          label: 'ค้ำด้วยโฉนด',
          lines: [
            if (d.deedNo != null) 'เลขที่ ${d.deedNo}',
            ?d.location,
            ?d.area,
          ],
          amount: _baht(d.amount),
        ),
    ];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'หลักประกัน',
            style: AppTextStyles.s16.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          for (var i = 0; i < entries.length; i++)
            Padding(
              padding: EdgeInsets.only(
                bottom: i == entries.length - 1 ? 0 : 16,
              ),
              child: entries[i],
            ),
        ],
      ),
    );
  }
}

class _CollateralEntry extends StatelessWidget {
  final IconData icon;
  final String label;
  final List<String>
  lines; // รายละเอียดใต้หัวข้อ เช่น ชื่อผู้ค้ำ / เลขโฉนด / ที่ตั้ง
  final String? amount;

  const _CollateralEntry({
    required this.icon,
    required this.label,
    required this.lines,
    this.amount,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: AppColors.textSecondary),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AppTextStyles.s14.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              for (final l in lines)
                Text(
                  l,
                  style: AppTextStyles.s14.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
            ],
          ),
        ),
        if (amount != null) ...[
          const SizedBox(width: 12),
          Text(
            amount!,
            style: AppTextStyles.s14.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;
  final bool isLast;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 16),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.textSecondary),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: AppTextStyles.s14.copyWith(color: AppColors.textSecondary),
            ),
          ),
          Text(
            value,
            style: AppTextStyles.s14.copyWith(
              fontWeight: FontWeight.w600,
              color: valueColor ?? AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

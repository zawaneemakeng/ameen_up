import 'package:ameenx/core/theme/app_colors.dart';
import 'package:ameenx/core/theme/app_text_styles.dart';
import 'package:ameenx/core/utils/format_currency.dart';
import 'package:ameenx/data/models/member_share_models.dart';
import 'package:ameenx/features/share/cubit/member_share_cubit/member_share_cubit.dart';
import 'package:ameenx/features/share/cubit/share_payment_cubit/share_payment_cubit.dart';
import 'package:ameenx/features/share/page/member_share_detail_sheet.dart';
import 'package:ameenx/features/share/page/share_payment_page.dart';
import 'package:ameenx/widget/app_bar_header.dart';
import 'package:ameenx/widget/skeleton/share_balance_header_skeleton.dart';
import 'package:ameenx/widget/error_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/di/injection.dart';
import '../../../../../core/router/app_routes.dart';

class SharePage extends StatelessWidget {
  const SharePage({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => getIt<MemberShareCubit>()..load()),
        BlocProvider(create: (_) => getIt<SharePaymentCubit>()..load()),
      ],
      child: Scaffold(
        body: Stack(
          children: [
            AppBarHeader(title: 'หุ้นของฉัน'),
            Positioned.fill(
              child: Column(
                children: [
                  BlocConsumer<MemberShareCubit, MemberShareState>(
                    listener: (context, state) {
                      if (state is MemberShareFailure && state.needsStepUp) {
                        _handleStepUpRequired(context);
                      }
                    },
                    builder: (context, state) {
                      return switch (state) {
                        MemberShareLoading() || MemberShareInitial() => Column(
                          children: [
                            const Gap(100),
                            const ShareBalanceHeaderSkeleton(),
                          ],
                        ),
                        MemberShareLoaded(
                          :final shares,
                          :final memberName,
                          :final guaranteeHolds,
                        ) =>
                          shares.isEmpty
                              ? const Padding(
                                  padding: EdgeInsets.all(16),
                                  child: Text('ไม่พบข้อมูลหุ้น'),
                                )
                              : Column(
                                  children: [
                                    const Gap(100),
                                    _ShareBalanceHeader(share: shares.first),
                                    Gap(10),
                                    GestureDetector(
                                      onTap: () => showMemberShareDetailSheet(
                                        context,
                                        shares: shares,
                                        memberName: memberName,
                                        guaranteeHolds: guaranteeHolds,
                                      ),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.textPrimary,

                                          borderRadius: BorderRadius.circular(
                                            24,
                                          ),
                                        ),

                                        child: Text(
                                          'รายละเอียด',
                                          style: AppTextStyles.s12.copyWith(
                                            color: AppColors.white,
                                          ),
                                        ),
                                      ),
                                    ),
                                    Gap(30),
                                  ],
                                ),
                        MemberShareFailure(
                          :final message,
                          :final needsStepUp,
                        ) =>
                          needsStepUp
                              ? const SizedBox.shrink()
                              : Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: ErrorView(
                                    message: message,
                                    onRetry: () =>
                                        context.read<MemberShareCubit>().load(),
                                  ),
                                ),
                      };
                    },
                  ),

                  Expanded(
                    child: Container(
                      padding: EdgeInsets.all(16),
                      margin: EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: SharePaymentPage(
                        // ดึงรีเฟรชในลิสต์ = โหลดยอดหุ้นด้านบนใหม่ด้วย
                        onRefreshExtra: () =>
                            context.read<MemberShareCubit>().load(),
                      ),
                    ),
                  ),
                  SizedBox(height: MediaQuery.of(context).padding.bottom - 20),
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
      context.read<MemberShareCubit>().load();
    } else {
      context.pop();
    }
  }
}

class _ShareBalanceHeader extends StatelessWidget {
  final MemberShareItem share;

  const _ShareBalanceHeader({required this.share});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Gap(26),
        Text(
          'ยอดหุ้นสะสม (บาท)',
          style: AppTextStyles.s14.copyWith(color: AppColors.textSecondary),
        ),
        const Gap(8),
        Text(
          share.shrSumBth != null ? formatCurrency(share.shrSumBth!) : '-',
          style: AppTextStyles.s24.copyWith(
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}

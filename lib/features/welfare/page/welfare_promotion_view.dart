import 'package:ameenx/core/di/injection.dart';
import 'package:ameenx/core/router/app_routes.dart';
import 'package:ameenx/core/theme/app_colors.dart';
import 'package:ameenx/core/theme/app_text_styles.dart';
import 'package:ameenx/core/utils/number_format.dart';
import 'package:ameenx/data/models/welfare_promotion_models.dart';
import 'package:ameenx/features/welfare/bloc/welfare_promotion_cubit.dart';
import 'package:ameenx/widget/error_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';

/// แท็บ "สวัสดิการแนะนำ" — ทรงเดียวกับ LoanPromotionView
/// ไม่มี flow ยื่นขอออนไลน์ ทุกปุ่มพาไปหน้า "ติดต่อเรา" เท่านั้น
class WelfarePromotionView extends StatelessWidget {
  const WelfarePromotionView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<WelfarePromotionCubit>()..load(),
      child: BlocBuilder<WelfarePromotionCubit, WelfarePromotionState>(
        builder: (context, state) {
          return switch (state) {
            WelfarePromotionInitial() ||
            WelfarePromotionLoading() => const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            ),

            WelfarePromotionFailure(:final message) => ErrorView(
              padding: const EdgeInsets.all(24),
              message: message,
              onRetry: () => context.read<WelfarePromotionCubit>().load(),
            ),

            WelfarePromotionLoaded(:final promotions) =>
              promotions.isEmpty
                  ? const _EmptyPromotions()
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                      children: [
                        Text(
                          'สวัสดิการที่สมาชิกขอรับได้',
                          style: AppTextStyles.s16.copyWith(
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const Gap(4),
                        Text(
                          'ยื่นเรื่องได้ที่สำนักงานสหกรณ์ ไม่รองรับการยื่นผ่านแอป',
                          style: AppTextStyles.s12.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const Gap(16),
                        for (final promotion in promotions) ...[
                          _WelfareCard(promotion),
                          const Gap(12),
                        ],
                        // ปุ่มเดียวท้ายรายการ — ทุกการ์ดพาไปที่เดียวกันหมด
                        // มีปุ่มซ้ำทุกใบทำให้หน้ารก และไม่ได้ให้ทางเลือกเพิ่ม
                        const Gap(4),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: () => context.push(AppRoutes.contactUs),
                            icon: const Icon(Icons.call_outlined, size: 18),
                            style: FilledButton.styleFrom(
                              minimumSize: const Size(0, 52),
                              backgroundColor: Colors.transparent,
                              foregroundColor: AppColors.primary,
                              side: const BorderSide(color: AppColors.primary),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                            label: Text(
                              'สอบถามเพิ่มเติม',
                              style: AppTextStyles.s13.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
          };
        },
      ),
    );
  }
}

class _EmptyPromotions extends StatelessWidget {
  const _EmptyPromotions();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.volunteer_activism_outlined,
              size: 44,
              color: AppColors.textSecondary,
            ),
            const Gap(12),
            Text(
              'ยังไม่มีสวัสดิการแนะนำในขณะนี้',
              style: AppTextStyles.s14.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const Gap(4),
            Text(
              'สอบถามรายละเอียดเพิ่มเติมได้ที่สำนักงานสหกรณ์',
              textAlign: TextAlign.center,
              style: AppTextStyles.s12.copyWith(
                color: AppColors.textSecondary,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WelfareCard extends StatelessWidget {
  final WelfarePromotionItem promotion;
  const _WelfareCard(this.promotion);

  @override
  Widget build(BuildContext context) {
    final hasDetails =
        (promotion.conditions?.isNotEmpty ?? false) ||
        (promotion.requiredDocuments?.isNotEmpty ?? false) ||
        (promotion.contactNote?.isNotEmpty ?? false);

    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias, // กันรูปแบนเนอร์ล้นมุมโค้งของการ์ด
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (promotion.imageUrl != null) _WelfareBanner(promotion.imageUrl!),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        promotion.title,
                        style: AppTextStyles.s14.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    if (promotion.amount != null) ...[
                      const Gap(12),
                      _AmountChip(promotion.amount!),
                    ],
                  ],
                ),
                const Gap(6),
                Text(
                  promotion.description,
                  style: AppTextStyles.s12.copyWith(
                    color: AppColors.textSecondary,
                    height: 1.5,
                  ),
                ),

                if (hasDetails) ...[
                  const Gap(4),
                  // ยัดเงื่อนไข/เอกสารทั้งหมดลงการ์ดจะยาวมาก ซ่อนไว้ใน ExpansionTile
                  // ให้คนที่สนใจจริงกดดู รายการอื่นจะได้ยังกวาดตาดูได้เร็ว
                  // ⚠️ ExpansionTile ใช้ ListTile ข้างใน ซึ่งต้องมี Material เป็น ancestor
                  // การ์ดนี้เป็น Container+BoxDecoration ไม่ใช่ Material จึง throw
                  // "ListTile background color or ink splashes may be invisible"
                  Material(
                    color: Colors.transparent,
                    child: Theme(
                      data: Theme.of(
                        context,
                      ).copyWith(dividerColor: Colors.transparent),
                      child: ExpansionTile(
                        tilePadding: EdgeInsets.zero,
                        childrenPadding: const EdgeInsets.only(bottom: 4),
                        expandedCrossAxisAlignment: CrossAxisAlignment.start,
                        iconColor: AppColors.primary,
                        collapsedIconColor: AppColors.textSecondary,
                        title: Text(
                          'รายละเอียดและเอกสาร',
                          style: AppTextStyles.s12.copyWith(
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary,
                          ),
                        ),
                        children: [
                          if (promotion.conditions?.isNotEmpty ?? false)
                            _DetailBlock(
                              label: 'คุณสมบัติผู้มีสิทธิ์',
                              text: promotion.conditions!,
                            ),
                          if (promotion.requiredDocuments?.isNotEmpty ?? false)
                            _DetailBlock(
                              label: 'เอกสารที่ต้องเตรียม',
                              text: promotion.requiredDocuments!,
                            ),
                          if (promotion.contactNote?.isNotEmpty ?? false)
                            _DetailBlock(
                              label: 'ติดต่อ',
                              text: promotion.contactNote!,
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WelfareBanner extends StatelessWidget {
  final String imageUrl;
  const _WelfareBanner(this.imageUrl);

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: Image.network(
        imageUrl,
        fit: BoxFit.cover,
        // รูปโหลดไม่ขึ้นต้องยุบแบนเนอร์ทิ้ง ไม่ใช่ทิ้งกรอบเทาว่างไว้กลางการ์ด
        errorBuilder: (_, _, _) => const SizedBox.shrink(),
        loadingBuilder: (context, child, progress) => progress == null
            ? child
            : const ColoredBox(color: AppColors.background),
      ),
    );
  }
}

class _AmountChip extends StatelessWidget {
  final double amount;
  const _AmountChip(this.amount);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        '฿${formatter.format(amount)}',
        style: AppTextStyles.s12.copyWith(
          fontWeight: FontWeight.w600,
          color: AppColors.primary,
        ),
      ),
    );
  }
}

class _DetailBlock extends StatelessWidget {
  final String label;
  final String text;
  const _DetailBlock({required this.label, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTextStyles.s12.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const Gap(2),
          Text(
            text,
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

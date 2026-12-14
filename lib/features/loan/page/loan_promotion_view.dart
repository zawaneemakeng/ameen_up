import 'package:ameenx/core/constants/loan_type_assets.dart';
import 'package:ameenx/core/di/injection.dart';
import 'package:ameenx/core/router/app_routes.dart';
import 'package:ameenx/core/theme/app_colors.dart';
import 'package:ameenx/core/theme/app_text_styles.dart';
import 'package:ameenx/core/utils/format_currency.dart';
import 'package:ameenx/data/models/loan_promotion_models.dart';
import 'package:ameenx/features/loan/bloc/loan_promotion_cubit.dart';
import 'package:ameenx/features/loan/bloc/loan_promotion_state.dart';
import 'package:ameenx/widget/app_refresh.dart';
import 'package:ameenx/widget/error_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';

/// แสดงแทน "ไม่พบสัญญาสินเชื่อ" เดิม แนะนำผลิตภัณฑ์สินเชื่อ + ทางไปติดต่อสหกรณ์ ไม่มี flow ยื่นกู้ออนไลน์ ทุกปุ่มพาไปหน้า "ติดต่อเรา" เท่านั้น
class LoanPromotionView extends StatelessWidget {
  /// สิ่งที่หน้าที่ครอบอยู่อยากโหลดใหม่พร้อมกันตอนผู้ใช้ดึงรีเฟรช
  /// (หน้าสินเชื่อส่งการโหลดสัญญามา — เพิ่งได้สัญญาใหม่จะได้เห็นโดยไม่ต้องเข้าออกหน้า)
  final Future<void> Function()? onRefreshExtra;

  /// false = เปิดจากเมนู "แนะนำสินเชื่อ" บนหน้าแรกเอง ไม่ใช่เพราะไม่มีสัญญา จึงไม่ต้อง
  /// ขึ้นหัวข้อ "คุณยังไม่มีสัญญาสินเชื่อ" (การ์ดชวนติดต่อสหกรณ์ยังเก็บไว้ เพราะยื่นกู้
  /// ออนไลน์ไม่ได้ ต้องเข้าสำนักงานอยู่ดี)
  final bool showNoContractTitle;

  const LoanPromotionView({
    super.key,
    this.onRefreshExtra,
    this.showNoContractTitle = true,
  });

  Future<void> _refresh(BuildContext context) {
    return Future.wait([
      context.read<LoanPromotionCubit>().load(),
      if (onRefreshExtra != null) onRefreshExtra!(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<LoanPromotionCubit>()..load(),
      child: BlocBuilder<LoanPromotionCubit, LoanPromotionState>(
        builder: (context, state) {
          return switch (state) {
            LoanPromotionInitial() || LoanPromotionLoading() => const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            ),

            // โหลดรายการแนะนำไม่ได้ ก็ยังต้องโชว์ "ไม่มีสัญญา" พร้อม error ด้วย
            LoanPromotionFailure(:final message) => AppRefresh(
              onRefresh: () => _refresh(context),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                children: [
                  _EmptyHeader(showTitle: showNoContractTitle),
                  const Gap(12),
                  ErrorView(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    message: message,
                    onRetry: () => context.read<LoanPromotionCubit>().load(),
                  ),
                  const Gap(12),
                ],
              ),
            ),

            LoanPromotionLoaded(:final promotions) => AppRefresh(
              onRefresh: () => _refresh(context),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                children: [
                  _EmptyHeader(showTitle: showNoContractTitle),
                  const Gap(20),
                  if (promotions.isNotEmpty) ...[
                    Text(
                      'สินเชื่อที่แนะนำ',
                      style: AppTextStyles.s16.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const Gap(12),
                    for (final promotion in promotions) ...[
                      _PromotionCard(promotion),
                      const Gap(12),
                    ],
                    const Gap(4),
                  ],
                  // เปิดจากเมนูเองแต่ยังไม่มีรายการแนะนำ ต้องบอกตรงๆ ไม่ปล่อยจอว่าง
                  if (promotions.isEmpty && !showNoContractTitle) ...[
                    const Gap(20),
                    Text(
                      'ยังไม่มีรายการแนะนำสินเชื่อในขณะนี้',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.s13.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          };
        },
      ),
    );
  }
}

class _EmptyHeader extends StatelessWidget {
  /// เปิดจากหน้า "สินเชื่อของฉัน" ตอนไม่มีสัญญา = true, เปิดจากเมนูแนะนำสินเชื่อ = false
  final bool showTitle;

  const _EmptyHeader({required this.showTitle});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Gap(8),
        if (showTitle) ...[
          Text(
            'คุณยังไม่มีสัญญาสินเชื่อ',
            style: AppTextStyles.s16.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const Gap(18),
        ],
        _ContactCoopCard(),
      ],
    );
  }
}

class _PromotionCard extends StatelessWidget {
  final LoanPromotionItem promotion;

  const _PromotionCard(this.promotion);

  @override
  Widget build(BuildContext context) {
    final specs = <({String label, String value})>[
      if (promotion.profitRate != null)
        (
          label: 'อัตรากำไร',
          value: '${numberFormatter.format(promotion.profitRate)}% ต่อปี',
        ),
      if (promotion.maxAmount != null)
        (
          label: 'วงเงินสูงสุด',
          value: '${numberFormatterNoDecimal.format(promotion.maxAmount)} บาท',
        ),
      if (promotion.maxInstallments != null)
        (label: 'ผ่อนได้ถึง', value: '${promotion.maxInstallments} งวด'),
    ];

    final hasDetails =
        (promotion.conditions?.isNotEmpty ?? false) ||
        (promotion.requiredDocuments?.isNotEmpty ?? false) ||
        (promotion.contactNote?.isNotEmpty ?? false);

    // มีรูป -> โชว์แบนเนอร์เต็มความกว้างด้านบน ไม่มีรูป -> ใช้ layout ไอคอนเล็ก+ข้อความ
    final hasBanner = promotion.imageUrl != null;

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
          if (hasBanner) _PromotionBanner(promotion),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (hasBanner)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        promotion.title,
                        style: AppTextStyles.s14.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const Gap(4),
                      Text(
                        promotion.description,
                        style: AppTextStyles.s12.copyWith(
                          color: AppColors.textSecondary,
                          height: 1.5,
                        ),
                      ),
                    ],
                  )
                else
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _PromotionThumbnail(promotion),
                      const Gap(12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              promotion.title,
                              style: AppTextStyles.s14.copyWith(
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const Gap(4),
                            Text(
                              promotion.description,
                              style: AppTextStyles.s12.copyWith(
                                color: AppColors.textSecondary,
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                if (specs.isNotEmpty) ...[
                  const Gap(14),
                  const Divider(height: 0.6, color: AppColors.divider),
                  const Gap(12),
                  for (final spec in specs) ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          spec.label,
                          style: AppTextStyles.s12.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                        Text(
                          spec.value,
                          style: AppTextStyles.s12.copyWith(
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    if (spec != specs.last) const Gap(8),
                  ],
                ],

                if (hasDetails) ...[
                  const Gap(6),
                  Theme(
                    // ตัดเส้นคั่นของ ExpansionTile ออก (default มีเส้นบน-ล่างเสมอ)
                    data: Theme.of(
                      context,
                    ).copyWith(dividerColor: Colors.transparent),
                    child: ExpansionTile(
                      tilePadding: EdgeInsets.zero,
                      childrenPadding: const EdgeInsets.only(bottom: 4),
                      expandedCrossAxisAlignment: CrossAxisAlignment.start,
                      shape: const Border(),
                      collapsedShape: const Border(),
                      iconColor: AppColors.primary,
                      collapsedIconColor: AppColors.textSecondary,
                      title: Text(
                        'เงื่อนไขและเอกสาร',
                        style: AppTextStyles.s12.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                      children: [
                        if (promotion.conditions?.isNotEmpty ?? false)
                          _DetailBlock(
                            label: 'คุณสมบัติ/เงื่อนไข',
                            value: promotion.conditions!,
                          ),
                        if (promotion.requiredDocuments?.isNotEmpty ?? false)
                          _DetailBlock(
                            label: 'เอกสารที่ต้องเตรียม',
                            value: promotion.requiredDocuments!,
                          ),
                        if (promotion.contactNote?.isNotEmpty ?? false)
                          _DetailBlock(
                            label: 'หมายเหตุ',
                            value: promotion.contactNote!,
                          ),
                      ],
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

/// แบนเนอร์แนวนอน 16:9 ของรูปที่ admin อัปโหลด โหลดไม่ได้ก็ยุบทิ้งไปเลย ไม่โชว์กล่องเทาค้าง
class _PromotionBanner extends StatelessWidget {
  final LoanPromotionItem promotion;

  const _PromotionBanner(this.promotion);

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: Image.network(
        promotion.imageUrl!,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => const SizedBox.shrink(),
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return Container(color: AppColors.background);
        },
      ),
    );
  }
}

class _PromotionThumbnail extends StatelessWidget {
  final LoanPromotionItem promotion;

  const _PromotionThumbnail(this.promotion);

  @override
  Widget build(BuildContext context) {
    // ไม่มีรูปอัปโหลด -> fallback ไปใช้ asset ตาม reccode
    final imageUrl = promotion.imageUrl;

    return Container(
      width: 52,
      height: 52,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: const EdgeInsets.all(9),
        child: imageUrl != null
            ? Image.network(
                imageUrl,
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => _assetImage(),
              )
            : _assetImage(),
      ),
    );
  }

  Widget _assetImage() {
    return Image.asset(
      loanTypeAssetPathFor(promotion.reccode),
      fit: BoxFit.contain,
      errorBuilder: (_, _, _) => const Icon(
        Icons.account_balance_wallet_outlined,
        color: AppColors.primary,
        size: 24,
      ),
    );
  }
}

class _DetailBlock extends StatelessWidget {
  final String label;
  final String value;

  const _DetailBlock({required this.label, required this.value});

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
            value,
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

class _ContactCoopCard extends StatelessWidget {
  const _ContactCoopCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Text(
            'สนใจสมัครสินเชื่อ?',
            style: AppTextStyles.s14.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const Gap(6),
          Text(
            'การยื่นขอสินเชื่อต้องทำที่สำนักงานสหกรณ์เท่านั้น\n'
            'สอบถามรายละเอียดและเงื่อนไขเพิ่มเติมได้ที่เจ้าหน้าที่',
            textAlign: TextAlign.center,
            style: AppTextStyles.s12.copyWith(
              color: AppColors.textSecondary,
              height: 1.5,
            ),
          ),
          const Gap(14),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () => context.push(AppRoutes.contactUs),
              icon: const Icon(Icons.phone_outlined, size: 18),
              label: const Text('ติดต่อสหกรณ์'),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.textOnPrimary,
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

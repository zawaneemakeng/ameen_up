import 'package:ameenx/core/di/injection.dart';
import 'package:ameenx/core/router/app_routes.dart';
import 'package:ameenx/core/theme/app_colors.dart';
import 'package:ameenx/core/theme/app_text_styles.dart';
import 'package:ameenx/data/models/taawun_promotion_models.dart';
import 'package:ameenx/features/taawun/bloc/taawun_promotion_cubit.dart';
import 'package:ameenx/widget/app_refresh.dart';
import 'package:ameenx/widget/error_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';

class TaawunPage extends StatelessWidget {
  const TaawunPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<TaawunPromotionCubit>()..load(),
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.background,
          elevation: 0,
          centerTitle: true,
          title: Text(
            'ตะอาวุน',
            style: AppTextStyles.s18.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        body: BlocBuilder<TaawunPromotionCubit, TaawunPromotionState>(
          builder: (context, state) {
            final cubit = context.read<TaawunPromotionCubit>();
            return switch (state) {
              TaawunPromotionInitial() ||
              TaawunPromotionLoading() => const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              ),

              TaawunPromotionFailure(:final message) => AppRefresh(
                onRefresh: cubit.load,
                child: AppRefreshFill(
                  child: ErrorView(
                    padding: const EdgeInsets.all(24),
                    message: message,
                    onRetry: cubit.load,
                  ),
                ),
              ),

              TaawunPromotionLoaded(:final promotions) => AppRefresh(
                onRefresh: cubit.load,
                child: promotions.isEmpty
                    ? const AppRefreshFill(child: _EmptyTaawun())
                    : ListView(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                        children: [
                          for (final p in promotions) ...[
                            _TaawunCard(p),
                            const Gap(12),
                          ],
                          // ปุ่มเดียวท้ายรายการ — ทุกรายการติดต่อที่เดียวกัน (แบบหน้าสวัสดิการ)
                          const Gap(4),
                          const _ContactButton(),
                        ],
                      ),
              ),
            };
          },
        ),
      ),
    );
  }
}

class _TaawunCard extends StatelessWidget {
  final TaawunPromotionItem item;

  const _TaawunCard(this.item);

  @override
  Widget build(BuildContext context) {
    final hasDetails =
        item.conditions != null ||
        item.requiredDocuments != null ||
        item.applicationSteps != null ||
        (item.contactNote?.isNotEmpty ?? false);

    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias, // กันรูปล้นมุมโค้งของการ์ด
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (item.imageUrl != null) _PosterImage(item.imageUrl!),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: AppTextStyles.s14.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const Gap(6),
                Text(
                  item.description,
                  style: AppTextStyles.s12.copyWith(
                    color: AppColors.textSecondary,
                    height: 1.5,
                  ),
                ),
                if (hasDetails) ...[
                  const Gap(4),
                  // ⚠️ ExpansionTile ต้องมี Material เป็น ancestor (การ์ดเป็น Container)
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
                          if (item.conditions != null)
                            _NumberedBlock(
                              icon: Icons.verified_user_outlined,
                              title: 'คุณสมบัติ',
                              items: item.conditions!,
                            ),
                          if (item.requiredDocuments != null)
                            _NumberedBlock(
                              icon: Icons.description_outlined,
                              title: 'หลักฐานประกอบการสมัคร',
                              items: item.requiredDocuments!,
                            ),
                          if (item.applicationSteps != null)
                            _NumberedBlock(
                              icon: Icons.how_to_reg_outlined,
                              title: 'สมัครได้อย่างไร',
                              items: item.applicationSteps!,
                              stepStyle: true,
                            ),
                          if (item.contactNote?.isNotEmpty ?? false)
                            _ContactNote(item.contactNote!),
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

class _PosterImage extends StatelessWidget {
  final String url;
  const _PosterImage(this.url);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          fullscreenDialog: true,
          builder: (_) => _PosterViewer(url),
        ),
      ),
      child: Stack(
        children: [
          Image.network(
            url,
            width: double.infinity,
            fit: BoxFit.fitWidth,
            errorBuilder: (_, _, _) => const SizedBox.shrink(),
            loadingBuilder: (context, child, progress) => progress == null
                ? child
                : const AspectRatio(
                    aspectRatio: 16 / 9,
                    child: ColoredBox(color: AppColors.background),
                  ),
          ),
        ],
      ),
    );
  }
}

class _PosterViewer extends StatelessWidget {
  final String url;
  const _PosterViewer(this.url);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: InteractiveViewer(
        minScale: 1,
        maxScale: 5,
        child: Center(child: Image.network(url, fit: BoxFit.contain)),
      ),
    );
  }
}

class _NumberedBlock extends StatelessWidget {
  final IconData icon;
  final String title;
  final List<String> items;

  /// true = เลขในกล่องสีทึบ (ขั้นตอน) / false = เลขในวงกลมจาง (รายการ)
  final bool stepStyle;

  const _NumberedBlock({
    required this.icon,
    required this.title,
    required this.items,
    this.stepStyle = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: AppColors.primary),
              const Gap(6),
              Text(
                title,
                style: AppTextStyles.s12.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const Gap(12),
          for (var i = 0; i < items.length; i++)
            Padding(
              padding: EdgeInsets.only(bottom: i == items.length - 1 ? 0 : 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 20,
                    height: 20,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      borderRadius: stepStyle ? BorderRadius.circular(6) : null,
                    ),
                    child: Text(
                      '${i + 1}',
                      style: AppTextStyles.s12.copyWith(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                  const Gap(8),
                  Expanded(
                    child: Text(
                      items[i],
                      style: AppTextStyles.s12.copyWith(
                        color: AppColors.textSecondary,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _ContactNote extends StatelessWidget {
  final String text;
  const _ContactNote(this.text);

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(
          Icons.info_outline,
          size: 16,
          color: AppColors.textSecondary,
        ),
        const Gap(6),
        Expanded(
          child: Text(
            text,
            style: AppTextStyles.s12.copyWith(
              color: AppColors.textSecondary,
              height: 1.5,
            ),
          ),
        ),
      ],
    );
  }
}

class _ContactButton extends StatelessWidget {
  const _ContactButton();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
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
          style: AppTextStyles.s13.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

class _EmptyTaawun extends StatelessWidget {
  const _EmptyTaawun();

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
              'ยังไม่มีข้อมูลตะอาวุนในขณะนี้',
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

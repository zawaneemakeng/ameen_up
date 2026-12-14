import 'package:ameenx/core/constants/loan_type_assets.dart';
import 'package:ameenx/core/di/injection.dart';
import 'package:ameenx/core/router/app_routes.dart';
import 'package:ameenx/core/theme/app_colors.dart';
import 'package:ameenx/core/theme/app_text_styles.dart';
import 'package:ameenx/core/utils/format_currency.dart';
import 'package:ameenx/data/models/loan_contact_models.dart';
import 'package:ameenx/features/loan/bloc/loan_contact_cubit.dart';
import 'package:ameenx/features/loan/bloc/loan_contact_state.dart';
import 'package:ameenx/features/loan/bloc/loan_payment_cubit.dart';
import 'package:ameenx/features/loan/page/loan_payment_history.dart';
import 'package:ameenx/features/qr_me/page/qr_coming_soon_page.dart';
import 'package:ameenx/features/loan/page/loan_promotion_view.dart';
import 'package:ameenx/widget/app_refresh.dart';
import 'package:ameenx/widget/blob.dart';
import 'package:ameenx/widget/skeleton/loan_skeleton.dart';
import 'package:ameenx/widget/error_view.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

class LoanContactPage extends StatelessWidget {
  const LoanContactPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<LoanContactCubit>()..load(),
      child: Scaffold(
        appBar: AppBar(title: const Text('สินเชื่อของฉัน')),
        body: Column(
          children: [
            Expanded(
              child: BlocBuilder<LoanContactCubit, LoanContactState>(
                builder: (context, state) {
                  return switch (state) {
                    LoanContactLoading() ||
                    LoanContactInitial() => const _LoanLoadingView(),

                    LoanContactLoaded(:final loans) =>
                      loans.isEmpty
                          // ⚠️ ห้ามครอบ AppRefresh/AppRefreshFill ตรงนี้ — ข้างในเป็น
                          // ListView อยู่แล้ว (LoanPromotionView) จะกลายเป็น scroll
                          // ซ้อน scroll แล้วพังด้วย 'RenderBox was not laid out'
                          // ตัวรีเฟรชอยู่ข้างใน LoanPromotionView แทน
                          ? _EmptyLoanView(
                              onRefreshExtra: () =>
                                  context.read<LoanContactCubit>().load(),
                            )
                          : _LoanLoadedView(loans: loans),

                    LoanContactFailure(:final message) => AppRefresh(
                      onRefresh: () => context.read<LoanContactCubit>().load(),
                      child: AppRefreshFill(
                        child: ErrorView(
                          padding: const EdgeInsets.all(24),
                          message: message,
                          onRetry: () =>
                              context.read<LoanContactCubit>().load(),
                        ),
                      ),
                    ),
                  };
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LoanLoadingView extends StatelessWidget {
  const _LoanLoadingView();

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        Gap(12),
        Expanded(child: LoanSkeleton()),
      ],
    );
  }
}

class _EmptyLoanView extends StatelessWidget {
  /// ส่งต่อให้ LoanPromotionView โหลดสัญญาใหม่พร้อมรายการแนะนำตอนดึงรีเฟรช
  final Future<void> Function()? onRefreshExtra;

  const _EmptyLoanView({this.onRefreshExtra});

  @override
  Widget build(BuildContext context) {
    return LoanPromotionView(onRefreshExtra: onRefreshExtra);
  }
}

class _LoanLoadedView extends StatelessWidget {
  final List<LoanContactItem> loans;

  const _LoanLoadedView({required this.loans});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Gap(12),
        Expanded(child: _LoanCarouselWithHistory(loans: loans)),
      ],
    );
  }
}

class _LoanCarouselWithHistory extends StatefulWidget {
  final List<LoanContactItem> loans;

  const _LoanCarouselWithHistory({required this.loans});

  @override
  State<_LoanCarouselWithHistory> createState() =>
      _LoanCarouselWithHistoryState();
}

class _LoanCarouselWithHistoryState extends State<_LoanCarouselWithHistory> {
  // carousel_slider ไม่มี PageController ให้ใช้ตรงๆ เลยขับ indicator ด้วย _currentIndex เอง
  final CarouselSliderController _carouselController =
      CarouselSliderController();
  late final LoanPaymentCubit _historyCubit;

  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();

    _historyCubit = getIt<LoanPaymentCubit>();

    _historyCubit.load(lcontId: widget.loans.first.lcontId);
  }

  @override
  void dispose() {
    _historyCubit.close();
    super.dispose();
  }

  void _onPageChanged(int index, CarouselPageChangedReason reason) {
    setState(() {
      _currentIndex = index;
    });

    _historyCubit.load(lcontId: widget.loans[index].lcontId);
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _historyCubit,
      child: Column(
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final pageWidth = constraints.maxWidth;
              final carouselHeight = pageWidth * 0.6;
              return CarouselSlider.builder(
                carouselController: _carouselController,
                itemCount: widget.loans.length,
                options: CarouselOptions(
                  height: carouselHeight,
                  viewportFraction: 0.8,
                  onPageChanged: _onPageChanged,
                ),
                itemBuilder: (context, index, realIndex) {
                  return _LoanCard(widget.loans[index]);
                },
              );
            },
          ),

          if (widget.loans.length > 1) ...[
            const SizedBox(height: 14),
            AnimatedSmoothIndicator(
              activeIndex: _currentIndex,
              count: widget.loans.length,
              effect: ExpandingDotsEffect(
                dotHeight: 6,
                dotWidth: 6,
                spacing: 5,
                expansionFactor: 5,
                activeDotColor: AppColors.primary,
                dotColor: const Color(0xFFD9D9D9),
              ),
              onDotClicked: (index) => _carouselController.animateToPage(index),
            ),
          ],

          const Gap(20),
          Expanded(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: LoanPaymentHistoryView(
                lcontId: widget.loans[_currentIndex].lcontId,
                // ดึงรีเฟรชในลิสต์ = โหลดยอดในการ์ดสัญญาใหม่ด้วย
                onRefreshExtra: () => context.read<LoanContactCubit>().load(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LoanCard extends StatelessWidget {
  final LoanContactItem loan;

  const _LoanCard(this.loan);

  /// QR ปิดใช้งานชั่วคราว — แจ้งว่ายังไม่เปิดบริการแทนการเปิดหน้า QR
  void _openQrPage(BuildContext context) {
    showQrComingSoon(context);
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: () {
        context.push(AppRoutes.loanDetail, extra: loan.lcontId);
      },

      child: Column(
        children: [
          Expanded(
            child: Center(
              child: AspectRatio(
                aspectRatio: 1,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.04),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Center(
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: Container(
                        // พื้นหลัง blob() ต้อง clip ไม่งั้นจะล้นออกนอกมุมโค้งของกล่อง
                        clipBehavior: Clip.antiAlias,
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Stack(
                          children: [
                            Positioned(
                              top: -20,
                              right: -20,
                              child: blob(90, AppColors.primary),
                            ),
                            Positioned(
                              bottom: -30,
                              left: -25,
                              child: blob(70, AppColors.secondary),
                            ),

                            Align(
                              alignment: const Alignment(0, 0.1),
                              child: FractionallySizedBox(
                                widthFactor: 0.45,
                                heightFactor: 0.45,
                                child: Image.asset(
                                  loanTypeAssetPathFor(loan.reccode),
                                  fit: BoxFit.contain,
                                  errorBuilder: (context, error, stackTrace) {
                                    return const Icon(
                                      Icons.account_balance_wallet_outlined,
                                      color: AppColors.primary,
                                      size: 48,
                                    );
                                  },
                                ),
                              ),
                            ),
                            // อยู่ท้าย Stack = ชั้นบนสุด จึงรับการกดได้จริง
                            // (ถ้าย้ายไปก่อนตัวอื่น จะโดนตัวหลังกินการกดไปหมด
                            // เหมือนที่เคยเจอใน saving_account_page)
                            Padding(
                              padding: const EdgeInsets.all(6.0),
                              child: Align(
                                alignment: Alignment.topRight,
                                child: InkWell(
                                  onTap: () => _openQrPage(context),
                                  borderRadius: BorderRadius.circular(8),
                                  // ไอคอน 18 เล็กเกินไปสำหรับนิ้ว — ขยายพื้นที่กด
                                  // ด้วย padding ไม่ใช่ขยายไอคอน
                                  child: const Padding(
                                    padding: EdgeInsets.all(6),
                                    child: HugeIcon(
                                      icon: HugeIcons.strokeRoundedQrCode,
                                      size: 18,
                                      color: AppColors.textField,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(height: 12),

          Column(
            spacing: 2,
            children: [
              if (loan.lsubName != null)
                Text(
                  'สินเชื่อ${loan.lsubName!}',
                  style: AppTextStyles.s14.copyWith(
                    fontWeight: FontWeight.w400,
                    color: AppColors.textPrimary,
                  ),

                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'ยอดหนี้คงเหลือ   ',
                    style: AppTextStyles.s14.copyWith(
                      fontWeight: FontWeight.w400,
                      color: AppColors.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  Text(
                    '฿${numberFormatter.format(loan.lcontEndsal ?? 0)}',
                    style: AppTextStyles.s14.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.withdraw,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

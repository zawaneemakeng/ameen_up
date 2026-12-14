import 'package:ameenx/core/di/injection.dart';
import 'package:ameenx/core/router/step_up_navigation.dart';
import 'package:ameenx/core/router/app_routes.dart';
import 'package:ameenx/core/theme/app_colors.dart';
import 'package:ameenx/core/theme/app_text_styles.dart';
import 'package:ameenx/core/utils/account_no_format.dart';
import 'package:ameenx/core/utils/format_currency.dart';
import 'package:ameenx/core/utils/thai_date_utils.dart';
import 'package:ameenx/data/models/saving_account_models.dart';
import 'package:ameenx/features/accounts/bloc/nobook_transaction_cubit.dart';
import 'package:ameenx/features/accounts/bloc/saving_account_cubit.dart';
import 'package:ameenx/features/accounts/page/account_transaction_page.dart';
import 'package:ameenx/features/accounts/page/book_account_page.dart';
import 'package:ameenx/features/accounts/page/statement_page.dart';
import 'package:ameenx/features/qr_me/page/qr_coming_soon_page.dart';
import 'package:ameenx/widget/app_refresh.dart';
import 'package:ameenx/widget/detail_row.dart';
import 'package:ameenx/widget/app_bar_header.dart';
import 'package:ameenx/widget/error_view.dart';
import 'package:ameenx/widget/skeleton/saving_account_skeleton.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

class SavingAccountPage extends StatelessWidget {
  const SavingAccountPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<SavingAccountCubit>()..load(),
      child: Scaffold(
        body: Stack(
          children: [
            AppBarHeader(title: 'บัญชีของฉัน'),

            Positioned.fill(
              child: Column(
                children: [
                  Expanded(
                    child: BlocBuilder<SavingAccountCubit, SavingAccountState>(
                      builder: (context, state) {
                        return switch (state) {
                          SavingAccountLoading() ||
                          SavingAccountInitial() => const Column(
                            children: [
                              Gap(120),
                              Expanded(child: SavingAccountSkeleton()),
                            ],
                          ),
                          SavingAccountLoaded(:final accounts) =>
                            accounts.isEmpty
                                ? AppRefresh(
                                    onRefresh: () => context
                                        .read<SavingAccountCubit>()
                                        .load(),
                                    child: const AppRefreshFill(
                                      child: _EmptyAccountView(),
                                    ),
                                  )
                                : Column(
                                    children: [
                                      const Gap(120),
                                      Expanded(
                                        child: _AccountCarouselWithHistory(
                                          accounts: accounts,
                                        ),
                                      ),
                                    ],
                                  ),
                          SavingAccountFailure(:final message) => AppRefresh(
                            onRefresh: () =>
                                context.read<SavingAccountCubit>().load(),
                            child: AppRefreshFill(
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: ErrorView(
                                  message: message,
                                  onRetry: () =>
                                      context.read<SavingAccountCubit>().load(),
                                ),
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
          ],
        ),
      ),
    );
  }
}

/// สมาชิกไม่มีบัญชีเงินฝาก — แอปไม่มี flow เปิดบัญชีออนไลน์ ปุ่มจึงพาไปหน้า "ติดต่อเรา"
class _EmptyAccountView extends StatelessWidget {
  const _EmptyAccountView();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    padding: EdgeInsets.only(
                      bottom: 8,
                      top: 4,
                      right: 4,
                      left: 4,
                    ),
                    decoration: const BoxDecoration(
                      color: AppColors.white,
                      shape: BoxShape.circle,
                    ),
                    child: Image.asset('assets/image/passbook.png'),
                  ),
                  const Gap(14),
                  Text(
                    'คุณไม่มีบัญชีเงินฝาก',
                    style: AppTextStyles.s16.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const Gap(6),
                  Text(
                    'กรุณาติดต่อสหกรณ์เพื่อสอบถามรายละเอียด\n'
                    'และขั้นตอนการเปิดบัญชีเงินฝาก',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.s12.copyWith(
                      color: AppColors.textSecondary,
                      height: 1.5,
                    ),
                  ),
                  const Gap(22),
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
            ),
          ),
        ),
      ],
    );
  }
}

class _AccountCarouselWithHistory extends StatefulWidget {
  final List<SavingAccountItem> accounts;
  const _AccountCarouselWithHistory({required this.accounts});

  @override
  State<_AccountCarouselWithHistory> createState() =>
      _AccountCarouselWithHistoryState();
}

class _AccountCarouselWithHistoryState
    extends State<_AccountCarouselWithHistory> {
  final CarouselSliderController _carouselController =
      CarouselSliderController();
  late final AccountTransactionCubit _historyCubit;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _historyCubit = getIt<AccountTransactionCubit>();
    _historyCubit.load(accountNo: widget.accounts.first.accountNo);
  }

  @override
  void dispose() {
    _historyCubit.close();
    super.dispose();
  }

  void _onPageChanged(int index, CarouselPageChangedReason reason) {
    setState(() => _currentIndex = index);
    _historyCubit.load(accountNo: widget.accounts[index].accountNo);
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
                itemCount: widget.accounts.length,
                options: CarouselOptions(
                  height: carouselHeight,
                  viewportFraction: 0.8,
                  onPageChanged: _onPageChanged,
                ),
                itemBuilder: (context, index, realIndex) {
                  return _AccountCard(widget.accounts[index]);
                },
              );
            },
          ),

          if (widget.accounts.length > 1) ...[
            const SizedBox(height: 14),
            AnimatedSmoothIndicator(
              activeIndex: _currentIndex,
              count: widget.accounts.length,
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

          // กล่องขาวมนมุม ห่อประวัติเคลื่อนไหว เหมือนหน้าสินเชื่อ
          Expanded(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
              ),
              child: AccountTransactionView(
                accountNo: widget.accounts[_currentIndex].accountNo,
                // ดึงรีเฟรชในลิสต์ = โหลดยอดเงินในการ์ดใหม่ด้วย
                onRefreshExtra: () => context.read<SavingAccountCubit>().load(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AccountCard extends StatelessWidget {
  final SavingAccountItem account;
  const _AccountCard(this.account);

  String get _truncatedName {
    final name = account.accountName ?? '';
    return name.length > 30 ? '${name.substring(0, 30)}...' : name;
  }

  /// QR ปิดใช้งานชั่วคราว — แจ้งว่ายังไม่เปิดบริการแทนการเปิดหน้า QR
  /// โค้ดเดิมที่เปิด QrDetailPage ดูได้ใน git history
  void _openQrPage(BuildContext context) {
    showQrComingSoon(context);
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () => _showAccountDetailSheet(context),
      child: Column(
        children: [
          Expanded(
            child: Center(
              child: AspectRatio(
                aspectRatio: 1,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    // เขียวไล่สีเดียวกับปุ่มโอนเงิน/ชำระเงินหน้า Home
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [AppColors.primary, Color(0xFF5BBF4A)],
                    ),
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.25),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Center(
                    child: FractionallySizedBox(
                      widthFactor: 0.9,
                      heightFactor: 0.9,
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Stack(
                          children: [
                            IgnorePointer(
                              child: Image.asset(
                                'assets/logo/logo_re.png',
                                fit: BoxFit.cover,
                              ),
                            ),
                            Align(
                              alignment: Alignment.topRight,
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'บัญชี${account.accTypeDesc ?? account.accType}',
                                    style: AppTextStyles.s12.copyWith(
                                      color: AppColors.white,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Align(
                              alignment: Alignment.bottomRight,
                              child: InkWell(
                                onTap: () => _openQrPage(context),
                                borderRadius: BorderRadius.circular(8),
                                child: const Padding(
                                  padding: EdgeInsets.all(6),
                                  child: HugeIcon(
                                    icon: HugeIcons.strokeRoundedQrCode,
                                    size: 18,
                                    color: AppColors.white,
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

          const SizedBox(height: 14),
          Column(
            spacing: 2,
            children: [
              Text(
                '฿${numberFormatter.format(account.balance ?? 0)}',
                style: AppTextStyles.s14.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text(
                _truncatedName,
                style: AppTextStyles.s12.copyWith(
                  color: AppColors.textSecondary,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),

          const SizedBox(height: 4),
        ],
      ),
    );
  }

  void _showAccountDetailSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetContext) => _AccountDetailSheet(account: account),
    );
  }
}

/// เนื้อหาใน bottom sheet ตอนแตะการ์ดบัญชี — โชว์รายละเอียดเต็มของบัญชีนั้น
class _AccountDetailSheet extends StatelessWidget {
  final SavingAccountItem account;
  const _AccountDetailSheet({required this.account});

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.85,
      ),
      // พื้นหลังขาว+มุมโค้งอยู่นอก SafeArea เพื่อให้ทาสีเต็มถึงขอบจอจริง
      child: DecoratedBox(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: SingleChildScrollView(
          child: SafeArea(
            top: false,
            // padding เนื้อหาอยู่ใน SafeArea เพื่อไม่ให้โดน home indicator บัง
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: Column(
                spacing: 12,
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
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
                  Center(
                    child: Text(
                      'รายละเอียดบัญชีของฉัน',
                      style: AppTextStyles.s16.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  const Gap(10),
                  DetailRow.aligned(
                    label: 'ชื่อบัญชี',
                    value: account.accountName ?? '-',
                  ),
                  DetailRow.aligned(
                    label: 'ประเภทบัญชี',
                    value: account.accTypeDesc ?? account.accType,
                  ),
                  DetailRow.aligned(
                    label: 'เลขที่บัญชี',
                    value: AccountNoFormat.format(account.accountNo),
                  ),
                  DetailRow.aligned(
                    label: 'ยอดคงเหลือ',
                    value: '฿${numberFormatter.format(account.balance ?? 0)}',
                  ),
                  // เงินที่ติดค้ำประกันถอนไม่ได้ — บอกไว้ให้รู้ว่าทำไมถอนได้ไม่เต็มยอด
                  for (final h in account.guaranteeHolds)
                    DetailRow.aligned(
                      label: 'ติดค้ำประกัน',
                      value:
                          '฿${numberFormatter.format(h.amount ?? 0)} (สัญญา ${h.lcontId})',
                    ),
                  if (account.openDate != null) ...[
                    DetailRow.aligned(
                      label: 'วันที่เปิดบัญชี',
                      value: ThaiDateUtils.formatDateFull(account.openDate!),
                    ),
                  ],
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      SizedBox(
                        width: 120,
                        child: Text(
                          'รายการเคลื่อนไหว',
                          style: AppTextStyles.s14.copyWith(
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      InkWell(
                        onTap: () async {
                          // ขอ PIN ก่อนปิด sheet — กดยกเลิกแล้ว sheet ยังอยู่ที่เดิม
                          // ผู้ใช้ไม่ต้องเปิดการ์ดบัญชีใหม่
                          final unlocked = await ensureStepUp(context);
                          if (!unlocked || !context.mounted) return;

                          // เก็บ navigator ไว้ก่อน pop — หลังปิด sheet แล้ว context
                          // ของมันใช้หา Navigator ไม่ได้อีก
                          final navigator = Navigator.of(context);
                          navigator.pop(); // ปิด sheet ก่อน
                          navigator.push(
                            MaterialPageRoute(
                              builder: (_) => StatementPage(account: account),
                            ),
                          );
                        },
                        child: Row(
                          children: [
                            Text(
                              'แตะเพื่อดู',
                              textAlign: TextAlign.right,
                              style: AppTextStyles.s14.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w600,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Icon(
                              Icons.chevron_right,
                              size: 20,
                              color: AppColors.primary,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      SizedBox(
                        width: 120,
                        child: Text(
                          'สมุดบัญชี',
                          style: AppTextStyles.s14.copyWith(
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      InkWell(
                        onTap: () async {
                          Navigator.of(context).pop(); // ปิด sheet ก่อน
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) =>
                                  BookAccountPage(accountData: account),
                            ),
                          );
                        },
                        child: Row(
                          children: [
                            Text(
                              'แตะเพื่อดู',
                              textAlign: TextAlign.right,
                              style: AppTextStyles.s14.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w600,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Icon(
                              Icons.chevron_right,
                              size: 20,
                              color: AppColors.primary,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const Gap(26),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

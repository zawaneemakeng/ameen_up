import 'package:ameenx/core/di/injection.dart';
import 'package:ameenx/core/router/app_routes.dart';
import 'package:ameenx/core/theme/app_colors.dart';
import 'package:ameenx/core/theme/app_text_styles.dart';
import 'package:ameenx/features/accounts/bloc/saving_account_cubit.dart';
import 'package:ameenx/features/loan/bloc/loan_contact_cubit.dart';
import 'package:ameenx/features/loan/bloc/loan_contact_state.dart';
import 'package:ameenx/features/qr_me/page/qr_detail_page.dart';
import 'package:ameenx/features/share/cubit/member_share_cubit/member_share_cubit.dart';
import 'package:ameenx/features/welcome/cubit/member_basic_cubit/member_cubit.dart';
import 'package:ameenx/widget/app_refresh.dart';
import 'package:ameenx/widget/error_view.dart';
import 'package:ameenx/widget/skeleton/qr_me_skeleton.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';

/// 3 แท็บแยกหมวด (หุ้น/บัญชี/สินเชื่อ) แต่ละแท็บใช้ cubit ของตัวเองโหลดอิสระ พร้อม empty state
class QrMePage extends StatefulWidget {
  const QrMePage({super.key});

  @override
  State<QrMePage> createState() => _QrMePageState();
}

class _QrMePageState extends State<QrMePage>
    with SingleTickerProviderStateMixin {
  static const _tabTitles = ['หุ้น', 'บัญชี', 'สินเชื่อ'];

  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabTitles.length, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<MemberBasicCubit>()..load(),
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.background,
          elevation: 0,
          centerTitle: true,
          title: Text(
            'QR Code ของฉัน',
            style: AppTextStyles.s18.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          bottom: TabBar(
            controller: _tabController,
            labelColor: AppColors.primary,
            unselectedLabelColor: AppColors.textSecondary,
            indicatorColor: AppColors.primary,
            indicatorWeight: 3,
            labelStyle: AppTextStyles.s14.copyWith(fontWeight: FontWeight.w600),
            unselectedLabelStyle: AppTextStyles.s14,
            tabs: _tabTitles.map((title) => Tab(text: title)).toList(),
          ),
        ),
        body: BlocBuilder<MemberBasicCubit, MemberBasicState>(
          builder: (context, state) {
            final holderName = state is MemberBasicLoaded
                ? state.member.fullName
                : 'สมาชิก';

            return TabBarView(
              controller: _tabController,
              children: [
                _ShareQrSection(holderName: holderName),
                _AccountQrSection(holderName: holderName),
                _LoanQrSection(holderName: holderName),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// เด้งขอ PIN ใหม่ (step-up token หมดอายุกลางทาง) แล้วลองโหลดซ้ำถ้าผ่าน
Future<void> _handleStepUpRequired(
  BuildContext context,
  VoidCallback onRetry,
) async {
  final stepUpSuccess = await context.push<bool>(AppRoutes.pinEntry);
  if (!context.mounted) return;
  if (stepUpSuccess == true) {
    onRetry();
  }
}

class _ShareQrSection extends StatelessWidget {
  final String holderName;
  const _ShareQrSection({required this.holderName});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<MemberShareCubit>()..load(),
      child: BlocConsumer<MemberShareCubit, MemberShareState>(
        listener: (context, state) {
          if (state is MemberShareFailure && state.needsStepUp) {
            _handleStepUpRequired(
              context,
              () => context.read<MemberShareCubit>().load(),
            );
          }
        },
        builder: (context, state) {
          return AppRefresh(
            onRefresh: () => context.read<MemberShareCubit>().load(),
            child: switch (state) {
              MemberShareInitial() ||
              MemberShareLoading() => const _QrTabScroll(child: QrMeSkeleton()),
              MemberShareLoaded(:final shares) =>
                shares.isEmpty
                    ? const _QrEmptyTab(message: 'ไม่พบข้อมูลหุ้น')
                    // มีบัญชีหุ้นเดียว -> โชว์ QR ตรงๆ เลย ไม่ต้องกดเข้าไปเลือก
                    : shares.length == 1
                    ? _QrTabScroll(
                        child: QrDetailView(
                          title: 'QR บัญชีหุ้น',
                          subtitle:
                              'บัญชีหุ้น : ${shares.first.shareNoFormatted}',
                          data: shares.first.shareNo,
                          holderName: holderName,
                        ),
                      )
                    : _QrTabScroll(
                        child: Column(
                          children: [
                            for (final share in shares) ...[
                              _QrEntryCard(
                                holderName: holderName,
                                subtitle:
                                    'บัญชีหุ้น : ${share.shareNoFormatted}',
                                qrTitle: 'QR บัญชีหุ้น',
                                qrData: share.shareNo,
                                accentColor: AppColors.secondary,
                              ),
                              const Gap(12),
                            ],
                          ],
                        ),
                      ),
              MemberShareFailure(:final message, :final needsStepUp) =>
                needsStepUp
                    ? const SizedBox.shrink()
                    : _QrErrorTab(
                        message: message,
                        onRetry: () => context.read<MemberShareCubit>().load(),
                      ),
            },
          );
        },
      ),
    );
  }
}

class _AccountQrSection extends StatelessWidget {
  final String holderName;
  const _AccountQrSection({required this.holderName});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<SavingAccountCubit>()..load(),
      child: BlocConsumer<SavingAccountCubit, SavingAccountState>(
        listener: (context, state) {
          if (state is SavingAccountFailure && state.needsStepUp) {
            _handleStepUpRequired(
              context,
              () => context.read<SavingAccountCubit>().load(),
            );
          }
        },
        builder: (context, state) {
          return AppRefresh(
            onRefresh: () => context.read<SavingAccountCubit>().load(),
            child: switch (state) {
              SavingAccountInitial() || SavingAccountLoading() =>
                const _QrTabScroll(child: QrMeSkeleton()),
              SavingAccountLoaded(:final accounts) =>
                accounts.isEmpty
                    ? const _QrEmptyTab(message: 'ไม่พบข้อมูลบัญชี')
                    : _QrTabScroll(
                        child: Column(
                          children: [
                            for (final account in accounts) ...[
                              _QrEntryCard(
                                // หัวการ์ดในลิสต์ = ประเภทบัญชี แต่ชื่อใต้ QR ต้องเป็น
                                // ชื่อเจ้าของบัญชีเสมอ (holderName) — คนละค่ากัน
                                cardTitle:
                                    'บัญชี${account.accTypeDesc ?? account.accType}',
                                holderName: holderName,
                                subtitle: '${account.accountName}',
                                qrTitle: 'QR บัญชี${account.accTypeDesc ?? ''}',
                                qrData: account.accountNo,
                                accentColor: AppColors.primary,
                              ),
                              const Gap(16),
                            ],
                          ],
                        ),
                      ),
              SavingAccountFailure(:final message, :final needsStepUp) =>
                needsStepUp
                    ? const SizedBox.shrink()
                    : _QrErrorTab(
                        message: message,
                        onRetry: () =>
                            context.read<SavingAccountCubit>().load(),
                      ),
            },
          );
        },
      ),
    );
  }
}

class _LoanQrSection extends StatelessWidget {
  final String holderName;
  const _LoanQrSection({required this.holderName});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<LoanContactCubit>()..load(),
      child: BlocConsumer<LoanContactCubit, LoanContactState>(
        listener: (context, state) {
          if (state is LoanContactFailure && state.needsStepUp) {
            _handleStepUpRequired(
              context,
              () => context.read<LoanContactCubit>().load(),
            );
          }
        },
        builder: (context, state) {
          return AppRefresh(
            onRefresh: () => context.read<LoanContactCubit>().load(),
            child: switch (state) {
              LoanContactInitial() ||
              LoanContactLoading() => const _QrTabScroll(child: QrMeSkeleton()),
              LoanContactLoaded(:final loans) =>
                loans.isEmpty
                    ? const _QrEmptyTab(message: 'ไม่พบข้อมูลสินเชื่อ')
                    : _QrTabScroll(
                        child: Column(
                          children: [
                            for (final loan in loans) ...[
                              _QrEntryCard(
                                holderName: holderName,
                                subtitle:
                                    'สินเชื่อ${loan.lsubName ?? ''} : ${loan.lcontId}',
                                qrTitle: 'QR สินเชื่อ${loan.lsubName ?? ''}',
                                qrData: loan.lcontId,
                                accentColor: AppColors.textSecondary,
                              ),
                              const Gap(12),
                            ],
                          ],
                        ),
                      ),
              LoanContactFailure(:final message, :final needsStepUp) =>
                needsStepUp
                    ? const SizedBox.shrink()
                    : _QrErrorTab(
                        message: message,
                        onRetry: () => context.read<LoanContactCubit>().load(),
                      ),
            },
          );
        },
      ),
    );
  }
}

/// ห่อเนื้อหาแต่ละแท็บด้วย scroll + padding เดียวกัน
class _QrTabScroll extends StatelessWidget {
  final Widget child;
  const _QrTabScroll({required this.child});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      child: child,
    );
  }
}

/// ไม่มีข้อมูลในหมวดนี้เลย — โชว์ empty state แทนปล่อยแท็บว่างเปล่า
class _QrEmptyTab extends StatelessWidget {
  final String message;
  const _QrEmptyTab({required this.message});

  @override
  Widget build(BuildContext context) {
    return AppRefreshFill(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.qr_code_2_rounded,
                size: 40,
                color: AppColors.textSecondary.withValues(alpha: 0.5),
              ),
              const SizedBox(height: 12),
              Text(
                message,
                textAlign: TextAlign.center,
                style: AppTextStyles.s14.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// error state เต็มแท็บ — ใช้ ErrorView กลาง (widget/error_view.dart)
class _QrErrorTab extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _QrErrorTab({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return AppRefreshFill(
      child: ErrorView(message: message, onRetry: onRetry),
    );
  }
}

class _QrEntryCard extends StatelessWidget {
  /// ชื่อเจ้าของบัญชี — ใช้โชว์ใต้ QR ในหน้ารายละเอียดเสมอ (ไม่ใช่หัวการ์ด)
  final String holderName;

  /// หัวการ์ดในลิสต์ ไม่ระบุ = ใช้ [holderName] — แท็บบัญชีใช้ชื่อประเภทบัญชี
  /// แทน เพราะสมาชิกมีหลายบัญชี ถ้าโชว์ชื่อตัวเองซ้ำทุกใบจะแยกไม่ออก
  final String? cardTitle;

  final String subtitle;
  final String qrTitle;
  final String qrData;
  final Color accentColor;

  const _QrEntryCard({
    required this.holderName,
    this.cardTitle,
    required this.subtitle,
    required this.qrTitle,
    required this.qrData,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _showQrSheet(context),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(height: 4, color: accentColor),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          cardTitle ?? holderName,
                          style: AppTextStyles.s14.copyWith(
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          subtitle,
                          style: AppTextStyles.s12.copyWith(
                            color: AppColors.textSecondary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right,
                    color: AppColors.textSecondary,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showQrSheet(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => QrDetailPage(
          title: qrTitle,
          subtitle: subtitle,
          data: qrData,
          holderName: holderName,
        ),
      ),
    );
  }
}

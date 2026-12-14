import 'package:ameenx/core/di/injection.dart';
import 'package:ameenx/core/router/app_routes.dart';
import 'package:ameenx/core/router/step_up_navigation.dart';
import 'package:ameenx/core/theme/app_colors.dart';
import 'package:ameenx/core/theme/app_text_styles.dart';
import 'package:ameenx/features/accounts/bloc/saving_account_cubit.dart';
import 'package:ameenx/features/home/widgets/favorite_payee_section.dart';
import 'package:ameenx/features/home/widgets/home_account_balance.dart';
import 'package:ameenx/features/emergency_alert/emergency_alert_banner.dart';
import 'package:ameenx/features/home/cubit/overview_cubit/overview_cubit.dart';
import 'package:ameenx/features/home/cubit/recent_activity_cubit/recent_activity_cubit.dart';
import 'package:ameenx/features/home/widgets/recent_activity_section.dart';
import 'package:ameenx/features/news/cubit/news_cubit/news_cubit.dart';
import 'package:ameenx/features/news/page/news_section.dart';
import 'package:ameenx/features/noti/bloc/notification_cubit.dart';
import 'package:ameenx/features/welcome/cubit/member_basic_cubit/member_cubit.dart';
import 'package:ameenx/widget/app_refresh.dart';
import 'package:ameenx/widget/bg_home.dart';
import 'package:ameenx/features/home/widgets/expense_summary_card.dart';
import 'package:ameenx/features/home/widgets/home_menu_pager.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:badges/badges.dart' as badges;
import 'package:hugeicons/hugeicons.dart';
import 'package:gap/gap.dart';

class HomePage extends StatelessWidget {
  final GlobalKey? menuKey;
  final GlobalKey? notificationKey;

  const HomePage({super.key, this.menuKey, this.notificationKey});

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: MultiBlocProvider(
        // cubit ของ section ย้ายขึ้นมาไว้ที่นี่ (เดิมแต่ละ section สร้างเอง) — ปุ่มดึงรีเฟรช
        // อยู่ระดับหน้า ต้องเห็น cubit ของทุก section ถึงจะสั่งโหลดใหม่พร้อมกันได้
        providers: [
          BlocProvider(create: (_) => getIt<MemberBasicCubit>()..load()),
          BlocProvider(create: (_) => getIt<NotificationCubit>()..load()),
          BlocProvider(create: (_) => getIt<NewsListCubit>()..load()),
          BlocProvider(create: (_) => getIt<OverviewCubit>()..load()),
          BlocProvider(create: (_) => getIt<RecentActivityCubit>()..load()),
          BlocProvider(create: (_) => getIt<SavingAccountCubit>()..load()),
        ],
        child: Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: AppColors.background,
            elevation: 2,
            shadowColor: Colors.black.withValues(alpha: 0.1),
            surfaceTintColor: Colors.transparent,
            centerTitle: false,
            automaticallyImplyLeading: false,
            toolbarHeight: 70,
            title: Row(
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundImage: AssetImage('assets/logo/logo.png'),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'สวัสดี',
                        style: AppTextStyles.s16.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      BlocBuilder<MemberBasicCubit, MemberBasicState>(
                        builder: (context, state) {
                          final fullName = state is MemberBasicLoaded
                              ? state.member.fullName
                              : 'กำลังโหลด...';
                          return Text(
                            'คุณ$fullName',
                            style: AppTextStyles.s14.copyWith(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w500,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),

            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: BlocBuilder<NotificationCubit, NotificationState>(
                  builder: (context, state) {
                    final unread = state is NotificationLoaded
                        ? state.unreadCount
                        : 0;

                    return InkWell(
                      key: notificationKey,
                      onTap: () async {
                        await stepUpNavigation(context, AppRoutes.noti);
                        if (context.mounted) {
                          context.read<NotificationCubit>().load();
                        }
                      },
                      child: badges.Badge(
                        showBadge: unread > 0,
                        badgeContent: Text(
                          unread > 99 ? '99+' : '$unread',
                          style: AppTextStyles.s12.copyWith(
                            color: Colors.white,
                          ),
                        ),
                        badgeStyle: badges.BadgeStyle(
                          badgeColor: AppColors.secondary,
                          padding: const EdgeInsets.all(6),
                        ),
                        child: const HugeIcon(
                          icon: HugeIcons.strokeRoundedNotification02,
                          size: 28,
                          color: Colors.black,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
          // Builder เพื่อให้ context อยู่ใต้ MultiBlocProvider — ใช้ context ข้างนอกจะ read
          // cubit ไม่เจอ
          body: Builder(
            builder: (context) => AppRefresh(
              onRefresh: () => Future.wait([
                context.read<MemberBasicCubit>().load(),
                context.read<NotificationCubit>().load(),
                context.read<NewsListCubit>().load(),
                context.read<OverviewCubit>().load(),
                context.read<RecentActivityCubit>().load(),
                context.read<SavingAccountCubit>().load(),
              ]),
              child: SingleChildScrollView(
                child: Stack(
                  children: [
                    const BGHome(),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Column(
                          children: [
                            const Gap(30),
                            const HomeAccountBalance(),
                            const Gap(22),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                              ),
                              child: Row(
                                spacing: 16,
                                children: [
                                  Expanded(
                                    child: GestureDetector(
                                      onTap: () => stepUpNavigation(
                                        context,
                                        AppRoutes.transfer,
                                      ),
                                      child: Container(
                                        height: 62,
                                        decoration: BoxDecoration(
                                          color: AppColors.white,
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                        child: Row(
                                          spacing: 4,
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            HugeIcon(
                                              icon: HugeIcons
                                                  .strokeRoundedArrowDown02,
                                              color: AppColors.primary,
                                              size: 28,
                                            ),
                                            const SizedBox(height: 6),
                                            Text(
                                              'โอนเงิน',
                                              style: AppTextStyles.s16.copyWith(
                                                color: AppColors.textPrimary,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: GestureDetector(
                                      onTap: () => stepUpNavigation(
                                        context,
                                        AppRoutes.payment,
                                      ),
                                      child: Container(
                                        height: 62,
                                        decoration: BoxDecoration(
                                          color: AppColors.white,
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                        ),
                                        child: Row(
                                          spacing: 4,
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            HugeIcon(
                                              icon: HugeIcons
                                                  .strokeRoundedArrowUp02,
                                              color: AppColors.primary,
                                              size: 28,
                                            ),
                                            const SizedBox(height: 6),
                                            Text(
                                              'ชำระเงิน',
                                              style: AppTextStyles.s16.copyWith(
                                                color: AppColors.textPrimary,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Gap(22),
                          ],
                        ),
                        Container(
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(18),
                              topRight: Radius.circular(18),
                            ),
                          ),
                          child: Column(
                            children: [
                              HomeMenuPager(key: menuKey),
                              EmergencyAlertBanner(),
                              NewsSection(),
                              const FavoritePayeeSection(),
                              ExpenseSummaryCard(),
                              const RecentActivitySection(),
                              SizedBox(
                                height: MediaQuery.of(context).padding.bottom,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

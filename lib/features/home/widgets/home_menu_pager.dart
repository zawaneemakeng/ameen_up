import 'package:ameenx/core/router/app_routes.dart';
import 'package:ameenx/core/router/step_up_navigation.dart';
import 'package:ameenx/core/theme/app_colors.dart';
import 'package:ameenx/features/noti/bloc/notification_cubit.dart';
import 'package:ameenx/widget/home_menu_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';

class _MenuItemData {
  final dynamic icon;
  final String label;
  final VoidCallback onTap;

  const _MenuItemData({
    required this.icon,
    required this.label,
    required this.onTap,
  });
}

class HomeMenuPager extends StatefulWidget {
  const HomeMenuPager({super.key});

  @override
  State<HomeMenuPager> createState() => _HomeMenuPagerState();
}

class _HomeMenuPagerState extends State<HomeMenuPager> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  List<_MenuItemData> _homeMenuItems(BuildContext context) => [
    _MenuItemData(
      icon: HugeIcons.strokeRoundedSaveMoneyDollar,
      label: 'สินเชื่อ',
      onTap: () => stepUpNavigation(context, AppRoutes.loanContact),
    ),
    _MenuItemData(
      icon: HugeIcons.strokeRoundedMoneyBag02,
      label: 'เงินปันผล',
      onTap: () => stepUpNavigation(context, AppRoutes.shareDividend),
    ),
    _MenuItemData(
      icon: HugeIcons.strokeRoundedGift,
      label: 'สวัสดิการ',
      onTap: () => stepUpNavigation(context, AppRoutes.welfare),
    ),
    _MenuItemData(
      icon: HugeIcons.strokeRoundedLine,
      label: 'แจ้งเตือนไลน์',
      onTap: () async {
        await context.push(AppRoutes.lineLink);
        if (context.mounted) context.read<NotificationCubit>().load();
      },
    ),
    _MenuItemData(
      icon: HugeIcons.strokeRoundedBitcoinGraph,
      label: 'รวมค่าใช้จ่าย',
      onTap: () => stepUpNavigation(context, AppRoutes.yearlySummary),
    ),
    _MenuItemData(
      icon: HugeIcons.strokeRoundedCalculate,
      label: 'คำนวนสินเชื่อ',
      onTap: () => context.push(AppRoutes.loanCaculater),
    ),
    _MenuItemData(
      icon: HugeIcons.strokeRoundedContact02,
      label: 'ติดต่อเรา',
      onTap: () => context.push(AppRoutes.contactUs),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final items = _homeMenuItems(context);
    // หน้า 1 = 4 เมนูแรก, หน้า 2 = 3 เมนูที่เหลือ + ปุ่ม "อื่นๆ"
    final page1 = items.sublist(0, 4);
    final page2 = [
      ...items.sublist(4, 7), // รวมค่าใช้จ่าย, คำนวนสินเชื่อ, ติดต่อเรา
      _MenuItemData(
        icon: HugeIcons.strokeRoundedMore,
        label: 'เพิ่มเติม',
        // เมนูที่หน้าแรกไม่มี (แนะนำสินเชื่อ, เอกสาร) อยู่เป็นลิสต์ในหน้านี้
        onTap: () => context.push(AppRoutes.moreServices),
      ),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Column(
        children: [
          const SizedBox(height: 20),
          SizedBox(
            height: 110,
            child: PageView(
              controller: _pageController,
              onPageChanged: (index) {
                setState(() => _currentPage = index);
              },
              children: [
                _MenuRow(items: page1),
                _MenuRow(items: page2),
              ],
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(2, (index) {
              final bool isActive = index == _currentPage;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: isActive ? 20 : 5,
                height: 5,
                decoration: BoxDecoration(
                  color: isActive
                      ? AppColors.primary
                      : AppColors.textSecondary.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(3),
                ),
              );
            }),
          ),
          const Gap(16),
        ],
      ),
    );
  }
}

/// แถวเมนู ใช้ Expanded ล้วนเสมอ กระจายเท่ากันเต็มแถวไม่ว่าจะมีกี่ item
class _MenuRow extends StatelessWidget {
  final List<_MenuItemData> items;

  const _MenuRow({required this.items});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: items
          .map(
            (item) => Expanded(
              child: HomeMenuButton(
                icon: item.icon,
                label: item.label,
                onTap: item.onTap,
              ),
            ),
          )
          .toList(),
    );
  }
}

import 'package:ameenx/core/di/injection.dart';
import 'package:ameenx/core/theme/app_colors.dart';
import 'package:ameenx/core/theme/app_text_styles.dart';
import 'package:ameenx/core/utils/format_currency.dart';
import 'package:ameenx/data/models/notification_models.dart';
import 'package:ameenx/features/noti/bloc/notification_cubit.dart';
import 'package:ameenx/widget/app_refresh.dart';
import 'package:ameenx/widget/error_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';

class NotiPage extends StatelessWidget {
  const NotiPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<NotificationCubit>()..load(),
      child: const _NotiView(),
    );
  }
}

class _NotiView extends StatelessWidget {
  const _NotiView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        centerTitle: true,
        title: const Text('การแจ้งเตือน'),
        actions: [
          BlocBuilder<NotificationCubit, NotificationState>(
            builder: (context, state) {
              final unread = state is NotificationLoaded
                  ? state.unreadCount
                  : 0;
              if (unread == 0) return const SizedBox.shrink();
              return FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  foregroundColor: Theme.of(context).colorScheme.primary,
                  minimumSize: const Size(0, 52),
                ),
                onPressed: () =>
                    context.read<NotificationCubit>().markAllAsRead(),
                child: Text(
                  'อ่านทั้งหมด',
                  style: AppTextStyles.s12.copyWith(color: AppColors.primary),
                ),
              );
            },
          ),
        ],
      ),
      body: BlocBuilder<NotificationCubit, NotificationState>(
        builder: (context, state) {
          return switch (state) {
            NotificationInitial() || NotificationLoading() => const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            ),

            NotificationLoaded(:final items) => AppRefresh(
              onRefresh: () => context.read<NotificationCubit>().load(),
              child: items.isEmpty
                  ? const AppRefreshFill(child: _EmptyView())
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                      itemCount: items.length,
                      separatorBuilder: (_, _) => const Gap(10),
                      itemBuilder: (context, index) =>
                          _NotificationCard(items[index]),
                    ),
            ),

            NotificationFailure(:final message) => AppRefresh(
              onRefresh: () => context.read<NotificationCubit>().load(),
              child: AppRefreshFill(
                child: ErrorView(
                  padding: const EdgeInsets.all(24),
                  message: message,
                  onRetry: () => context.read<NotificationCubit>().load(),
                ),
              ),
            ),
          };
        },
      ),
    );
  }
}

class _EmptyView extends StatelessWidget {
  const _EmptyView();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: const BoxDecoration(
              color: AppColors.white,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.notifications_none_rounded,
              size: 34,
              color: AppColors.primary,
            ),
          ),
          const Gap(14),
          Text(
            'ยังไม่มีการแจ้งเตือน',
            style: AppTextStyles.s16.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const Gap(6),
          Text(
            'เมื่อมีข่าวสารหรือความเคลื่อนไหว\nจะแสดงที่นี่',
            textAlign: TextAlign.center,
            style: AppTextStyles.s12.copyWith(color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _NotificationCard extends StatelessWidget {
  final NotificationItem notification;

  const _NotificationCard(this.notification);

  @override
  Widget build(BuildContext context) {
    final unread = !notification.isRead;

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () =>
          context.read<NotificationCubit>().markAsRead(notification.id),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
          // ยังไม่อ่าน -> ขอบสีแบรนด์บางๆ ให้แยกออกจากรายการที่อ่านแล้ว
          border: Border.all(
            color: unread ? AppColors.primary : AppColors.border,
            width: unread ? 1.2 : 1,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                _iconFor(notification.category),
                size: 20,
                color: unread ? AppColors.primary : AppColors.textSecondary,
              ),
            ),
            const Gap(12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          notification.title,
                          style: AppTextStyles.s14.copyWith(
                            // ยังไม่อ่าน = ตัวหนา (สัญญาณเดียวกับกล่องอีเมลทั่วไป)
                            fontWeight: unread
                                ? FontWeight.w600
                                : FontWeight.w500,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      if (unread) ...[
                        const Gap(8),
                        Container(
                          margin: const EdgeInsets.only(top: 6),
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                    ],
                  ),
                  const Gap(4),
                  Text(
                    notification.message,
                    style: AppTextStyles.s12.copyWith(
                      color: AppColors.textSecondary,
                      height: 1.5,
                    ),
                  ),
                  const Gap(8),
                  Text(
                    _relativeTime(notification.createdAt),
                    style: AppTextStyles.s10.copyWith(
                      color: AppColors.disabled,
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

  /// category เป็น string อิสระฝั่ง backend — ค่าที่ยังไม่รู้จักต้องตกไปไอคอนกลาง ไม่ throw
  IconData _iconFor(String category) => switch (category) {
    'TERMS' => Icons.assignment_turned_in_outlined,
    'NEWS' => Icons.campaign_outlined,
    'ACCOUNT' => Icons.account_balance_wallet_outlined,
    'SECURITY' => Icons.lock_outline_rounded,
    _ => Icons.notifications_none_rounded,
  };

  String _relativeTime(DateTime createdAt) {
    final diff = DateTime.now().difference(createdAt);
    if (diff.inMinutes < 1) return 'เมื่อสักครู่';
    if (diff.inMinutes < 60) return '${diff.inMinutes} นาทีที่แล้ว';
    if (diff.inHours < 24) return '${diff.inHours} ชั่วโมงที่แล้ว';
    if (diff.inDays < 7) return '${diff.inDays} วันที่แล้ว';
    return formatThaiDate(createdAt);
  }
}

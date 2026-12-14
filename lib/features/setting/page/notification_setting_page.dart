import 'package:ameenx/core/di/injection.dart';
import 'package:ameenx/core/theme/app_colors.dart';
import 'package:ameenx/core/theme/app_text_styles.dart';
import 'package:ameenx/features/setting/bloc/notification_setting_cubit.dart';
import 'package:ameenx/widget/app_refresh.dart';
import 'package:ameenx/widget/error_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';

class NotificationSettingPage extends StatelessWidget {
  const NotificationSettingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<NotificationSettingCubit>()..load(),
      child: const _NotificationSettingView(),
    );
  }
}

class _NotificationSettingView extends StatelessWidget {
  const _NotificationSettingView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        centerTitle: true,
        title: const Text('ตั้งค่าการแจ้งเตือน'),
      ),
      body: BlocBuilder<NotificationSettingCubit, NotificationSettingState>(
        builder: (context, state) {
          return switch (state) {
            NotificationSettingLoading() => const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            ),

            NotificationSettingFailure(:final message) => AppRefresh(
              onRefresh: () => context.read<NotificationSettingCubit>().load(),
              child: AppRefreshFill(
                child: ErrorView(
                  padding: const EdgeInsets.all(24),
                  message: message,
                  onRetry: () =>
                      context.read<NotificationSettingCubit>().load(),
                ),
              ),
            ),

            NotificationSettingLoaded(:final setting, :final isSaving) =>
              AppRefresh(
                onRefresh: () =>
                    context.read<NotificationSettingCubit>().load(),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                  children: [
                    _Card(
                      children: [
                        _SwitchItem(
                          icon: Icons.notifications_active_outlined,
                          title: 'เปิดการแจ้งเตือน',
                          subtitle:
                              'ปิดแล้วจะไม่มีการแจ้งเตือนเด้งบนเครื่อง '
                              'แต่ยังดูย้อนหลังได้ในกล่องแจ้งเตือน',
                          value: setting.pushEnabled,
                          enabled: !isSaving,
                          onChanged: (v) => context
                              .read<NotificationSettingCubit>()
                              .setPushEnabled(v),
                        ),
                      ],
                    ),

                    const Gap(20),
                    Padding(
                      padding: const EdgeInsets.only(left: 4, bottom: 8),
                      child: Text(
                        'ประเภทการแจ้งเตือน',
                        style: AppTextStyles.s12.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),

                    // ปิดสวิตช์รวมแล้ว สวิตช์ย่อยจะกดไม่ได้ แต่ยังเห็นค่าที่ตั้งไว้เดิม
                    _Card(
                      children: [
                        _SwitchItem(
                          icon: Icons.campaign_outlined,
                          title: 'ข่าวสารและประกาศ',
                          subtitle: 'ข่าวสาร ประกาศ และกิจกรรมจากสหกรณ์',
                          value: setting.newsEnabled,
                          enabled: setting.pushEnabled && !isSaving,
                          onChanged: (v) => context
                              .read<NotificationSettingCubit>()
                              .setNewsEnabled(v),
                        ),
                        const _ItemDivider(),
                        _SwitchItem(
                          icon: Icons.account_balance_wallet_outlined,
                          title: 'ความเคลื่อนไหวบัญชี',
                          subtitle: 'บัญชีเงินฝาก ทุนเรือนหุ้น และสินเชื่อ',
                          value: setting.accountEnabled,
                          enabled: setting.pushEnabled && !isSaving,
                          onChanged: (v) => context
                              .read<NotificationSettingCubit>()
                              .setAccountEnabled(v),
                        ),
                        const _ItemDivider(),
                        _SwitchItem(
                          icon: Icons.assignment_turned_in_outlined,
                          title: 'ข้อตกลงและนโยบาย',
                          subtitle:
                              'เมื่อมีการปรับปรุงข้อตกลงและนโยบายฉบับใหม่',
                          value: setting.termsEnabled,
                          enabled: setting.pushEnabled && !isSaving,
                          onChanged: (v) => context
                              .read<NotificationSettingCubit>()
                              .setTermsEnabled(v),
                        ),
                      ],
                    ),

                    const Gap(16),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.lock_outline_rounded,
                            size: 18,
                            color: AppColors.primary,
                          ),
                          const Gap(10),
                          Expanded(
                            child: Text(
                              'การแจ้งเตือนด้านความปลอดภัย เช่น การเปลี่ยนPIN '
                              'จะถูกส่งเสมอเพื่อความปลอดภัยของบัญชี ไม่สามารถปิดได้',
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
              ),
          };
        },
      ),
    );
  }
}

class _Card extends StatelessWidget {
  final List<Widget> children;
  const _Card({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      child: Column(children: children),
    );
  }
}

class _ItemDivider extends StatelessWidget {
  const _ItemDivider();

  @override
  Widget build(BuildContext context) =>
      const Divider(height: 0.5, color: AppColors.divider);
}

class _SwitchItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final bool enabled;
  final ValueChanged<bool> onChanged;

  const _SwitchItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.enabled,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    // สวิตช์ที่กดไม่ได้ต้องดู "จางลง" ทั้งแถว ไม่ใช่แค่ตัวสวิตช์
    return Opacity(
      opacity: enabled ? 1 : 0.45,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Icon(icon, size: 22, color: AppColors.textPrimary),
            const Gap(12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTextStyles.s14.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const Gap(2),
                  Text(
                    subtitle,
                    style: AppTextStyles.s12.copyWith(
                      color: AppColors.textSecondary,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            const Gap(8),
            Switch.adaptive(
              value: value,
              activeThumbColor: Colors.white,
              activeTrackColor: AppColors.primary,
              onChanged: enabled ? onChanged : null,
            ),
          ],
        ),
      ),
    );
  }
}

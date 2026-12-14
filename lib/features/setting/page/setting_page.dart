import 'package:ameenx/core/di/injection.dart';
import 'package:ameenx/core/router/app_routes.dart';
import 'package:ameenx/core/theme/app_colors.dart';
import 'package:ameenx/core/theme/app_text_styles.dart';
import 'package:ameenx/core/utils/app_review_service.dart';
import 'package:ameenx/core/utils/text_mask.dart';
import 'package:ameenx/data/models/member_models.dart';
import 'package:ameenx/features/member/cubit/profile_photo_cubit/profile_photo_cubit.dart';
import 'package:ameenx/features/setting/widget/app_version_item.dart';
import 'package:ameenx/features/setting/widget/avatar_picker.dart';
import 'package:ameenx/features/setting/widget/biometric_toggle_item.dart';
import 'package:ameenx/features/verify_identity/domain/repositories/auth_repository.dart';
import 'package:ameenx/features/welcome/cubit/member_basic_cubit/member_cubit.dart';
import 'package:ameenx/widget/app_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:gap/gap.dart';

class SettingPage extends StatelessWidget {
  const SettingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => getIt<MemberBasicCubit>()..load()),
        // ย้ายมาจาก MemberDetailPage — จุดจัดการรูปโปรไฟล์ควรอยู่หน้าตั้งค่า
        BlocProvider(create: (_) => getIt<ProfilePhotoCubit>()..load()),
      ],
      child: const _SettingView(),
    );
  }
}

class _SettingView extends StatelessWidget {
  const _SettingView();

  void _copyMemberId(BuildContext context, String memId) {
    Clipboard.setData(ClipboardData(text: memId));
    showAppSnackBar(
      context,
      message: 'คัดลอกเลขสมาชิกแล้ว',
      type: AppSnackBarType.success,
    );
  }

  /// เมนู "ให้คะแนนแอป" — ลอง in-app review ก่อน ถ้าไม่ได้ค่อยเปิดหน้า store
  Future<void> _rateApp(BuildContext context) async {
    final ok = await AppReviewService.rateApp();
    if (!ok && context.mounted) {
      showAppSnackBar(
        context,
        message: 'ไม่สามารถเปิดหน้าให้คะแนนได้ กรุณาลองใหม่อีกครั้ง',
        type: AppSnackBarType.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('การตั้งค่า'),
        elevation: 0,
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BlocBuilder<MemberBasicCubit, MemberBasicState>(
                builder: (context, state) {
                  // ต้องบังคับความกว้างเต็มบรรทัด ไม่งั้นการ์ดโปรไฟล์ไม่อยู่กึ่งกลาง
                  return SizedBox(
                    width: double.infinity,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const AvatarPicker(),
                        switch (state) {
                          MemberBasicInitial() ||
                          MemberBasicLoading() => _buildLoadingPlaceholder(),
                          MemberBasicLoaded(:final member) => _buildLoaded(
                            context,
                            member,
                          ),
                          MemberBasicFailure(:final message) => Text(
                            message,
                            style: AppTextStyles.s14.copyWith(
                              color: Colors.grey[600],
                            ),
                            textAlign: TextAlign.center,
                          ),
                        },
                      ],
                    ),
                  );
                },
              ),
              const Gap(18),

              _sectionHeader('บัญชี'),
              _item(
                icon: HugeIcons.strokeRoundedUser,
                title: 'ข้อมูลส่วนตัว',
                onTap: () => context.push(AppRoutes.memberDetail),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 10, bottom: 16),
                child: const Divider(height: 0.6, color: AppColors.divider),
              ),
              _sectionHeader('ความปลอดภัย'),
              _item(
                icon: HugeIcons.strokeRoundedPinCode,
                title: 'เปลี่ยนรหัสผ่าน PIN',
                onTap: () =>
                    context.push(AppRoutes.changePin), // เปลี่ยนจาก () {} ว่างๆ
              ),
              const BiometricToggleItem(),

              Padding(
                padding: const EdgeInsets.only(top: 10, bottom: 16),
                child: const Divider(height: 0.6, color: AppColors.divider),
              ),
              _sectionHeader('ทั่วไป'),

              _item(
                icon: HugeIcons.strokeRoundedNotification02,
                title: 'ตั้งค่าการแจ้งเตือน',
                onTap: () => context.push(AppRoutes.notificationSetting),
              ),
              _item(
                icon: HugeIcons.strokeRoundedStar,
                title: 'ให้คะแนนแอป',
                onTap: () => _rateApp(context),
              ),
              _item(
                icon: HugeIcons.strokeRoundedMail01,
                title: 'ติดต่อเรา',
                onTap: () => context.push(AppRoutes.contactUs),
              ),
              const AppVersionItem(),
              Padding(
                padding: const EdgeInsets.only(top: 10, bottom: 16),
                child: const Divider(height: 0.6, color: AppColors.divider),
              ),
              _item(
                icon: HugeIcons.strokeRoundedLogout03,
                title: 'ออกจากระบบ',
                titleColor: Colors.red[600],
                iconColor: Colors.red[600],
                onTap: () {
                  _showLogoutDialog(context);
                },
              ),

              SizedBox(height: MediaQuery.of(context).padding.bottom),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingPlaceholder() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 140,
          height: 16,
          decoration: BoxDecoration(
            color: Colors.grey[200],
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const Gap(8),
        Container(
          width: 100,
          height: 12,
          decoration: BoxDecoration(
            color: Colors.grey[200],
            borderRadius: BorderRadius.circular(4),
          ),
        ),
      ],
    );
  }

  Widget _buildLoaded(BuildContext context, MemberBasicResponse member) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const Gap(12),
        Text(
          member.fullNameWithTitle,
          style: AppTextStyles.s14.copyWith(
            fontWeight: FontWeight.w400,
            color: AppColors.textPrimary,
          ),
        ),
        const Gap(6),
        // ไอคอนคัดลอกมีแค่ฝั่งขวา ทำให้ Row เอียง — ใส่ spacer ขนาดเท่ากันถ่วงน้ำหนักฝั่งซ้าย
        Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Opacity(
              opacity: 0,
              child: IgnorePointer(child: _CopyMemberIdIcon()),
            ),
            Text(
              'เลขที่สมาชิก: ',
              style: AppTextStyles.s14.copyWith(
                fontWeight: FontWeight.w400,
                color: AppColors.textPrimary,
              ),
            ),
            Text(
              MaskUtil.memberNo(member.memId),
              style: AppTextStyles.s14.copyWith(
                fontWeight: FontWeight.w400,
                color: AppColors.textPrimary,
              ),
            ),
            InkWell(
              onTap: () => _copyMemberId(context, member.memId),
              borderRadius: BorderRadius.circular(4),
              child: const _CopyMemberIdIcon(),
            ),
          ],
        ),
      ],
    );
  }

  Widget _sectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 12),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: Colors.grey,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _item({
    required dynamic icon,
    required String title,
    VoidCallback? onTap,
    Widget? trailing,
    Color? titleColor,
    Color? iconColor,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            HugeIcon(
              icon: icon,
              color: iconColor ?? AppColors.textPrimary,
              size: 22,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: titleColor ?? Colors.black87,
                ),
              ),
            ),
            trailing ??
                Icon(Icons.chevron_right, size: 20, color: Colors.grey[400]),
          ],
        ),
      ),
    );
  }

  // bottom sheet ทรงเดียวกับ IdleTimeoutGuard แต่ยกเลิกได้ (ไม่ใช่ security gate)
  void _showLogoutDialog(BuildContext parentContext) {
    showModalBottomSheet<void>(
      context: parentContext,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.35),
      elevation: 0,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 32),
          child: Material(
            color: Colors.white,
            elevation: 8,
            shadowColor: Colors.black.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(18),
            clipBehavior: Clip.antiAlias,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.logout_rounded, size: 40, color: Colors.red[600]),
                  const SizedBox(height: 12),
                  const Text(
                    'ออกจากระบบ',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 18,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'คุณแน่ใจหรือไม่ว่าต้องการออกจากระบบ?',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton(
                          style: FilledButton.styleFrom(
                            minimumSize: const Size(0, 52),
                            foregroundColor: Theme.of(
                              sheetContext,
                            ).colorScheme.primary,
                            backgroundColor: Colors.transparent,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            side: BorderSide(color: Colors.grey[300]!),
                          ),
                          onPressed: () => Navigator.pop(sheetContext),
                          child: Text(
                            'ยกเลิก',
                            style: TextStyle(
                              color: Colors.grey[700],
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton(
                          style: FilledButton.styleFrom(
                            minimumSize: const Size(0, 52),
                            backgroundColor: Colors.red[600],
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                          onPressed: () async {
                            // ต้องใช้ parentContext ไม่ใช่ sheetContext — sheetContext unmounted ทันทีหลัง pop
                            Navigator.pop(
                              sheetContext,
                            ); // ปิด sheet ก่อน — logout() ล้าง session แม้ API จะพลาด
                            await getIt<AuthRepository>().logout();
                            if (!parentContext.mounted) return;
                            // hasSession: false -> Welcome โชว์แบบยังไม่เคย login
                            parentContext.go(
                              AppRoutes.welcome,
                              extra: {'hasSession': false},
                            );
                          },
                          child: const Text(
                            'ออกจากระบบ',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// ไอคอนคัดลอกเลขที่สมาชิก — แยกออกมาเพื่อให้ตัวจริงกับ spacer โปร่งใสขนาดเท่ากันเป๊ะ
class _CopyMemberIdIcon extends StatelessWidget {
  const _CopyMemberIdIcon();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.fromLTRB(4, 2, 2, 2),
      child: Icon(Icons.copy_rounded, size: 16, color: Colors.grey),
    );
  }
}

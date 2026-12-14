import 'package:ameenx/core/di/injection.dart';
import 'package:ameenx/core/theme/app_colors.dart';
import 'package:ameenx/core/theme/app_text_styles.dart';
import 'package:ameenx/data/models/branch_models.dart';
import 'package:ameenx/features/contact_us/cubit/branch_cubit.dart';
import 'package:ameenx/widget/app_refresh.dart';
import 'package:ameenx/widget/app_snackbar.dart';
import 'package:ameenx/widget/skeleton/contact_us_skeleton.dart';
import 'package:ameenx/widget/error_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';

class ContactUsPage extends StatelessWidget {
  const ContactUsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<BranchCubit>()..load(),
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.background,
          elevation: 0,
          centerTitle: true,
          title: const Text('ติดต่อเรา'),
        ),
        body: BlocBuilder<BranchCubit, BranchState>(
          builder: (context, state) {
            return switch (state) {
              BranchInitial() || BranchLoading() => const ContactUsSkeleton(),
              BranchLoaded(:final items) => AppRefresh(
                onRefresh: () => context.read<BranchCubit>().load(),
                child: items.isEmpty
                    ? const AppRefreshFill(child: _EmptyView())
                    : _BranchListView(items),
              ),
              BranchFailure(:final message) => AppRefresh(
                onRefresh: () => context.read<BranchCubit>().load(),
                child: AppRefreshFill(
                  child: ErrorView(
                    padding: const EdgeInsets.all(24),
                    message: message,
                    onRetry: () => context.read<BranchCubit>().load(),
                  ),
                ),
              ),
            };
          },
        ),
      ),
    );
  }
}

class _BranchListView extends StatelessWidget {
  final List<BranchItem> items;
  const _BranchListView(this.items);

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      // +1 = การ์ดช่องทางออนไลน์ท้ายสุด (ไม่ได้มาจาก API เป็นค่าคงที่ในแอป)
      itemCount: items.length + 1,
      separatorBuilder: (_, _) => const SizedBox(height: 14),
      itemBuilder: (context, index) => index < items.length
          ? _BranchCard(items[index])
          : const _SocialCard(),
    );
  }
}

/// การ์ดข้อมูลสาขา — เน้นที่อยู่กับช่องทางติดต่อ (โทร/แฟกซ์) เท่านั้น
class _BranchCard extends StatelessWidget {
  final BranchItem branch;
  const _BranchCard(this.branch);

  /// เปิดแอปโทรศัพท์พร้อมเบอร์ — ผู้ใช้ยังต้องกดโทรเองอีกที (พฤติกรรมของ tel:)
  Future<void> _call(BuildContext context, String phone) async {
    // ตัดทุกอย่างที่ไม่ใช่ตัวเลขออก — ในฐานมีขีด/ช่องว่างปนมา tel: จะไม่รู้จัก
    final digits = phone.replaceAll(RegExp(r'[^0-9+]'), '');
    final launched = await launchUrl(Uri(scheme: 'tel', path: digits));
    if (!launched && context.mounted) {
      showAppSnackBar(
        context,
        message: 'เปิดแอปโทรศัพท์ไม่ได้ กรุณาคัดลอกเบอร์แทน',
        type: AppSnackBarType.error,
      );
    }
  }

  void _copy(BuildContext context, String label, String value) {
    Clipboard.setData(ClipboardData(text: value));
    showAppSnackBar(
      context,
      message: 'คัดลอก$labelแล้ว',
      type: AppSnackBarType.success,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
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
          Row(
            children: [
              Image.asset('assets/logo/logo.png', width: 42, height: 42),

              Expanded(
                child: Text(
                  (branch.brName == null || branch.brName!.isEmpty)
                      ? 'สาขา ${branch.brNo}'
                      : branch.brName!,
                  style: AppTextStyles.s16.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(height: 0.6, color: AppColors.divider),
          const SizedBox(height: 14),

          _InfoRow(icon: Icons.location_on_outlined, text: branch.fullAddress),

          if (branch.brTelno != null && branch.brTelno!.isNotEmpty) ...[
            const SizedBox(height: 10),
            _InfoRow(
              icon: Icons.call_outlined,
              text: branch.brTelno!,
              // แตะที่เบอร์ = โทรออก ส่วนปุ่มขวายังคัดลอกได้เหมือนเดิม
              onTap: () => _call(context, branch.brTelno!),
              highlight: true,
              trailing: _CopyButton(
                onTap: () => _copy(context, 'เบอร์โทร', branch.brTelno!),
              ),
            ),
          ],

          if (branch.brFaxno != null && branch.brFaxno!.isNotEmpty) ...[
            const SizedBox(height: 10),
            _InfoRow(
              icon: Icons.call_outlined,
              text: branch.brFaxno!,
              trailing: _CopyButton(
                onTap: () => _copy(context, 'เบอร์แฟกซ์', branch.brFaxno!),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String text;
  final Widget? trailing;
  final VoidCallback? onTap;

  /// แถวที่กดได้ต้องดูกดได้ — ใช้สี primary ให้ต่างจากข้อความเฉยๆ
  final bool highlight;

  const _InfoRow({
    required this.icon,
    required this.text,
    this.trailing,
    this.onTap,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = highlight ? AppColors.primary : AppColors.textPrimary;

    Widget label = Text(
      text,
      style: AppTextStyles.s14.copyWith(
        color: color,
        fontWeight: highlight ? FontWeight.w600 : null,
      ),
    );
    if (onTap != null) {
      label = InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: label,
        ),
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          color: highlight ? color : AppColors.textSecondary,
          size: 18,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Align(alignment: Alignment.centerLeft, child: label),
        ),
        ?trailing,
      ],
    );
  }
}

class _CopyButton extends StatelessWidget {
  final VoidCallback onTap;
  const _CopyButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: const Padding(
        padding: EdgeInsets.all(4),
        child: Icon(Icons.copy_rounded, size: 16, color: Colors.grey),
      ),
    );
  }
}

/// ช่องทางออนไลน์ — fix ไว้ในแอป ไม่ได้มาจาก API
/// (ตาราง bk_m_branch มีแค่ที่อยู่/โทร/แฟกซ์ ไม่มี field โซเชียล)
class _SocialCard extends StatelessWidget {
  const _SocialCard();

  static const _facebookUrl =
      'https://www.facebook.com/p/'
      '%E0%B8%AA%E0%B8%AB%E0%B8%81%E0%B8%A3%E0%B8%93%E0%B9%8C'
      '%E0%B8%AD%E0%B8%AD%E0%B8%A1%E0%B8%97%E0%B8%A3%E0%B8%B1%E0%B8%9E%E0%B8%A2%E0%B9%8C'
      '-%E0%B8%AD%E0%B8%B1%E0%B8%A5-%E0%B8%AD%E0%B8%B0%E0%B8%A1%E0%B8%B5%E0%B8%99'
      '-%E0%B8%88%E0%B8%B3%E0%B8%81%E0%B8%B1%E0%B8%94-100003924552294/';

  Future<void> _open(BuildContext context) async {
    // externalApplication = ให้แอป Facebook เปิดถ้าติดตั้งไว้ ไม่งั้นตกไปที่เบราว์เซอร์
    final launched = await launchUrl(
      Uri.parse(_facebookUrl),
      mode: LaunchMode.externalApplication,
    );
    if (!launched && context.mounted) {
      showAppSnackBar(
        context,
        message: 'เปิดลิงก์ไม่สำเร็จ',
        type: AppSnackBarType.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'ช่องทางออนไลน์',
            style: AppTextStyles.s14.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 14),
          const Divider(height: 0.6, color: AppColors.divider),
          const SizedBox(height: 14),
          _InfoRow(
            icon: Icons.facebook,
            text: 'สหกรณ์ออมทรัพย์ อัล-อะมีน จำกัด',
            onTap: () => _open(context),
            highlight: true,
            trailing: const Icon(
              Icons.open_in_new_rounded,
              size: 16,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyView extends StatelessWidget {
  const _EmptyView();

  @override
  Widget build(BuildContext context) {
    return const Center(child: Text('ไม่พบข้อมูลสาขา'));
  }
}

import 'package:ameenx/core/theme/app_colors.dart';
import 'package:ameenx/core/theme/app_text_styles.dart';
import 'package:ameenx/widget/app_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

/// ข้อมูลติดต่อสหกรณ์ — fix ไว้ในแอป ไม่ดึงจาก API (branch/list)
/// ⚠️ เปลี่ยนที่อยู่/เบอร์ แก้ที่นี่ที่เดียว
class _CoopContact {
  static const name = 'สหกรณ์ อัล-อามีนสตูล จำกัด';
  static const address =
      'เลขที่ 180 หมู่ 5 ตำบลควนโดน อำเภอควนโดน จังหวัดสตูล 91160';

  /// ข้อความค้นหาใน Google Maps — ใช้ตามพิกัดที่สหกรณ์ให้มา (ต่างจากเลขที่บ้าน)
  static const mapQuery = '406 ต.ควนโดน อ.ควนโดน สตูล 91160';
  static const phones = ['080-890-9565', '086-956-1226'];
}

class ContactUsPage extends StatelessWidget {
  const ContactUsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        centerTitle: true,
        title: const Text('ติดต่อเรา'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [_ContactCard(), SizedBox(height: 14), _SocialCard()],
      ),
    );
  }
}

/// การ์ดข้อมูลสหกรณ์ — ที่อยู่ (แตะเปิดแผนที่) + เบอร์โทร (แตะโทร / คัดลอก)
class _ContactCard extends StatelessWidget {
  const _ContactCard();

  /// เปิดแอปโทรศัพท์พร้อมเบอร์ — ผู้ใช้ยังต้องกดโทรเองอีกที (พฤติกรรมของ tel:)
  Future<void> _call(BuildContext context, String phone) async {
    // ตัดขีดออก — tel: ไม่รู้จักขีด/ช่องว่าง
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

  Future<void> _openMap(BuildContext context) async {
    final uri = Uri.https('www.google.com', '/maps/search/', {
      'api': '1',
      'query': _CoopContact.mapQuery,
    });
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched && context.mounted) {
      showAppSnackBar(
        context,
        message: 'เปิดแผนที่ไม่สำเร็จ',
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
              ClipOval(
                child: Image.asset(
                  'assets/logo/logo.png',
                  width: 42,
                  height: 42,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  _CoopContact.name,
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

          _InfoRow(
            icon: Icons.location_on_outlined,
            text: _CoopContact.address,
            trailing: _CopyButton(
              onTap: () => _copy(context, 'ที่อยู่', _CoopContact.address),
            ),
          ),
          const SizedBox(height: 10),
          _InfoRow(
            icon: Icons.map_outlined,
            text: 'ดูแผนที่',
            onTap: () => _openMap(context),
            highlight: true,
            trailing: const Icon(
              Icons.open_in_new_rounded,
              size: 16,
              color: Colors.grey,
            ),
          ),

          for (final phone in _CoopContact.phones) ...[
            const SizedBox(height: 10),
            _InfoRow(
              icon: Icons.call_outlined,
              text: phone,
              // แตะที่เบอร์ = โทรออก ส่วนปุ่มขวาคัดลอก
              onTap: () => _call(context, phone),
              highlight: true,
              trailing: _CopyButton(
                onTap: () => _copy(context, 'เบอร์โทร', phone),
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

  // เพจสหกรณ์ อัล-อามีนสตูล จำกัด (ตัด query ติดตามของ Facebook ออกแล้ว)
  static const _facebookUrl =
      'https://www.facebook.com/shkrn.xal.xa.min.stul.cakad/';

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
            text: 'สหกรณ์ อัล-อามีนสตูล จำกัด',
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

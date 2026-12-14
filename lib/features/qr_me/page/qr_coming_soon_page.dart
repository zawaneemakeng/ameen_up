import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:ameenx/core/theme/app_colors.dart';
import 'package:ameenx/core/theme/app_text_styles.dart';
import 'package:ameenx/widget/app_bar_header.dart';
import 'package:ameenx/widget/app_snackbar.dart';

/// ข้อความเดียวที่ใช้ทุกทางเข้าของ QR — แก้ที่เดียวตอนเปิดใช้จริง
const String kQrComingSoonMessage = 'เปิดใช้บริการเร็วๆ นี้';

/// แจ้งว่ายังไม่เปิดใช้ ใช้กับปุ่มลัด QR ในหน้าบัญชี/หุ้น/สินเชื่อ
void showQrComingSoon(BuildContext context) =>
    showAppSnackBarSoon(context, message: kQrComingSoonMessage);

/// หน้าแทนแท็บคิวอาร์โค้ดระหว่างที่ยังไม่เปิดใช้บริการ
///
/// ของจริงอยู่ใน [QrMePage] (qr_me_page.dart) ยังไม่ได้ลบ — เปิดใช้เมื่อไหร่
/// สลับกลับที่ `_pages` ใน layout.dart ได้เลย
class QrComingSoonPage extends StatelessWidget {
  const QrComingSoonPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          const AppBarHeader(title: 'คิวอาร์โค้ด'),
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      shape: BoxShape.circle,
                      boxShadow: const [
                        BoxShadow(
                          color: AppColors.shadow,
                          blurRadius: 20,
                          offset: Offset(0, 8),
                        ),
                      ],
                    ),
                    child: const HugeIcon(
                      icon: HugeIcons.strokeRoundedQrCode,
                      size: 48,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    kQrComingSoonMessage,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.s20.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'ขออภัยในความไม่สะดวก',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.s14.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

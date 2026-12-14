import 'package:ameenx/core/theme/app_colors.dart';
import 'package:ameenx/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';

enum AppSnackBarType { error, success, info, soon }

void showAppSnackBar(
  BuildContext context, {
  required String message,
  AppSnackBarType type = AppSnackBarType.info,
  // ระยะห่างเพิ่มจากขอบล่าง ใช้ตอนมี NumericKeypad ค้างอยู่ล่างจอ กัน snackbar บังปุ่ม
  double extraBottomMargin = 0,
}) {
  final (icon, accent) = switch (type) {
    AppSnackBarType.error => (Icons.error_outline, AppColors.error),
    AppSnackBarType.success => (Icons.check_circle_outline, AppColors.primary),
    AppSnackBarType.info => (Icons.info_outline, AppColors.textSecondary),
    AppSnackBarType.soon => (Icons.access_time, AppColors.textSecondary),
  };

  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: Colors.transparent,
        elevation: 0,
        // ไม่ใส่ margin ซ้าย-ขวา/ล่างแบบ default เพราะเราคุม padding เองผ่าน Material ด้านใน
        margin: EdgeInsets.fromLTRB(16, 0, 16, 24 + extraBottomMargin),
        padding: EdgeInsets.zero,
        duration: const Duration(seconds: 3),
        content: Material(
          color: Colors.white,
          elevation: 8,
          shadowColor: Colors.black.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(16),
          clipBehavior: Clip.antiAlias,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Icon(icon, color: accent, size: 26),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    message,
                    style: AppTextStyles.s16.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
}

void showAppSnackBarSoon(
  BuildContext context, {
  required String message,
  AppSnackBarType type = AppSnackBarType.info,
  // ระยะห่างเพิ่มจากขอบล่าง ใช้ตอนมี NumericKeypad ค้างอยู่ล่างจอ กัน snackbar บังปุ่ม
  double extraBottomMargin = 0,
}) {
  final (icon, accent) = switch (type) {
    AppSnackBarType.error => (Icons.error_outline, AppColors.error),
    AppSnackBarType.success => (Icons.check_circle_outline, AppColors.primary),
    AppSnackBarType.info => (Icons.info_outline, AppColors.textSecondary),
    AppSnackBarType.soon => (Icons.access_time, AppColors.soon),
  };

  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: Colors.transparent,
        elevation: 0,
        // ไม่ใส่ margin ซ้าย-ขวา/ล่างแบบ default เพราะเราคุม padding เองผ่าน Material ด้านใน
        margin: EdgeInsets.fromLTRB(16, 0, 16, 24 + extraBottomMargin),
        padding: EdgeInsets.zero,
        duration: const Duration(seconds: 3),
        content: Material(
          color: AppColors.soon,
          elevation: 8,
          shadowColor: Colors.black.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(16),
          clipBehavior: Clip.antiAlias,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Icon(icon, color: AppColors.white, size: 26),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    message,
                    style: AppTextStyles.s16.copyWith(
                      color: AppColors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
}

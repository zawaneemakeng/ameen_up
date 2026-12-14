import 'package:ameenx/core/theme/app_colors.dart';
import 'package:ameenx/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';

/// Error state ใช้ซ้ำทั้งแอป ไอคอนวงกลม tint แดงอ่อน + ข้อความ + ปุ่ม "ลองใหม่"
/// [padding] ใส่ padding รอบ Column, [dense]/[center] ใช้เมื่อฝังใน card เล็ก
class ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  final EdgeInsetsGeometry? padding;
  final bool center;
  final bool dense;
  final IconData icon;

  const ErrorView({
    super.key,
    required this.message,
    required this.onRetry,
    this.padding,
    this.center = true,
    this.dense = false,
    this.icon = Icons.error_outline_rounded,
  });

  @override
  Widget build(BuildContext context) {
    Widget column = Column(
      mainAxisSize: dense ? MainAxisSize.max : MainAxisSize.min,
      children: [
        Image.asset('assets/image/server-down.png', width: 50, height: 50),
        SizedBox(height: 8),
        Text(
          message,
          textAlign: TextAlign.center,
          style: AppTextStyles.s14.copyWith(
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: 8),
        dense
            ? FilledButton.icon(
                onPressed: onRetry,
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, 52),
                  backgroundColor: Colors.transparent,
                  foregroundColor: AppColors.primary,
                ),
                icon: const Icon(Icons.refresh_rounded, size: 14),
                label: const Text(
                  'ลองใหม่',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              )
            : FilledButton.icon(
                onPressed: onRetry,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.textOnPrimary,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                ),
                icon: const Icon(Icons.refresh_rounded, size: 16),
                label: const Text(
                  'ลองใหม่',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                ),
              ),
      ],
    );

    if (padding != null) {
      column = Padding(padding: padding!, child: column);
    }

    return center ? Center(child: column) : column;
  }
}

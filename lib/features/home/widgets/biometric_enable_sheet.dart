import 'package:ameenx/core/auth/local_auth_service.dart';
import 'package:ameenx/core/di/injection.dart';
import 'package:ameenx/core/router/app_routes.dart';
import 'package:ameenx/core/storage/biometric_prefs.dart';
import 'package:ameenx/core/theme/app_colors.dart';
import 'package:ameenx/widget/splash_loading_view.dart';
import 'package:ameenx/widget/app_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// ถามครั้งเดียวตลอดชีพแอป ผู้เรียกต้องเช็ค hasShownBiometricPrompt() เอง
Future<void> showBiometricEnableSheet(BuildContext context) async {
  await showModalBottomSheet<void>(
    context: context,
    isDismissible: false,
    enableDrag: false,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => const _BiometricEnableSheetContent(),
  );
}

class _BiometricEnableSheetContent extends StatefulWidget {
  const _BiometricEnableSheetContent();

  @override
  State<_BiometricEnableSheetContent> createState() =>
      _BiometricEnableSheetContentState();
}

class _BiometricEnableSheetContentState
    extends State<_BiometricEnableSheetContent> {
  bool _isProcessing = false;

  Future<void> _enable() async {
    setState(() => _isProcessing = true);
    final service = getIt<LocalAuthService>();

    final supported = await service.isDeviceSupported();
    if (!supported) {
      await markBiometricPromptShown();
      if (!mounted) return;
      showAppSnackBar(
        context,
        message: 'อุปกรณ์นี้ไม่รองรับ Face ID/ลายนิ้วมือ',
        type: AppSnackBarType.error,
      );
      if (mounted) Navigator.of(context).pop();
      return;
    }

    // ต้องพิมพ์ PIN ยืนยันก่อนเสมอ ก่อนเปิดใช้งาน biometric
    // context ถูกใช้ต่อหลัง await ข้างบน — หน้าถูกทิ้งไปแล้วได้
    if (!mounted) return;
    final pinVerified = await context.push<bool>(AppRoutes.pinEntry);
    if (!mounted) return;

    await markBiometricPromptShown();

    if (pinVerified != true) {
      // ยกเลิก/PIN ผิด -> ไม่เปิดใช้งาน แต่นับว่า "ถามแล้ว" เหมือนกัน
      setState(() => _isProcessing = false);
      if (mounted) Navigator.of(context).pop();
      return;
    }

    // PIN ถูกต้อง -> เปิดใช้งานได้เลย ไม่ต้องสแกน biometric ยืนยันซ้ำอีกรอบ
    await setBiometricEnabled(true);
    if (!mounted) return;
    showAppSnackBar(
      context,
      message: 'เปิดใช้งานสำเร็จ',
      type: AppSnackBarType.success,
    );

    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _later() async {
    await markBiometricPromptShown();
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 28,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.fingerprint,
                  size: 40,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'เข้าใช้งานด้วย Face ID / ลายนิ้วมือ',
                textAlign: TextAlign.center,
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 17),
              ),
              const SizedBox(height: 8),
              Text(
                'เปิดใช้งานเพื่อเข้าแอปและยืนยันรายการได้เร็วขึ้น '
                'โดยไม่ต้องพิมพ์ PIN ทุกครั้ง',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey[600], fontSize: 14),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _isProcessing ? null : _enable,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: _isProcessing
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: LoadingView(),
                        )
                      : const Text(
                          'เปิดใช้งาน',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    foregroundColor: Theme.of(context).colorScheme.primary,
                    minimumSize: const Size(0, 52),
                  ),
                  onPressed: _isProcessing ? null : _later,
                  child: Text(
                    'ไว้ทีหลัง',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

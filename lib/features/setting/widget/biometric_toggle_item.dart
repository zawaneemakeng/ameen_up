import 'package:ameenx/core/auth/local_auth_service.dart';
import 'package:ameenx/core/di/injection.dart';
import 'package:ameenx/core/router/app_routes.dart';
import 'package:ameenx/core/storage/biometric_pin_cache.dart';
import 'package:ameenx/core/storage/biometric_prefs.dart';
import 'package:ameenx/core/theme/app_colors.dart';
import 'package:ameenx/widget/app_snackbar.dart';
import 'package:ameenx/widget/splash_loading_view.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';

class BiometricToggleItem extends StatefulWidget {
  const BiometricToggleItem({super.key});

  @override
  State<BiometricToggleItem> createState() => _BiometricToggleItemState();
}

class _BiometricToggleItemState extends State<BiometricToggleItem> {
  bool? _isEnabled; // null = ยังโหลดสถานะไม่เสร็จ
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _loadState();
  }

  Future<void> _loadState() async {
    final enabled = await isBiometricEnabled();
    if (mounted) setState(() => _isEnabled = enabled);
  }

  Future<void> _onToggle(bool value) async {
    setState(() => _isProcessing = true);

    if (!value) {
      // ปิดใช้งาน -> ไม่ต้องยืนยันอะไร ปิดได้เลย
      await setBiometricEnabled(false);
      // ต้องล้าง PIN cache ทิ้งด้วยตอนปิด biometric
      await getIt<BiometricPinCache>().clear();
      if (mounted) {
        setState(() {
          _isEnabled = false;
          _isProcessing = false;
        });
      }
      return;
    }

    final service = getIt<LocalAuthService>();
    final supported = await service.isDeviceSupported();
    if (!supported) {
      if (!mounted) return;
      setState(() => _isProcessing = false);
      showAppSnackBar(
        context,
        message: 'อุปกรณ์นี้ไม่รองรับ Face ID/ลายนิ้วมือ',
        type: AppSnackBarType.error,
      );
      return;
    }

    // ต้องยืนยัน PIN ก่อนเปิด biometric เสมอ (ยืนยันตัวตนเจ้าของเครื่อง)
    // context ถูกใช้ต่อหลัง await ข้างบน — หน้าถูกทิ้งไปแล้วได้
    if (!mounted) return;
    final pinVerified = await context.push<bool>(AppRoutes.pinEntry);
    if (!mounted) return;

    if (pinVerified != true) {
      // ยกเลิก/PIN ผิด -> ไม่เปิดใช้งาน กลับไปปิดเหมือนเดิม
      setState(() {
        _isEnabled = false;
        _isProcessing = false;
      });
      return;
    }

    // PIN ถูกต้อง -> เปิดใช้งานได้เลย ไม่ต้องสแกน biometric ยืนยันซ้ำอีกรอบ
    await setBiometricEnabled(true);
    setState(() {
      _isEnabled = true;
      _isProcessing = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          HugeIcon(
            icon: HugeIcons.strokeRoundedFingerPrint,
            color: AppColors.textPrimary,
            size: 22,
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'ลายนิ้วมือ / Face ID',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            ),
          ),
          if (_isProcessing)
            const SizedBox(width: 20, height: 20, child: LoadingView())
          else
            Switch(
              value: _isEnabled ?? false,
              onChanged: _isEnabled == null ? null : _onToggle,
            ),
        ],
      ),
    );
  }
}

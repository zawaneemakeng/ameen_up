import 'dart:async';

import 'package:ameenx/core/theme/app_colors.dart';
import 'package:ameenx/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';

/// นับถอยหลังอายุ OTP — หมดเวลาแล้วเปลี่ยนเป็นปุ่ม "ส่งรหัสใหม่"
///
/// ใช้ร่วมกันทั้ง flow สมัครใหม่และ flow ลืม PIN
///
/// ⚠️ [expiresAt] ต้องเป็น "เวลาที่จะหมดอายุ" ไม่ใช่จำนวนวินาที — หน้าเรียกเก็บค่านี้ไว้ใน
/// State ของตัวเอง (ไม่ใช่ใน bloc state) การนับถอยหลังจะได้ไม่รีเซ็ตทุกครั้งที่ bloc
/// เปลี่ยน state เช่นตอนกรอก OTP ผิดแล้วเด้ง snackbar
///
/// ส่ง [expiresAt] เป็นค่าใหม่เมื่อไหร่ = ขอรหัสใหม่สำเร็จ นาฬิกาจะเริ่มนับใหม่เอง
class OtpResendTimer extends StatefulWidget {
  final DateTime? expiresAt;

  /// true ระหว่างกำลังยิงขอรหัสใหม่ / กำลังตรวจ OTP — กันกดซ้ำ
  final bool busy;

  final VoidCallback onResend;

  const OtpResendTimer({
    super.key,
    required this.expiresAt,
    required this.onResend,
    this.busy = false,
  });

  @override
  State<OtpResendTimer> createState() => _OtpResendTimerState();
}

class _OtpResendTimerState extends State<OtpResendTimer> {
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _restartTicker();
  }

  @override
  void didUpdateWidget(covariant OtpResendTimer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.expiresAt != widget.expiresAt) _restartTicker();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  void _restartTicker() {
    _ticker?.cancel();
    if (widget.expiresAt == null) return;
    // เดินทุก 1 วินาที แล้วหยุดเองเมื่อหมดเวลา (ไม่ปล่อย timer ค้างกินแบต)
    _ticker = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return timer.cancel();
      if (_remaining.inSeconds <= 0) timer.cancel();
      setState(() {});
    });
  }

  Duration get _remaining {
    final expiresAt = widget.expiresAt;
    if (expiresAt == null) return Duration.zero;
    final left = expiresAt.difference(DateTime.now());
    return left.isNegative ? Duration.zero : left;
  }

  String _format(Duration d) {
    final mm = d.inMinutes.toString().padLeft(2, '0');
    final ss = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$mm:$ss';
  }

  @override
  Widget build(BuildContext context) {
    final remaining = _remaining;
    final canResend = remaining.inSeconds <= 0 && !widget.busy;

    if (remaining.inSeconds > 0) {
      return Column(
        children: [
          Text(
            'รหัสจะหมดอายุใน ${_format(remaining)}',
            style: AppTextStyles.s14.copyWith(color: AppColors.textSecondary),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            'ขอรหัสใหม่ได้เมื่อหมดเวลา',
            style: AppTextStyles.s12.copyWith(color: AppColors.textSecondary),
            textAlign: TextAlign.center,
          ),
        ],
      );
    }

    return Column(
      children: [
        Text(
          widget.expiresAt == null ? 'ยังไม่ได้ส่งรหัส' : 'รหัสหมดอายุแล้ว',
          style: AppTextStyles.s14.copyWith(color: AppColors.textSecondary),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 4),
        FilledButton.icon(
          style: FilledButton.styleFrom(
            backgroundColor: Colors.transparent,
            foregroundColor: Theme.of(context).colorScheme.primary,
            minimumSize: const Size(0, 52),
          ),
          // ไม่มี spinner ในปุ่ม — ระหว่างยิง API มี LoadingOverlay คลุมทั้งหน้าอยู่แล้ว
          onPressed: canResend ? widget.onResend : null,
          icon: const Icon(Icons.refresh_rounded, size: 18),
          label: Text(
            'ส่งรหัสใหม่',
            style: AppTextStyles.s14.copyWith(
              fontWeight: FontWeight.w600,
              color: canResend ? AppColors.primary : AppColors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}

import 'dart:async';

import 'package:ameenx/core/theme/app_colors.dart';
import 'package:ameenx/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';

/// แถบเตือน "ทำรายการถี่เกินไป" พร้อมนับถอยหลัง — ใช้ตอนโดน 429 จาก server
///
/// ตั้งใจให้ผู้ใช้ "รออยู่หน้าเดิม" ไม่ใช่เด้งออกไปเริ่มใหม่ เพราะ RATE_LIMIT_* ทุกตัว
/// ฝั่ง server เป็นรายนาที รอสูงสุดแค่ 60 วินาที แต่ถ้าเด้งออกจะเสีย chain token
/// แล้วต้องยืนยันตัวตนใหม่ตั้งแต่ step แรก — ลงโทษหนักเกินเหตุ
///
/// [retryAt] = เวลาที่กดได้อีกครั้ง (null = ไม่ได้ติด limit ไม่ต้องโชว์อะไร)
/// พอครบเวลาจะเรียก [onExpired] ให้หน้าเปิดปุ่มคืน แล้วซ่อนตัวเอง
class RateLimitNotice extends StatefulWidget {
  final DateTime? retryAt;
  final VoidCallback onExpired;

  const RateLimitNotice({
    super.key,
    required this.retryAt,
    required this.onExpired,
  });

  /// helper ให้หน้าเรียกเช็คว่ายังต้องปิดปุ่มอยู่ไหม
  static bool isBlocked(DateTime? retryAt) =>
      retryAt != null && retryAt.isAfter(DateTime.now());

  @override
  State<RateLimitNotice> createState() => _RateLimitNoticeState();
}

class _RateLimitNoticeState extends State<RateLimitNotice> {
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _restart();
  }

  @override
  void didUpdateWidget(covariant RateLimitNotice oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.retryAt != widget.retryAt) _restart();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  void _restart() {
    _ticker?.cancel();
    if (widget.retryAt == null) return;
    _ticker = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return timer.cancel();
      if (_remaining <= Duration.zero) {
        timer.cancel();
        widget.onExpired(); // ให้หน้าเปิดปุ่มคืน
      }
      setState(() {});
    });
  }

  Duration get _remaining {
    final at = widget.retryAt;
    if (at == null) return Duration.zero;
    final left = at.difference(DateTime.now());
    return left.isNegative ? Duration.zero : left;
  }

  @override
  Widget build(BuildContext context) {
    final left = _remaining;
    // ⚠️ เทียบกับ Duration.zero ไม่ใช่ left.inSeconds <= 0 — inSeconds ปัดเศษลง
    // เหลือ 0.9 วินาทีจะได้ 0 แล้วแถบนี้หายไปทั้งที่ปุ่มยังถูกปิดอยู่ (isBlocked ใช้ isAfter)
    if (left <= Duration.zero) return const SizedBox.shrink();

    // ปัดขึ้นให้ตรงกับที่ผู้ใช้รู้สึก — เหลือ 0.4 วินาทีต้องโชว์ 1 ไม่ใช่ 0
    final totalSec = (left.inMilliseconds / 1000).ceil();
    final mm = (totalSec ~/ 60).toString().padLeft(2, '0');
    final ss = (totalSec % 60).toString().padLeft(2, '0');

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.warning.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.warning.withValues(alpha: 0.45)),
      ),
      child: Row(
        children: [
          const Icon(Icons.timer_outlined, size: 20, color: AppColors.warning),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'ทำรายการถี่เกินไป',
                  style: AppTextStyles.s14.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'เพื่อความปลอดภัย กรุณารออีก $mm:$ss แล้วลองใหม่อีกครั้ง',
                  style: AppTextStyles.s12.copyWith(
                    color: AppColors.textSecondary,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:ameenx/core/theme/app_colors.dart';
import 'package:ameenx/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// ช่องกรอก OTP 6 หลัก — ใช้ร่วมกันทั้ง flow สมัครใหม่ (step 5) และ flow ลืม PIN (step E)
///
/// ⚠️ pattern เดิมจาก OtpEntryPage: TextField ตัวเดียวซ่อนไว้เป็นตัวรับ input จริง
/// ส่วนกล่อง 6 กล่องที่เห็นเป็นแค่ตัวโชว์ผล (ไม่ใช่ TextField 6 ตัว — จัดการ focus ยากกว่ามาก)
///
/// auto-submit ให้เองทันทีที่ครบ [length] หลัก ผู้เรียกไม่ต้องมีปุ่มยืนยัน
class OtpCodeInput extends StatefulWidget {
  final int length;
  final bool enabled;
  final bool isError;

  /// เรียกตอนกรอกครบ [length] หลัก — ยิงครั้งเดียวต่อการกรอก 1 รอบ (ดู [controller] เรื่องเคลียร์)
  final ValueChanged<String> onCompleted;

  /// ส่ง controller เข้ามาเองเมื่อผู้เรียกต้องการสั่ง clear() ตอนกรอกผิด ให้พิมพ์ใหม่ได้ทันที
  final OtpCodeInputController? controller;

  const OtpCodeInput({
    super.key,
    required this.onCompleted,
    this.length = 6,
    this.enabled = true,
    this.isError = false,
    this.controller,
  });

  @override
  State<OtpCodeInput> createState() => _OtpCodeInputState();
}

/// handle ให้หน้าที่ใช้งานสั่งเคลียร์ช่องกรอก + ดึงโฟกัสกลับมาได้ (เช่นตอน OTP ผิด)
class OtpCodeInputController {
  VoidCallback? _clear;

  void clear() => _clear?.call();

  void _attach(VoidCallback clear) => _clear = clear;
  void _detach() => _clear = null;
}

class _OtpCodeInputState extends State<OtpCodeInput> {
  final _hiddenController = TextEditingController();
  final _focusNode = FocusNode();
  bool _completed = false; // กันยิง onCompleted ซ้ำตอน setState รอบถัดไป

  @override
  void initState() {
    super.initState();
    widget.controller?._attach(_clear);
    _focusNode.addListener(
      () => setState(() {}),
    ); // ขอบกล่อง active เปลี่ยนตามโฟกัส
    // เด้งคีย์บอร์ดขึ้นทันทีที่เข้าหน้า ไม่ต้องรอผู้ใช้แตะกล่องก่อน
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && widget.enabled) _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    widget.controller?._detach();
    _hiddenController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _clear() {
    if (!mounted) return;
    _hiddenController.clear();
    _completed = false;
    setState(() {});
    _focusNode.requestFocus();
  }

  void _onChanged(String value) {
    setState(() {}); // รีเฟรชกล่องให้ตรงกับตัวเลขที่พิมพ์ล่าสุด

    if (value.length == widget.length && !_completed) {
      _completed = true;
      widget.onCompleted(value);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      // แตะที่ไหนในแถวกล่องก็ได้ ให้โฟกัสไปที่ input ที่ซ่อนอยู่
      onTap: () => _focusNode.requestFocus(),
      behavior: HitTestBehavior.opaque,
      child: Stack(
        alignment: Alignment.center,
        children: [
          _OtpBoxRow(
            value: _hiddenController.text,
            length: widget.length,
            hasFocus: _focusNode.hasFocus,
            isError: widget.isError,
            enabled: widget.enabled,
          ),

          // ⚠️ ซ่อนด้วย Offstage (ไม่วาด แต่ยังรับ focus/คีย์บอร์ด)
          Offstage(
            child: TextField(
              controller: _hiddenController,
              focusNode: _focusNode,
              enabled: widget.enabled,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(widget.length),
              ],
              onChanged: _onChanged,
              showCursor: false,
              decoration: const InputDecoration(
                border: InputBorder.none,
                counterText: '',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// แถวกล่องสี่เหลี่ยม 6 กล่อง — เป็นแค่ตัวโชว์ผล ไม่มี input เอง
class _OtpBoxRow extends StatelessWidget {
  final String value;
  final int length;
  final bool hasFocus;
  final bool isError;
  final bool enabled;

  const _OtpBoxRow({
    required this.value,
    required this.length,
    required this.hasFocus,
    required this.isError,
    required this.enabled,
  });

  @override
  Widget build(BuildContext context) {
    // ตำแหน่งกล่องที่ "กำลังจะพิมพ์ตัวถัดไป" — ใช้ขีดขอบเน้นสีเข้มกว่ากล่องอื่น
    final activeIndex = value.length < length ? value.length : -1;

    return Row(
      children: List.generate(length, (index) {
        final digit = index < value.length ? value[index] : '';
        final isActive = hasFocus && enabled && index == activeIndex;

        final box = AspectRatio(
          // ⚠️ ผูก aspect ratio 1:1 แทน width/height ตายตัว ปรับตามความกว้างจอ
          aspectRatio: 1,
          child: Container(
            decoration: BoxDecoration(
              color: enabled ? Colors.white : Colors.grey[100],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isError
                    ? Colors.red
                    : isActive
                    ? AppColors.primary
                    : Colors.grey[300]!,
                width: isActive || isError ? 2 : 1,
              ),
            ),
            child: Center(
              child: Text(
                digit,
                style: AppTextStyles.s20.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ),
        );

        // เว้นระยะซ้ายทุกกล่อง ยกเว้นกล่องแรก (ไม่ใช้ spaceBetween เพราะเป็น Expanded)
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(left: index == 0 ? 0 : 8),
            child: box,
          ),
        );
      }),
    );
  }
}

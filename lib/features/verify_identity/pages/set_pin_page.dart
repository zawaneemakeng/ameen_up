import 'package:ameenx/core/router/app_routes.dart';
import 'package:ameenx/core/helper/identity_flow_back_guard.dart';
import 'package:ameenx/core/helper/snackbar_bottom_margin.dart';
import 'package:ameenx/core/theme/app_colors.dart';
import 'package:ameenx/core/theme/app_text_styles.dart';
import 'package:ameenx/core/validators/auth_field_validators.dart';
import 'package:ameenx/widget/numeric_keypad.dart';
import 'package:ameenx/widget/pin_dots_indicator.dart';
import 'package:ameenx/widget/app_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class ConfirmPinArgs {
  final String provisionToken;
  final String pin;
  const ConfirmPinArgs({required this.provisionToken, required this.pin});
}

class SetPinPage extends StatefulWidget {
  final String provisionToken;
  const SetPinPage({super.key, required this.provisionToken});

  @override
  State<SetPinPage> createState() => _SetPinPageState();
}

class _SetPinPageState extends State<SetPinPage> {
  String _pin = '';
  bool _hasError = false;

  // ใช้วัดตำแหน่ง NumericKeypad ดัน showAppSnackBar ให้ลอยเหนือ keypad
  final _keypadKey = GlobalKey();

  void _onDigit(String digit) {
    if (_pin.length >= 6) return;
    setState(() {
      _pin += digit;
      _hasError = false;
    });
    if (_pin.length == 6) {
      Future.delayed(const Duration(milliseconds: 150), () {
        if (!mounted) return;

        // ⚠️ กัน PIN เดาง่าย (ต้องตรงกับ _is_weak_pin() ฝั่ง backend)
        if (AuthFieldValidators.isWeakPin(_pin)) {
          showAppSnackBar(
            context,
            message: AuthFieldValidators.weakPinMessage,
            type: AppSnackBarType.error,
            extraBottomMargin: snackBarBottomMargin(context, _keypadKey),
          );
          setState(() {
            _hasError = true;
            _pin = '';
          });
          return;
        }

        context.push(
          AppRoutes.confirmPin,
          extra: {'provisionToken': widget.provisionToken, 'pin': _pin},
        );
      });
    }
  }

  void _onBackspace() {
    if (_pin.isEmpty) return;
    setState(() {
      _pin = _pin.substring(0, _pin.length - 1);
      _hasError = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return IdentityFlowBackGuard(
      child: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              children: [
                const SizedBox(height: 50),
                Icon(Icons.lock_outline, size: 72, color: AppColors.primary),
                const SizedBox(height: 24),
                Text(
                  'ตั้งรหัส PIN',
                  style: AppTextStyles.s20.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'กรุณาตั้งรหัส PIN 6 หลักสำหรับเข้าใช้งานแอป',
                  style: AppTextStyles.s16.copyWith(color: Colors.grey[600]),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 40),
                PinDotsIndicator(length: _pin.length, hasError: _hasError),
                const Spacer(),
                NumericKeypad(
                  key: _keypadKey,
                  onDigit: _onDigit,
                  onBackspace: _onBackspace,
                ),
                const SizedBox(height: 50),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

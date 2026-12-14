import 'package:ameenx/core/error/auth_exceptions.dart';
import 'package:ameenx/core/helper/snackbar_bottom_margin.dart';
import 'package:ameenx/core/router/app_routes.dart';
import 'package:ameenx/core/storage/biometric_pin_cache.dart';
import 'package:ameenx/core/theme/app_colors.dart';
import 'package:ameenx/core/validators/auth_field_validators.dart';
import 'package:ameenx/features/setting/bloc/change_pin_bloc.dart';
import 'package:ameenx/features/verify_identity/domain/repositories/auth_repository.dart';
import 'package:ameenx/widget/app_snackbar.dart';
import 'package:ameenx/widget/loading_overlay.dart';
import 'package:ameenx/widget/numeric_keypad.dart';
import 'package:ameenx/widget/pin_dots_indicator.dart';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';

enum _ChangePinStep { enterOld, enterNew, confirmNew }

class ChangePinPage extends StatelessWidget {
  const ChangePinPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<ChangePinBloc>(),
      child: const _ChangePinView(),
    );
  }
}

class _ChangePinView extends StatefulWidget {
  const _ChangePinView();

  @override
  State<_ChangePinView> createState() => _ChangePinViewState();
}

class _ChangePinViewState extends State<_ChangePinView> {
  _ChangePinStep _step = _ChangePinStep.enterOld;
  String _oldPin = '';
  String _newPin = '';
  String _confirmPin = '';
  bool _hasError = false;

  // true ระหว่างเช็ค PIN เดิม — แยกจาก loading ของ ChangePinBloc (คนละ action)
  bool _isVerifyingOldPin = false;

  // ใช้วัดตำแหน่ง NumericKeypad เพื่อดัน snackbar ให้ลอยเหนือ keypad
  final _keypadKey = GlobalKey();

  String get _currentInput => switch (_step) {
    _ChangePinStep.enterOld => _oldPin,
    _ChangePinStep.enterNew => _newPin,
    _ChangePinStep.confirmNew => _confirmPin,
  };

  (String, String) get _titleSubtitle => switch (_step) {
    _ChangePinStep.enterOld => (
      'ใส่ PIN เดิม',
      'กรอกรหัส PIN 6 หลักปัจจุบันของคุณ',
    ),
    _ChangePinStep.enterNew => (
      'ตั้ง PIN ใหม่',
      'กรอกรหัส PIN 6 หลักใหม่ที่ต้องการใช้',
    ),
    _ChangePinStep.confirmNew => (
      'ยืนยัน PIN ใหม่',
      'กรอกรหัส PIN 6 หลักใหม่อีกครั้ง',
    ),
  };

  void _onDigit(String digit) {
    if (_currentInput.length >= 6) return;
    setState(() {
      switch (_step) {
        case _ChangePinStep.enterOld:
          _oldPin += digit;
        case _ChangePinStep.enterNew:
          _newPin += digit;
        case _ChangePinStep.confirmNew:
          _confirmPin += digit;
      }
      _hasError = false; // พิมพ์ใหม่แล้ว เอาสีแดงเดิมออก
    });

    if (_currentInput.length == 6) {
      // หน่วงนิดหน่อยให้เห็นจุดสุดท้ายติดก่อนค่อยไปขั้นถัดไป (เหมือน set_pin_page.dart)
      Future.delayed(const Duration(milliseconds: 150), _onStepComplete);
    }
  }

  void _onBackspace() {
    setState(() {
      switch (_step) {
        case _ChangePinStep.enterOld:
          if (_oldPin.isNotEmpty) {
            _oldPin = _oldPin.substring(0, _oldPin.length - 1);
          }
        case _ChangePinStep.enterNew:
          if (_newPin.isNotEmpty) {
            _newPin = _newPin.substring(0, _newPin.length - 1);
          }
        case _ChangePinStep.confirmNew:
          if (_confirmPin.isNotEmpty) {
            _confirmPin = _confirmPin.substring(0, _confirmPin.length - 1);
          }
      }
    });
  }

  void _onStepComplete() {
    if (!mounted) return;

    switch (_step) {
      case _ChangePinStep.enterOld:
        // ต้อง verify PIN เดิมกับ backend ตรงนี้เลย ไม่งั้น PIN ผิดจะผ่านไป step ถัดไปได้
        _verifyOldPin();
      case _ChangePinStep.enterNew:
        // กัน PIN เดาง่ายตั้งแต่ step นี้ ไม่ต้องรอ backend เด้งตอนจบ
        if (AuthFieldValidators.isWeakPin(_newPin)) {
          setState(() {
            _hasError = true;
            _newPin = '';
          });
          showAppSnackBar(
            context,
            message: AuthFieldValidators.weakPinMessage,
            type: AppSnackBarType.error,
            extraBottomMargin: snackBarBottomMargin(context, _keypadKey),
          );
          return;
        }
        setState(() => _step = _ChangePinStep.confirmNew);
      case _ChangePinStep.confirmNew:
        if (_confirmPin != _newPin) {
          // เช็ค client-side ก่อนยิง API เลย ไม่ต้องรอ backend บอก
          setState(() {
            _hasError = true;
            _confirmPin = '';
          });
          showAppSnackBar(
            context,
            message: 'PIN ยืนยันไม่ตรงกับ PIN ใหม่ กรุณากรอกใหม่',
            type: AppSnackBarType.error,
            extraBottomMargin: snackBarBottomMargin(context, _keypadKey),
          );
          return;
        }
        context.read<ChangePinBloc>().add(
          ChangePinSubmitted(oldPin: _oldPin, newPin: _newPin),
        );
    }
  }

  /// เช็ค PIN เดิมผ่าน /auth/step-up ทันทีที่ครบ 6 หลัก
  Future<void> _verifyOldPin() async {
    setState(() => _isVerifyingOldPin = true);

    try {
      await getIt<AuthRepository>().stepUp(_oldPin);
      if (!mounted) return;
      setState(() {
        _isVerifyingOldPin = false;
        _step = _ChangePinStep.enterNew;
      });
    } on InvalidPinException catch (e) {
      if (!mounted) return;
      setState(() {
        _isVerifyingOldPin = false;
        _hasError = true;
        _oldPin = '';
      });
      showAppSnackBar(
        context,
        message: e.message,
        type: AppSnackBarType.error,
        extraBottomMargin: snackBarBottomMargin(context, _keypadKey),
      );
    } on AccessTokenInvalidException {
      // access_token ใช้ไม่ได้แล้ว -> ต้องยืนยันตัวตนใหม่ทั้งชุด
      if (!mounted) return;
      context.go(AppRoutes.verifyIdentity);
    } on AppException catch (e) {
      if (!mounted) return;
      setState(() => _isVerifyingOldPin = false);
      showAppSnackBar(
        context,
        message: e.message,
        type: AppSnackBarType.error,
        extraBottomMargin: snackBarBottomMargin(context, _keypadKey),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _isVerifyingOldPin = false);
      showAppSnackBar(
        context,
        message: 'ขออภัย ไม่สามารถใช้งานได้ในขณะนี้',
        type: AppSnackBarType.error,
        extraBottomMargin: snackBarBottomMargin(context, _keypadKey),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final (title, subtitle) = _titleSubtitle;

    return Scaffold(
      appBar: AppBar(title: const Text('')),
      body: BlocConsumer<ChangePinBloc, ChangePinState>(
        listener: (context, state) {
          if (state is ChangePinSuccess) {
            // PIN เปลี่ยนแล้ว cache ของ biometric ต้องตามไปด้วย ไม่งั้น Face ID ยิง PIN เก่า
            getIt<BiometricPinCache>().updateAfterPinChange(_newPin);
            showAppSnackBar(
              context,
              message: 'เปลี่ยน PIN สำเร็จ',
              type: AppSnackBarType.success,
              extraBottomMargin: snackBarBottomMargin(context, _keypadKey),
            );
            Navigator.of(context).pop(true);
            return;
          }

          if (state is ChangePinFailure) {
            showAppSnackBar(
              context,
              message: state.message,
              type: AppSnackBarType.error,
              extraBottomMargin: snackBarBottomMargin(context, _keypadKey),
            );

            if (state.mustReauthenticate) {
              // token ใช้ไม่ได้ หรือ PIN ผิดครบ 5 ครั้งจนถูกล็อก -> ยืนยันตัวตนใหม่ทั้งชุด
              context.go(
                AppRoutes.verifyIdentity,
                extra: {
                  'wasKickedOut': true,
                  'kickedOutReason': state.reauthenticateReason,
                },
              );
              return;
            }

            if (state.isInvalidOldPin) {
              // PIN เดิมผิด -> กลับไปกรอกแค่ "PIN เดิม" ใหม่ (ไม่เสีย PIN ใหม่ที่ตั้งไว้)
              setState(() {
                _hasError = true;
                _oldPin = '';
                _step = _ChangePinStep.enterOld;
              });
            } else {
              // error อื่น -> เริ่มกรอกใหม่ตั้งแต่ PIN เดิม กันสับสนว่าค้าง step ไหน
              setState(() {
                _hasError = true;
                _oldPin = '';
                _newPin = '';
                _confirmPin = '';
                _step = _ChangePinStep.enterOld;
              });
            }
          }
        },
        builder: (context, state) {
          final isLoading = state is ChangePinLoading || _isVerifyingOldPin;

          // LoadingOverlay ทับเต็มจอแบบเดียวกับ PinEntryPage — keypad ยังโชว์แต่กดไม่ได้
          return LoadingOverlay(
            isLoading: isLoading,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    const SizedBox(height: 24),
                    Icon(
                      Icons.lock_reset_outlined,
                      size: 72,
                      color: AppColors.primary,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleLarge,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      subtitle,
                      style: Theme.of(
                        context,
                      ).textTheme.bodyMedium?.copyWith(color: Colors.grey[600]),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 40),
                    PinDotsIndicator(
                      length: _currentInput.length,
                      hasError: _hasError,
                    ),
                    const Spacer(),
                    NumericKeypad(
                      key: _keypadKey,
                      onDigit: _onDigit,
                      onBackspace: _onBackspace,
                      enabled: !isLoading,
                    ),
                    const SizedBox(height: 50),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

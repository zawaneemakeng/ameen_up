// lib/features/auth/presentation/pages/confirm_pin_page.dart
import 'package:ameenx/widget/loading_overlay.dart';
import 'package:ameenx/core/helper/identity_flow_back_guard.dart';
import 'package:ameenx/core/helper/snackbar_bottom_margin.dart';
import 'package:ameenx/core/di/injection.dart';
import 'package:ameenx/core/router/app_routes.dart';
import 'package:ameenx/core/storage/biometric_pin_cache.dart';
import 'package:ameenx/core/theme/app_colors.dart';
import 'package:ameenx/features/verify_identity/bloc/set_pin_bloc/set_pin_bloc.dart';
import 'package:ameenx/widget/numeric_keypad.dart';
import 'package:ameenx/widget/pin_dots_indicator.dart';
import 'package:ameenx/widget/app_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class ConfirmPinPage extends StatefulWidget {
  final String provisionToken;
  final String pin;
  const ConfirmPinPage({
    super.key,
    required this.provisionToken,
    required this.pin,
  });

  @override
  State<ConfirmPinPage> createState() => _ConfirmPinPageState();
}

class _ConfirmPinPageState extends State<ConfirmPinPage>
    with SingleTickerProviderStateMixin {
  String _confirmPin = '';
  bool _hasError = false;
  late final AnimationController _shakeController;
  late final Animation<double> _shakeAnimation;

  // ใช้วัดตำแหน่ง NumericKeypad ดัน showAppSnackBar ให้ลอยเหนือ keypad
  final _keypadKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _shakeAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: -10.0), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -10.0, end: 10.0), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 10.0, end: -10.0), weight: 2),
      TweenSequenceItem(tween: Tween(begin: -10.0, end: 0.0), weight: 1),
    ]).animate(CurvedAnimation(parent: _shakeController, curve: Curves.linear));
  }

  @override
  void dispose() {
    _shakeController.dispose();
    super.dispose();
  }

  void _onDigit(String digit) {
    if (_confirmPin.length >= 6) return;
    setState(() {
      _confirmPin += digit;
      _hasError = false;
    });
    if (_confirmPin.length == 6) _verify();
  }

  void _onBackspace() {
    if (_confirmPin.isEmpty) return;
    setState(() {
      _confirmPin = _confirmPin.substring(0, _confirmPin.length - 1);
      _hasError = false;
    });
  }

  void _verify() {
    if (_confirmPin != widget.pin) {
      HapticFeedback.mediumImpact();
      setState(() => _hasError = true);
      _shakeController.forward(from: 0);
      Future.delayed(const Duration(milliseconds: 500), () {
        if (!mounted) return;
        setState(() {
          _confirmPin = '';
          _hasError = false;
        });
      });
      return;
    }
    context.read<SetPinBloc>().add(
      SetPinSubmitted(pin: widget.pin, provisionToken: widget.provisionToken),
    );
  }

  @override
  Widget build(BuildContext context) {
    return IdentityFlowBackGuard(
      child: BlocConsumer<SetPinBloc, SetPinState>(
        listener: (context, state) {
          if (state is SetPinSuccess) {
            // PIN ชุดใหม่มีผลทันที cache ของ biometric ต้องตามไปด้วย (หรือถูกล้างถ้าไม่ได้เปิดใช้)
            getIt<BiometricPinCache>().updateAfterPinChange(widget.pin);
            context.go(AppRoutes.welcome, extra: {'hasSession': true});
          } else if (state is SetPinFailure) {
            HapticFeedback.mediumImpact();
            showAppSnackBar(
              context,
              message: state.message,
              type: AppSnackBarType.error,
              extraBottomMargin: snackBarBottomMargin(context, _keypadKey),
            );
            setState(() => _confirmPin = '');
            if (state.mustRestartFlow) {
              context.go(AppRoutes.verifyIdentity);
            }
          }
        },
        builder: (context, state) {
          final isLoading = state is SetPinLoading;
          return LoadingOverlay(
            isLoading: isLoading,
            child: Scaffold(
              appBar: AppBar(title: const Text('')),
              body: SafeArea(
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
                        'ยืนยันรหัส PIN',
                        style: Theme.of(context).textTheme.titleLarge,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'กรุณากรอกรหัส PIN อีกครั้งเพื่อยืนยัน',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.grey[600],
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 40),
                      AnimatedBuilder(
                        animation: _shakeAnimation,
                        builder: (context, child) => Transform.translate(
                          offset: Offset(_shakeAnimation.value, 0),
                          child: child,
                        ),
                        child: PinDotsIndicator(
                          length: _confirmPin.length,
                          hasError: _hasError,
                        ),
                      ),
                      const Spacer(),
                      NumericKeypad(
                        key: _keypadKey,
                        onDigit: _onDigit,
                        onBackspace: _onBackspace,
                        enabled: !isLoading,
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

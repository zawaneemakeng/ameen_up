import 'package:ameenx/core/auth/local_auth_service.dart';
import 'package:ameenx/core/helper/snackbar_bottom_margin.dart';
import 'package:ameenx/core/router/app_routes.dart';
import 'package:ameenx/core/storage/biometric_pin_cache.dart';
import 'package:ameenx/core/storage/biometric_prefs.dart';
import 'package:ameenx/core/theme/app_colors.dart';
import 'package:ameenx/core/theme/app_text_styles.dart';
import 'package:ameenx/widget/app_snackbar.dart';
import 'package:ameenx/widget/context_ext.dart';
import 'package:ameenx/widget/loading_overlay.dart';
import 'package:ameenx/widget/logo_watermark.dart';
import 'package:ameenx/widget/numeric_keypad.dart';
import 'package:ameenx/widget/pin_dots_indicator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../core/di/injection.dart';
import '../../verify_identity/bloc/step_up_bloc/step_up_bloc.dart';

class PinEntryPage extends StatelessWidget {
  /// true = มีปุ่มปิด (X) ให้ยกเลิกได้ — ใช้ตอนยืนยันรายการโอน/ชำระ (pop(false))
  /// false (ค่าเดิม) = บังคับใส่ PIN ให้ผ่าน ห้ามย้อนกลับ ใช้กับ step-up ตอนเข้าแอป/เมนู
  final bool cancellable;

  /// ข้อความหัวข้อ — ไม่ส่งมาใช้ 'กรอกPIN'
  final String? title;

  /// บรรทัดรองใต้หัวข้อ เช่น "เพื่อยืนยันการโอน ฿1,500.00" — null = ไม่แสดง
  final String? subtitle;

  const PinEntryPage({
    super.key,
    this.cancellable = false,
    this.title,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<StepUpBloc>(),
      child: _PinEntryView(
        cancellable: cancellable,
        title: title,
        subtitle: subtitle,
      ),
    );
  }
}

class _PinEntryView extends StatefulWidget {
  final bool cancellable;
  final String? title;
  final String? subtitle;

  const _PinEntryView({required this.cancellable, this.title, this.subtitle});

  @override
  State<_PinEntryView> createState() => _PinEntryViewState();
}

class _PinEntryViewState extends State<_PinEntryView> {
  String _pin = '';
  bool _hasError = false;
  bool _isAuthenticatingBiometric = false;

  IconData? _biometricIcon;

  String? _pendingPin;

  // ใช้วัดตำแหน่ง NumericKeypad เพื่อดัน showAppSnackBar ให้ลอยเหนือ keypad พอดี
  final _keypadKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _initBiometric();
  }

  Future<void> _initBiometric() async {
    final enabled = await isBiometricEnabled();
    if (!enabled || !mounted) return;

    final cachedPin = await getIt<BiometricPinCache>().read();
    if (!mounted || cachedPin == null || cachedPin.isEmpty) return;

    final iconType = await getIt<LocalAuthService>()
        .getAvailableBiometricIcon();
    if (!mounted) return;

    setState(() {
      _biometricIcon = switch (iconType) {
        BiometricIconType.faceId => Icons.face,
        BiometricIconType.fingerprint => Icons.fingerprint,
        BiometricIconType.generic => Icons.fingerprint,
      };
    });

    _authenticateWithBiometric();
  }

  Future<void> _authenticateWithBiometric() async {
    if (_isAuthenticatingBiometric) return; // กันกดซ้ำ/เด้งซ้อนกัน

    setState(() => _isAuthenticatingBiometric = true);
    final result = await getIt<LocalAuthService>().authenticate(
      reason: 'ยืนยันตัวตนเพื่อเข้าใช้งาน',
    );
    if (!mounted) return;
    setState(() => _isAuthenticatingBiometric = false);

    if (result != BiometricAuthResult.success) return;

    final cachedPin = await getIt<BiometricPinCache>().read();
    if (!mounted || cachedPin == null || cachedPin.isEmpty) return;

    _submitPin(cachedPin);
  }

  void _submitPin(String pin) {
    _pendingPin = pin;
    context.read<StepUpBloc>().add(StepUpSubmitted(pin));
  }

  void _onDigit(String digit) {
    if (_pin.length >= 6) return;

    setState(() {
      _pin += digit;
      _hasError = false;
    });

    if (_pin.length == 6) {
      final submittedPin = _pin;

      Future.delayed(const Duration(milliseconds: 150), () {
        if (!mounted) return;

        _submitPin(submittedPin);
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
    // บังคับใส่ PIN ให้ผ่าน ห้ามย้อนกลับออกจากหน้านี้ — canPop: false ตรงๆ ไม่มี dialog ถาม
    return PopScope(
      canPop: widget.cancellable,
      child: BlocConsumer<StepUpBloc, StepUpState>(
        listener: (context, state) {
          if (state is StepUpSuccess) {
            final pin = _pendingPin;
            if (pin != null) {
              getIt<BiometricPinCache>().save(pin);
            }
            context.pop(true);
            return;
          }

          if (state is StepUpFailure) {
            // ⚠️ โชว์ snackbar เฉพาะตอนที่ผู้ใช้ยังอยู่หน้านี้ต่อ (เช่น PIN ผิด)
            // เคส mustReauthenticate เรากำลังพาเขาออกจากหน้านี้อยู่แล้ว snackbar
            // จะลอยข้ามไปค้างบนหน้าปลายทาง (ScaffoldMessenger ไม่ตายตามการ navigate)
            // ผู้ใช้เลยเห็น "เซสชันหมดอายุ..." โผล่บนหน้า welcome แบบไม่มีที่มา
            if (!state.mustReauthenticate) {
              showAppSnackBar(
                context,
                message: state.message,
                type: AppSnackBarType.error,
                extraBottomMargin: snackBarBottomMargin(context, _keypadKey),
              );
            }

            getIt<BiometricPinCache>().clear();

            setState(() {
              _hasError = true;
              _pin = '';
              // cache เพิ่งถูกล้างไป ปุ่ม biometric จะกดแล้วสแกนผ่านแต่ไม่เกิดอะไรขึ้น
              // (ไม่มี PIN ให้ยิงต่อ) — ซ่อนไปเลยจนกว่าจะพิมพ์ PIN ผ่านแล้ว cache ใหม่
              _biometricIcon = null;
            });

            if (state.mustReauthenticate) {
              context.go(
                AppRoutes.verifyIdentity,
                extra: {
                  'wasKickedOut': true,
                  // ใช้ reason จาก state ตรงๆ ให้ dialog ปลายทางโชว์ข้อความถูกต้องตามสาเหตุจริง
                  'kickedOutReason': state.reauthenticateReason,
                },
              );
            }
          }
        },
        builder: (context, state) {
          final isLoading =
              state is StepUpLoading || _isAuthenticatingBiometric;

          return LoadingOverlay(
            isLoading: isLoading,
            child: Scaffold(
              resizeToAvoidBottomInset: false,
              body: Stack(
                children: [
                  _buildBackground(context),

                  // bottom: false — แผ่นคีย์แพดต้องยาวลงไปถึงขอบล่างจอ เว้น inset เอง
                  SafeArea(
                    bottom: false,
                    child: Column(
                      children: [
                        Expanded(
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.symmetric(horizontal: 24),
                            child: Column(
                              children: [
                                const SizedBox(height: 80),

                                Text(
                                  widget.title ?? 'กรอกPIN',
                                  style: AppTextStyles.s20.copyWith(
                                    color: AppColors.textPrimary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),

                                if (widget.subtitle != null) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    widget.subtitle!,
                                    style: AppTextStyles.s14.copyWith(
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],

                                const SizedBox(height: 42),

                                PinDotsIndicator(
                                  length: _pin.length,
                                  hasError: _hasError,
                                ),

                                const SizedBox(height: 44),

                                FilledButton(
                                  style: FilledButton.styleFrom(
                                    backgroundColor: Colors.transparent,
                                    foregroundColor: Theme.of(
                                      context,
                                    ).colorScheme.primary,
                                    minimumSize: const Size(0, 52),
                                  ),
                                  onPressed: isLoading
                                      ? null
                                      : () => context.push(
                                          AppRoutes.forgotPinIdCard,
                                        ),
                                  child: Text(
                                    'ลืม PIN',
                                    style: AppTextStyles.s16.copyWith(
                                      color: isLoading
                                          ? AppColors.primary.withValues(
                                              alpha: 0.4,
                                            )
                                          : AppColors.primary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),

                                const SizedBox(height: 20),
                              ],
                            ),
                          ),
                        ),

                        // แผ่นขาวมุมโค้งรองคีย์แพด แยกโซนกดออกจากส่วนหัว
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.only(
                            top: 20,
                            bottom: 40 + MediaQuery.paddingOf(context).bottom,
                          ),
                          decoration: const BoxDecoration(
                            color: AppColors.white,
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(28),
                            ),
                          ),
                          child: NumericKeypad(
                            key: _keypadKey,
                            onDigit: _onDigit,
                            onBackspace: _onBackspace,
                            enabled: !isLoading,
                            biometricIcon: _biometricIcon,
                            onBiometricTap: _biometricIcon == null
                                ? null
                                : _authenticateWithBiometric,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // วางท้ายสุดของ Stack ให้อยู่ชั้นบน ไม่งั้นเนื้อหาเต็มจอจะกินการแตะ
                  if (widget.cancellable)
                    SafeArea(
                      child: Align(
                        alignment: Alignment.topRight,
                        child: IconButton(
                          icon: const Icon(Icons.close, size: 28),
                          onPressed: isLoading
                              ? null
                              : () => context.pop(false),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildBackground(BuildContext context) {
    return Positioned.fill(
      child: ClipRect(
        child: Stack(
          children: [
            Container(color: const Color(0xFFF4F4F4)),
            Positioned(
              top: -context.screenWidth * 0.06,
              right: -context.screenWidth * 0.32,
              child: LogoWatermark(
                size: context.screenWidth * 1.15,
                animate: false,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

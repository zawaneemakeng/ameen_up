import 'package:ameenx/widget/loading_overlay.dart';
import 'package:ameenx/core/di/injection.dart';
import 'package:ameenx/core/helper/forgot_pin_flow_back_guard.dart';
import 'package:ameenx/core/router/app_routes.dart';
import 'package:ameenx/features/forget_pin/bloc/forgot_pin_otp_bloc/forgot_pin_otp_bloc.dart';
import 'package:ameenx/widget/app_action_sheet.dart';
import 'package:ameenx/widget/app_snackbar.dart';
import 'package:ameenx/widget/otp_code_input.dart';
import 'package:ameenx/widget/otp_resend_timer.dart';
import 'package:ameenx/widget/step_progress_indicator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// step D+E ของ flow ลืม PIN — เพิ่มเข้ามา (2026-08-28)
/// เดิม step C (ถ่ายรูปบัตร) ออก provision_token ให้ไปตั้ง PIN ได้เลย ตอนนี้ต้องผ่านหน้านี้ก่อน
class ForgotPinOtpPage extends StatelessWidget {
  const ForgotPinOtpPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      // ยิงขอ OTP ทันทีที่สร้าง bloc — เข้าหน้านี้ = ส่ง SMS 1 ครั้งเสมอ
      create: (_) =>
          getIt<ForgotPinOtpBloc>()..add(const ForgotPinOtpRequested()),
      child: const _ForgotPinOtpView(),
    );
  }
}

const int _kOtpLength = 6;

class _ForgotPinOtpView extends StatefulWidget {
  const _ForgotPinOtpView();

  @override
  State<_ForgotPinOtpView> createState() => _ForgotPinOtpViewState();
}

class _ForgotPinOtpViewState extends State<_ForgotPinOtpView> {
  final _inputController = OtpCodeInputController();

  /// ⚠️ เก็บเวลาหมดอายุไว้ใน State ของหน้า ไม่ใช่ใน bloc state — เหตุผลเดียวกับ OtpEntryPage
  DateTime? _expiresAt;
  String _phoneMasked = '';

  /// ล้มเหลวจนต้องเริ่มใหม่ — ใช้ bottom sheet ตัวกลาง showAppActionSheet ตัวเดียวกับ
  /// หน้าอื่นทั้งแอป (ของเดิมเป็น AlertDialog ของ Material หน้าตาหลุดจากแอปทั้งชุด)
  void _showRestartDialog(BuildContext context, String message) {
    showAppActionSheet(
      context,
      icon: Icons.error_outline,
      title: 'ยืนยันตัวตนไม่สำเร็จ',
      message: message,
      confirmLabel: 'ตกลง',
      // แตะข้างนอก/ลากลงปิดไม่ได้ ต้องกดตกลงเพื่อกลับไปเริ่มใหม่เท่านั้น
      dismissible: false,
    ).then((_) {
      if (!context.mounted) return;
      context.go(AppRoutes.forgotPinIdCard); // กลับ step A ใหม่ทั้งหมด
    });
  }

  @override
  Widget build(BuildContext context) {
    return ForgetPinFlowBackGuard(
      child: BlocConsumer<ForgotPinOtpBloc, ForgotPinOtpState>(
        listener: (context, state) {
          if (state is ForgotPinOtpReady) {
            setState(() {
              _phoneMasked = state.phoneMasked;
              _expiresAt = DateTime.now().add(
                Duration(seconds: state.expiresIn),
              );
            });
            _inputController.clear(); // ขอรหัสใหม่ = ล้างที่พิมพ์ค้างไว้
            showAppSnackBar(
              context,
              message: 'ส่งรหัส OTP ไปที่ ${state.phoneMasked} แล้ว',
              type: AppSnackBarType.success,
            );
          } else if (state is ForgotPinOtpSuccess) {
            context.go(
              AppRoutes.setPin,
              extra: {'provisionToken': state.provisionToken},
            );
          } else if (state is ForgotPinOtpExpired) {
            // หมดอายุ -> ให้ปุ่ม "ส่งรหัสใหม่" ขึ้นทันที ไม่ต้องรอนับต่อ
            setState(() => _expiresAt = DateTime.now());
            showAppSnackBar(
              context,
              message: state.message,
              type: AppSnackBarType.error,
            );
            _inputController.clear();
          } else if (state is ForgotPinOtpSendFailure) {
            // ติด rate limit -> ต้องรอครบก่อนถึงกดส่งใหม่ได้ (ไม่งั้นกดแล้วติดซ้ำวนไป)
            // ที่เหลือ (gateway ล่ม/เน็ตหลุด) ให้กดส่งใหม่ได้ทันที
            setState(
              () => _expiresAt = DateTime.now().add(
                state.retryAfter ?? Duration.zero,
              ),
            );
            showAppSnackBar(
              context,
              message: state.message,
              type: AppSnackBarType.error,
            );
          } else if (state is ForgotPinOtpFailure) {
            if (state.retryAfter != null) {
              // ตรวจ OTP ถี่เกิน limit — กันไม่ให้กรอกซ้ำทันที ให้รอครบก่อน
              setState(
                () => _expiresAt = DateTime.now().add(state.retryAfter!),
              );
            }
            if (state.mustRestartFlow) {
              _showRestartDialog(context, state.message);
            } else {
              showAppSnackBar(
                context,
                message: state.message,
                type: AppSnackBarType.error,
              );
              _inputController.clear();
            }
          }
        },
        builder: (context, state) {
          final isSending = state is ForgotPinOtpSending;
          final isVerifying = state is ForgotPinOtpLoading;
          final busy = isSending || isVerifying;

          return LoadingOverlay(
            isLoading: busy,
            child: Scaffold(
              appBar: AppBar(title: const Text('ลืม PIN')),
              body: SafeArea(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 10),
                      StepProgressIndicator(
                        steps: [
                          StepItem(status: StepStatus.completed),
                          StepItem(status: StepStatus.completed),
                          StepItem(status: StepStatus.completed),
                          StepItem(status: StepStatus.inProgress),
                        ],
                        currentStepLabel: 'ยืนยัน OTP',
                        compact: true,
                      ),
                      const SizedBox(height: 40),

                      Text(
                        'ยืนยัน OTP',
                        style: Theme.of(context).textTheme.titleLarge,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),

                      Text(
                        _phoneMasked.isEmpty
                            ? 'กรุณากรอกรหัส OTP ที่ส่งไปยังเบอร์โทรศัพท์ที่ท่านลงทะเบียนไว้'
                            : 'กรุณากรอกรหัส OTP ที่ส่งไปยังเบอร์ $_phoneMasked',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.grey[600],
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 40),

                      OtpCodeInput(
                        controller: _inputController,
                        length: _kOtpLength,
                        enabled: !busy,
                        isError:
                            state is ForgotPinOtpFailure ||
                            state is ForgotPinOtpExpired,
                        onCompleted: (otp) => context
                            .read<ForgotPinOtpBloc>()
                            .add(ForgotPinOtpSubmitted(otp)),
                      ),
                      const SizedBox(height: 28),

                      OtpResendTimer(
                        expiresAt: _expiresAt,
                        busy: isSending,
                        onResend: () => context.read<ForgotPinOtpBloc>().add(
                          const ForgotPinOtpRequested(),
                        ),
                      ),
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

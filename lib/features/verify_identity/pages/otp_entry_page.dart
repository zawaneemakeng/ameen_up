import 'package:ameenx/widget/loading_overlay.dart';
import 'package:ameenx/core/di/injection.dart';
import 'package:ameenx/core/helper/session_expired_helper.dart';
import 'package:ameenx/core/router/app_routes.dart';
import 'package:ameenx/core/helper/identity_flow_back_guard.dart';
import 'package:ameenx/features/verify_identity/bloc/otp_entry_bloc/otp_entry_bloc.dart';
import 'package:ameenx/widget/app_snackbar.dart';
import 'package:ameenx/widget/otp_code_input.dart';
import 'package:ameenx/widget/otp_resend_timer.dart';
import 'package:ameenx/widget/step_progress_indicator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class OtpEntryPage extends StatelessWidget {
  const OtpEntryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      // ยิงขอ OTP ทันทีที่สร้าง bloc — เข้าหน้านี้ = ส่ง SMS 1 ครั้งเสมอ
      create: (_) => getIt<OtpEntryBloc>()..add(const OtpRequested()),
      child: const _OtpEntryView(),
    );
  }
}

const int _kOtpLength = 6;

class _OtpEntryView extends StatefulWidget {
  const _OtpEntryView();

  @override
  State<_OtpEntryView> createState() => _OtpEntryViewState();
}

class _OtpEntryViewState extends State<_OtpEntryView> {
  final _inputController = OtpCodeInputController();

  /// ⚠️ เก็บเวลาหมดอายุไว้ใน State ของหน้า ไม่ใช่ใน bloc state — bloc เปลี่ยน state
  /// ตลอดเวลาระหว่างกรอก (Loading/Failure) ถ้าผูกนาฬิกากับ state นาฬิกาจะรีเซ็ตมั่ว
  DateTime? _expiresAt;
  String _phoneMasked = '';

  void _onCompleted(BuildContext context, String otp) {
    context.read<OtpEntryBloc>().add(OtpSubmitted(otp));
  }

  @override
  Widget build(BuildContext context) {
    return IdentityFlowBackGuard(
      child: BlocConsumer<OtpEntryBloc, OtpEntryState>(
        listener: (context, state) {
          if (state is OtpEntryReady) {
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
          } else if (state is OtpEntrySuccess) {
            context.go(
              AppRoutes.setPin,
              extra: {'provisionToken': state.provisionToken},
            );
          } else if (state is OtpEntryExpired) {
            // หมดอายุ -> ปล่อยให้นาฬิกาโชว์ปุ่ม "ส่งรหัสใหม่" ทันที (ไม่ต้องรอนับต่อ)
            setState(() => _expiresAt = DateTime.now());
            showAppSnackBar(
              context,
              message: state.message,
              type: AppSnackBarType.error,
            );
            _inputController.clear();
          } else if (state is OtpEntrySendFailure) {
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
          } else if (state is OtpEntryFailure) {
            if (state.retryAfter != null) {
              // ตรวจ OTP ถี่เกิน limit — กันไม่ให้กรอกซ้ำทันที ให้รอครบก่อน
              setState(
                () => _expiresAt = DateTime.now().add(state.retryAfter!),
              );
            }
            if (state.mustRestartFlow) {
              showSessionExpiredDialog(context, state.message);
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
          final isSending = state is OtpEntrySending;
          final isVerifying = state is OtpEntryLoading;
          final busy = isSending || isVerifying;

          return LoadingOverlay(
            isLoading: busy,
            child: Scaffold(
              appBar: AppBar(title: const Text('ยืนยันตัวตน')),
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
                          StepItem(status: StepStatus.pending),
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
                            ? 'กรุณากรอกรหัส OTP ที่ส่งไปยังเบอร์โทรศัพท์ของท่าน'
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
                            state is OtpEntryFailure ||
                            state is OtpEntryExpired,
                        onCompleted: (otp) => _onCompleted(context, otp),
                      ),
                      const SizedBox(height: 28),

                      OtpResendTimer(
                        expiresAt: _expiresAt,
                        busy: isSending,
                        onResend: () => context.read<OtpEntryBloc>().add(
                          const OtpRequested(),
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

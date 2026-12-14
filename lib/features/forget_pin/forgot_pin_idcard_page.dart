import 'package:ameenx/widget/rate_limit_notice.dart';
import 'package:ameenx/widget/loading_overlay.dart';
import 'package:ameenx/core/helper/id_card_formatter.dart';
import 'package:ameenx/core/helper/forgot_pin_flow_back_guard.dart';
import 'package:ameenx/core/router/app_routes.dart';
import 'package:ameenx/core/theme/app_colors.dart';
import 'package:ameenx/core/theme/app_text_styles.dart';
import 'package:ameenx/features/forget_pin/bloc/forgot_pin_idcard_bloc/forgot_pin_idcard_bloc.dart';
import 'package:ameenx/widget/app_snackbar.dart';
import 'package:ameenx/widget/step_progress_indicator.dart';
import 'package:auto_hide_keyboard/auto_hide_keyboard.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';

class ForgotPinIdCardPage extends StatelessWidget {
  const ForgotPinIdCardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<ForgotPinIdCardBloc>(),
      child: const _ForgotPinIdCardView(),
    );
  }
}

class _ForgotPinIdCardView extends StatefulWidget {
  const _ForgotPinIdCardView();

  @override
  State<_ForgotPinIdCardView> createState() => _ForgotPinIdCardViewState();
}

class _ForgotPinIdCardViewState extends State<_ForgotPinIdCardView> {
  /// เวลาที่กดปุ่มได้อีกครั้งหลังโดน rate limit (null = ไม่ได้ติด)
  /// เก็บใน State ของหน้า ไม่ใช่ bloc state เพื่อไม่ให้นาฬิการีเซ็ตทุกครั้งที่ bloc เปลี่ยน state
  DateTime? _retryAt;

  bool get _rateLimited => RateLimitNotice.isBlocked(_retryAt);
  final _formKey = GlobalKey<FormState>();
  final _idCardController = TextEditingController();

  /// true = กรอกครบ 13 หลักแล้ว ใช้เปิด/ปิดปุ่ม "ถัดไป" (ยังไม่ครบ = ปุ่มเทา กดไม่ได้)
  bool _idCardComplete = false;

  @override
  void initState() {
    super.initState();
    _idCardController.addListener(_onIdCardChanged);
  }

  void _onIdCardChanged() {
    final complete =
        _idCardController.text.replaceAll(RegExp(r'\D'), '').length == 13;
    if (complete == _idCardComplete) return;
    setState(() => _idCardComplete = complete);
  }

  @override
  void dispose() {
    _idCardController.removeListener(_onIdCardChanged);
    _idCardController.dispose();
    super.dispose();
  }

  String? _validateIdCard(String? value) {
    final digitsOnly = (value ?? '').replaceAll(RegExp(r'\D'), '');
    if (digitsOnly.isEmpty) return 'กรุณากรอกเลขบัตรประชาชน';
    if (digitsOnly.length != 13) return 'เลขบัตรประชาชนต้องมี 13 หลัก';
    return null;
  }

  void _submit(BuildContext context) {
    if (!_formKey.currentState!.validate()) return;
    final digitsOnly = _idCardController.text.replaceAll(RegExp(r'\D'), '');
    context.read<ForgotPinIdCardBloc>().add(
      ForgotPinIdCardSubmitted(digitsOnly),
    );
  }

  @override
  Widget build(BuildContext context) {
    // ห่อ BlocConsumer ทั้ง Scaffold เพราะ isLoading ต้องใช้ทั้งใน body และ bottomNavigationBar
    return ForgetPinFlowBackGuard(
      child: BlocConsumer<ForgotPinIdCardBloc, ForgotPinIdCardState>(
        listener: (context, state) {
          if (state is ForgotPinIdCardSuccess) {
            context.push(AppRoutes.forgotPinMemberId);
          } else if (state is ForgotPinIdCardFailure) {
            if (state.retryAfter != null) {
              // ติด rate limit -> ปิดปุ่มไว้ แล้วให้ RateLimitNotice นับถอยหลังบนหน้าเดิม
              setState(() => _retryAt = DateTime.now().add(state.retryAfter!));
            }
            showAppSnackBar(
              context,
              message: state.message,
              type: AppSnackBarType.error,
            );
          }
        },
        builder: (context, state) {
          final isLoading = state is ForgotPinIdCardLoading;
          final canSubmit = !isLoading && !_rateLimited && _idCardComplete;

          return LoadingOverlay(
            isLoading: isLoading,
            child: Scaffold(
              appBar: AppBar(title: const Text('ลืมรหัส PIN')),
              body: SafeArea(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        StepProgressIndicator(
                          steps: [
                            StepItem(status: StepStatus.inProgress),
                            StepItem(status: StepStatus.pending),
                            StepItem(status: StepStatus.pending),
                          ],
                          currentStepLabel: 'เลขบัตรประชาชน',
                          compact: true,
                        ),
                        const SizedBox(height: 32),
                        Text(
                          'ยืนยันตัวตนเพื่อรีเซ็ต PIN',
                          style: AppTextStyles.s16.copyWith(
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'กรุณากรอกเลขบัตรประชาชนของท่าน',
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(color: Colors.grey[600]),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 32),
                        AutoHideKeyboard(
                          child: TextFormField(
                            controller: _idCardController,
                            keyboardType: TextInputType.number,
                            textAlign: TextAlign.center,

                            inputFormatters: [
                              FilteringTextInputFormatter.allow(
                                RegExp(r'[\d-]'),
                              ),
                              IdCardInputFormatter(),
                            ],
                            decoration: InputDecoration(
                              hintText: 'x-xxxx-xxxxx-xx-x',
                              filled: true,
                              fillColor: Colors.white,
                              counterText: '',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: BorderSide.none,
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: BorderSide.none,
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: BorderSide(
                                  color: AppColors.primary,
                                  width: 1.5,
                                ),
                              ),
                              errorBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: BorderSide(
                                  color: AppColors.error,
                                  width: 0.5,
                                ),
                              ),
                              focusedErrorBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: BorderSide(
                                  color: AppColors.error,
                                  width: 1,
                                ),
                              ),
                            ),
                            maxLength: 17,
                            validator: _validateIdCard,
                            enabled: !isLoading,
                            autovalidateMode:
                                AutovalidateMode.onUserInteraction,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              bottomNavigationBar: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 24,
                    horizontal: 24,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // โดน 429 -> โชว์นาฬิกาถอยหลังคาไว้ตรงนี้ ผู้ใช้รออยู่หน้าเดิมได้เลย ไม่ต้องเริ่มใหม่
                      RateLimitNotice(
                        retryAt: _retryAt,
                        onExpired: () => setState(() => _retryAt = null),
                      ),
                      if (_rateLimited) const SizedBox(height: 12),
                      FilledButton(
                        onPressed: canSubmit ? () => _submit(context) : null,
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(52),
                          backgroundColor: AppColors.primary,
                          // ปุ่มตอนกดไม่ได้ต้องเป็นสีเทา ไม่ใช่เขียวอ่อนตาม default ของ Material
                          disabledBackgroundColor: Colors.grey[400],
                          disabledForegroundColor: Colors.white,
                        ),
                        child: Text(
                          'ถัดไป',
                          style: AppTextStyles.s16.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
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

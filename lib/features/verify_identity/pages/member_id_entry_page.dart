import 'package:ameenx/widget/rate_limit_notice.dart';
import 'package:ameenx/widget/loading_overlay.dart';
import 'package:ameenx/core/di/injection.dart';
import 'package:ameenx/core/helper/member_id_formatter.dart';
import 'package:ameenx/core/helper/session_expired_helper.dart';
import 'package:ameenx/core/router/app_routes.dart';
import 'package:ameenx/core/helper/identity_flow_back_guard.dart';
import 'package:ameenx/core/theme/app_colors.dart';
import 'package:ameenx/core/theme/app_text_styles.dart';
import 'package:ameenx/features/verify_identity/bloc/member_id_entry_bloc/member_id_entry_bloc.dart';
import 'package:ameenx/widget/app_snackbar.dart';
import 'package:ameenx/widget/step_progress_indicator.dart';
import 'package:auto_hide_keyboard/auto_hide_keyboard.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class MemberIdEntryPage extends StatelessWidget {
  const MemberIdEntryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<MemberIdEntryBloc>(),
      child: const _MemberIdEntryView(),
    );
  }
}

class _MemberIdEntryView extends StatefulWidget {
  const _MemberIdEntryView();

  @override
  State<_MemberIdEntryView> createState() => _MemberIdEntryViewState();
}

class _MemberIdEntryViewState extends State<_MemberIdEntryView> {
  /// เวลาที่กดปุ่มได้อีกครั้งหลังโดน rate limit (null = ไม่ได้ติด)
  /// เก็บใน State ของหน้า ไม่ใช่ bloc state เพื่อไม่ให้นาฬิการีเซ็ตทุกครั้งที่ bloc เปลี่ยน state
  DateTime? _retryAt;

  bool get _rateLimited => RateLimitNotice.isBlocked(_retryAt);
  final _formKey = GlobalKey<FormState>();
  final _memIdController = TextEditingController();

  /// true = กรอกครบ 10 หลักแล้ว ใช้เปิด/ปิดปุ่ม "ถัดไป" (ยังไม่ครบ = ปุ่มเทา กดไม่ได้)
  bool _memIdComplete = false;

  @override
  void initState() {
    super.initState();
    _memIdController.addListener(_onMemIdChanged);
  }

  void _onMemIdChanged() {
    final complete =
        stripMemberIdDashes(_memIdController.text).length ==
        memberIdDigitLength;
    if (complete == _memIdComplete) return;
    setState(() => _memIdComplete = complete);
  }

  @override
  void dispose() {
    _memIdController.removeListener(_onMemIdChanged);
    _memIdController.dispose();
    super.dispose();
  }

  String? _validateMemId(String? value) {
    // ตัดขีดออกก่อนเช็คความยาว เพราะ value ที่แสดงจะมีขีดปนอยู่ เช่น 001-01-00001
    final digitsOnly = stripMemberIdDashes(value ?? '');
    if (digitsOnly.isEmpty) return 'กรุณากรอกเลขที่สมาชิก';
    if (digitsOnly.length != memberIdDigitLength) {
      return 'เลขที่สมาชิกต้องเป็นตัวเลข $memberIdDigitLength หลัก';
    }
    // กันเหนียว: ปกติ MemberIdFormatter บังคับช่วงกลางเป็น 01 ให้แล้ว
    if (!hasValidMemberIdMiddle(digitsOnly)) {
      return 'เลขที่สมาชิกต้องอยู่ในรูปแบบ xxx-$memberIdMiddleSegment-xxxxx';
    }
    return null;
  }

  void _submit(BuildContext context) {
    if (!_formKey.currentState!.validate()) return;
    // ส่งเฉพาะตัวเลขดิบ ไม่รวมขีด ไปให้ bloc
    final rawMemId = stripMemberIdDashes(_memIdController.text);
    context.read<MemberIdEntryBloc>().add(MemberIdSubmitted(rawMemId));
  }

  @override
  Widget build(BuildContext context) {
    return IdentityFlowBackGuard(
      child: BlocConsumer<MemberIdEntryBloc, MemberIdEntryState>(
        listener: (context, state) {
          if (state is MemberIdEntrySuccess) {
            context.push(AppRoutes.birthPhoneEntry);
          } else if (state is MemberIdEntryFailure) {
            if (state.retryAfter != null) {
              // ติด rate limit -> ปิดปุ่มไว้ แล้วให้ RateLimitNotice นับถอยหลังบนหน้าเดิม
              setState(() => _retryAt = DateTime.now().add(state.retryAfter!));
            }
            if (state.mustRestartFlow) {
              showSessionExpiredDialog(context, state.message);
            } else {
              showAppSnackBar(
                context,
                message: state.message,
                type: AppSnackBarType.error,
              );
            }
          }
        },
        builder: (context, state) {
          final isLoading = state is MemberIdEntryLoading;
          final canSubmit = !isLoading && !_rateLimited && _memIdComplete;

          return LoadingOverlay(
            isLoading: isLoading,
            child: Scaffold(
              appBar: AppBar(title: const Text('ยืนยันตัวตน')),
              body: SafeArea(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: 10),
                        StepProgressIndicator(
                          steps: [
                            StepItem(status: StepStatus.completed),
                            StepItem(status: StepStatus.inProgress),
                            StepItem(status: StepStatus.pending),
                            StepItem(status: StepStatus.pending),
                            StepItem(status: StepStatus.pending),
                          ],
                          currentStepLabel: 'เลขที่สมาชิก',
                          compact: true,
                        ),
                        const SizedBox(height: 50),
                        Text(
                          'เลขที่สมาชิก',
                          style: AppTextStyles.s18.copyWith(
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'กรุณากรอกเลขที่สมาชิก $memberIdDigitLength หลักของท่าน',
                          style: AppTextStyles.s14.copyWith(
                            color: Colors.grey[600],
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 50),
                        AutoHideKeyboard(
                          child: TextFormField(
                            controller: _memIdController,
                            keyboardType: TextInputType.number,
                            textAlign: TextAlign.center,
                            style: AppTextStyles.s16,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              MemberIdFormatter(),
                            ],
                            decoration: InputDecoration(
                              hintText: 'xxx-$memberIdMiddleSegment-xxxxx',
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
                            // 10 หลัก + ขีด 2 ตัว = ความยาวสูงสุด 12 ตัวอักษร
                            maxLength: memberIdDigitLength + 2,
                            validator: _validateMemId,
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

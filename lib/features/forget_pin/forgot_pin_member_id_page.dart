// forgot_pin_member_id_page.dart
import 'package:ameenx/widget/rate_limit_notice.dart';
import 'package:ameenx/widget/loading_overlay.dart';
import 'package:ameenx/core/helper/forgot_pin_flow_back_guard.dart';
import 'package:ameenx/core/helper/member_id_formatter.dart';
import 'package:ameenx/core/router/app_routes.dart';
import 'package:ameenx/core/theme/app_colors.dart';
import 'package:ameenx/core/theme/app_text_styles.dart';
import 'package:ameenx/features/forget_pin/bloc/forgot_pin_member_id_bloc/forgot_pin_member_id_bloc.dart';
import 'package:ameenx/widget/step_progress_indicator.dart';
import 'package:ameenx/widget/app_action_sheet.dart';
import 'package:ameenx/widget/app_snackbar.dart';
import 'package:auto_hide_keyboard/auto_hide_keyboard.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';

class ForgotPinMemberIdPage extends StatelessWidget {
  const ForgotPinMemberIdPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<ForgotPinMemberIdBloc>(),
      child: const _ForgotPinMemberIdView(),
    );
  }
}

class _ForgotPinMemberIdView extends StatefulWidget {
  const _ForgotPinMemberIdView();

  @override
  State<_ForgotPinMemberIdView> createState() => _ForgotPinMemberIdViewState();
}

class _ForgotPinMemberIdViewState extends State<_ForgotPinMemberIdView> {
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
    // ⚠️ กติกาต้องตรงกับ member_id_entry_page.dart ทุกข้อ — เลขที่สมาชิกใบเดียวกัน
    // ถ้าหน้านี้ปล่อยรูปแบบอื่นผ่าน ผู้ใช้จะเสีย attempt ของ rate limit ไปฟรีๆ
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
    // ส่งเลขดิบ 10 หลัก ไม่มีขีด — ขีดเป็นแค่หน้าตาตอนพิมพ์
    context.read<ForgotPinMemberIdBloc>().add(
      ForgotPinMemberIdSubmitted(stripMemberIdDashes(_memIdController.text)),
    );
  }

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
    // pattern เดียวกับ ForgotPinIdCardPage — ห่อ BlocConsumer ทั้ง Scaffold เพราะ isLoading ต้องใช้ทั้งใน body และ bottomNavigationBar
    return ForgetPinFlowBackGuard(
      child: BlocConsumer<ForgotPinMemberIdBloc, ForgotPinMemberIdState>(
        listener: (context, state) {
          if (state is ForgotPinMemberIdSuccess) {
            context.push(AppRoutes.forgotPinPhoto);
          } else if (state is ForgotPinMemberIdFailure) {
            if (state.retryAfter != null) {
              // ติด rate limit -> ปิดปุ่มไว้ แล้วให้ RateLimitNotice นับถอยหลังบนหน้าเดิม
              setState(() => _retryAt = DateTime.now().add(state.retryAfter!));
            }
            if (state.mustRestartFlow) {
              _showRestartDialog(context, state.message);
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
          final isLoading = state is ForgotPinMemberIdLoading;
          final canSubmit = !isLoading && !_rateLimited && _memIdComplete;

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
                        // ลืมรหัส PIN มีทั้งหมด 3 ขั้น หน้านี้เป็นขั้นที่ 2 (idcard เสร็จแล้ว, ตอนนี้ memberId, ต่อไป photo)
                        StepProgressIndicator(
                          steps: [
                            StepItem(status: StepStatus.completed),
                            StepItem(status: StepStatus.inProgress),
                            StepItem(status: StepStatus.pending),
                          ],
                          currentStepLabel: 'กรอกเลขที่สมาชิก',
                          compact: true,
                        ),
                        const SizedBox(height: 32),
                        Text(
                          'กรอกเลขที่สมาชิก',
                          style: AppTextStyles.s16.copyWith(
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'กรุณากรอกเลขที่สมาชิกของท่าน',
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(color: Colors.grey[600]),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 32),
                        AutoHideKeyboard(
                          child: TextFormField(
                            controller: _memIdController,
                            keyboardType: TextInputType.number,
                            textAlign: TextAlign.center,

                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              MemberIdFormatter(),
                            ],
                            decoration: InputDecoration(
                              hintText: 'xxx-$memberIdMiddleSegment-xxxxx',
                              border: const OutlineInputBorder(),
                              counterText: '',
                            ),
                            // +2 = ขีดสองตัวที่ formatter แทรกเข้ามา
                            maxLength: memberIdDigitLength + 2,
                            validator: _validateMemId,
                            enabled: !isLoading,
                            autovalidateMode:
                                AutovalidateMode.onUserInteraction,
                          ),
                        ),
                        // เอาปุ่ม "ถัดไป" ที่ซ้ำในฟอร์มออก เหลือปุ่มเดียวใน bottomNavigationBar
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

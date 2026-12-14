import 'package:ameenx/widget/rate_limit_notice.dart';
import 'package:ameenx/core/di/injection.dart';
import 'package:ameenx/core/helper/session_expired_helper.dart';
import 'package:ameenx/core/network/session_expired_notifier.dart';
import 'package:ameenx/core/router/app_routes.dart';
import 'package:ameenx/core/helper/identity_flow_back_guard.dart';
import 'package:ameenx/core/helper/id_card_formatter.dart';
import 'package:ameenx/core/theme/app_colors.dart';
import 'package:ameenx/core/theme/app_text_styles.dart';
import 'package:ameenx/features/verify_identity/bloc/id_card_entry_bloc/id_card_entry_bloc.dart';
import 'package:ameenx/widget/app_snackbar.dart';
import 'package:ameenx/widget/loading_overlay.dart';
import 'package:ameenx/widget/step_progress_indicator.dart';
import 'package:auto_hide_keyboard/auto_hide_keyboard.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class IdCardEntryPage extends StatelessWidget {
  final bool wasKickedOut;

  final SessionExpiredReason? kickedOutReason;

  const IdCardEntryPage({
    super.key,
    this.wasKickedOut = false,
    this.kickedOutReason,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<IdCardEntryBloc>(),
      child: _IdCardEntryView(
        wasKickedOut: wasKickedOut,
        kickedOutReason: kickedOutReason,
      ),
    );
  }
}

class _IdCardEntryView extends StatefulWidget {
  final bool wasKickedOut;
  final SessionExpiredReason? kickedOutReason;
  const _IdCardEntryView({required this.wasKickedOut, this.kickedOutReason});

  @override
  State<_IdCardEntryView> createState() => _IdCardEntryViewState();
}

class _IdCardEntryViewState extends State<_IdCardEntryView> {
  /// เวลาที่กดปุ่มได้อีกครั้งหลังโดน rate limit (null = ไม่ได้ติด)
  /// เก็บใน State ของหน้า ไม่ใช่ bloc state เพื่อไม่ให้นาฬิการีเซ็ตทุกครั้งที่ bloc เปลี่ยน state
  DateTime? _retryAt;

  bool get _rateLimited => RateLimitNotice.isBlocked(_retryAt);
  final _formKey = GlobalKey<FormState>();
  final _idCardController = TextEditingController();
  bool _kickedOutDialogShown = false;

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

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (widget.wasKickedOut && !_kickedOutDialogShown) {
      _kickedOutDialogShown = true;

      final reason = widget.kickedOutReason;

      // ทุกสาเหตุยกเว้น PIN ล็อก ไม่เด้ง sheet — พาไปหน้า welcome แบบเดียวกับแอปที่
      // ติดตั้งใหม่ ไม่บอกว่า "ถูกใช้งานจากอุปกรณ์อื่น" เพราะ backend ตอบ revoked ได้
      // หลายสาเหตุ ผู้ใช้ที่ไม่ได้เข้าเครื่องอื่นเห็นแล้วตกใจ
      if (reason != SessionExpiredReason.pinLocked) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          context.go(AppRoutes.welcome);
        });
        return;
      }

      const title = 'PIN ถูกล็อกชั่วคราว';
      const content =
          'คุณกรอก PIN ผิดครบ 5 ครั้ง เพื่อความปลอดภัยของบัญชี กรุณายืนยันตัวตน'
          'ใหม่อีกครั้งเพื่อตั้ง PIN ใหม่';

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;

        // ⚠️ ใช้ bottom sheet ทรงเดียวกับ idle_timeout_guard.dart/connection_error_dialog.dart
        showModalBottomSheet<void>(
          context: context,
          backgroundColor: Colors.transparent,
          barrierColor: Colors.black.withValues(alpha: 0.35),
          elevation: 0,
          isScrollControlled: true,
          useSafeArea: true,
          builder: (sheetContext) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 32),
              child: Material(
                color: Colors.white,
                elevation: 8,
                shadowColor: Colors.black.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(18),
                clipBehavior: Clip.antiAlias,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.info_outline,
                        size: 40,
                        color: AppColors.primary,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        title,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 18,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        content,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          style: FilledButton.styleFrom(
                            minimumSize: const Size(0, 52),
                            backgroundColor: AppColors.primary.withValues(
                              alpha: 0.1,
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                          onPressed: () => Navigator.of(sheetContext).pop(),
                          child: const Text(
                            'เข้าใจแล้ว',
                            style: TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      });
    }
  }

  String? _validateIdCard(String? value) {
    final digitsOnly = (value ?? '').replaceAll(RegExp(r'\D'), '');

    if (digitsOnly.isEmpty) return 'กรุณากรอกเลขบัตรประชาชน';
    if (digitsOnly.length != 13) return 'เลขบัตรประชาชนต้องมี 13 หลัก';

    return null;
  }

  void _submit(BuildContext context) {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final digitsOnly = _idCardController.text.replaceAll(RegExp(r'\D'), '');

    context.read<IdCardEntryBloc>().add(IdCardSubmitted(digitsOnly));
  }

  @override
  Widget build(BuildContext context) {
    return IdentityFlowBackGuard(
      child: BlocConsumer<IdCardEntryBloc, IdCardEntryState>(
        listener: (context, state) {
          if (state is IdCardEntrySuccess) {
            context.push(AppRoutes.memberIdEntry);
          }

          if (state is IdCardEntryFailure) {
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
          final isLoading = state is IdCardEntryLoading;
          final canSubmit = !isLoading && !_rateLimited && _idCardComplete;

          return LoadingOverlay(
            isLoading: isLoading,
            child: Scaffold(
              appBar: AppBar(
                // ไม่มีปุ่มย้อนกลับอัตโนมัติเพราะเข้าด้วย context.go() ใส่ BackButton ตรงๆ แทน
                leading: const BackButton(),
                title: const Text('ยืนยันตัวตน'),
              ),
              body: SafeArea(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    vertical: 10,
                    horizontal: 20,
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: 10),
                        StepProgressIndicator(
                          steps: [
                            StepItem(status: StepStatus.inProgress),
                            StepItem(status: StepStatus.pending),
                            StepItem(status: StepStatus.pending),
                            StepItem(status: StepStatus.pending),
                            StepItem(status: StepStatus.pending),
                          ],
                          currentStepLabel: 'เลขบัตรประชาชน',
                          compact: true,
                        ),
                        const SizedBox(height: 50),
                        Text(
                          'เลขบัตรประชาชน',
                          style: AppTextStyles.s18.copyWith(
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'กรุณากรอกเลขบัตรประชาชน 13 หลักของท่าน',
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(color: Colors.grey[600]),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 50),
                        AutoHideKeyboard(
                          child: TextFormField(
                            controller: _idCardController,
                            keyboardType: TextInputType.number,
                            textAlign: TextAlign.center,
                            style: AppTextStyles.s16,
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
                            validator: (value) => _validateIdCard(value),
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

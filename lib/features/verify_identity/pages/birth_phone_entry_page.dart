import 'package:ameenx/widget/rate_limit_notice.dart';
import 'package:ameenx/widget/loading_overlay.dart';
import 'package:ameenx/core/helper/phone_number_formatter.dart';
import 'package:ameenx/core/router/app_routes.dart';
import 'package:ameenx/core/helper/identity_flow_back_guard.dart';
import 'package:ameenx/core/theme/app_colors.dart';
import 'package:ameenx/core/theme/app_text_styles.dart';
import 'package:ameenx/core/utils/thai_date_utils.dart';
import 'package:ameenx/features/verify_identity/bloc/birth_phone_entry_bloc/birth_phone_entry_bloc.dart';
import 'package:ameenx/widget/app_action_sheet.dart';
import 'package:ameenx/widget/app_snackbar.dart';
import 'package:ameenx/widget/birth_date_wheel_sheet.dart';
import 'package:ameenx/widget/step_progress_indicator.dart';
import 'package:auto_hide_keyboard/auto_hide_keyboard.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/di/injection.dart';

class BirthPhoneEntryPage extends StatelessWidget {
  const BirthPhoneEntryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<BirthPhoneEntryBloc>(),
      child: const _BirthPhoneEntryView(),
    );
  }
}

class _BirthPhoneEntryView extends StatefulWidget {
  const _BirthPhoneEntryView();

  @override
  State<_BirthPhoneEntryView> createState() => _BirthPhoneEntryViewState();
}

class _BirthPhoneEntryViewState extends State<_BirthPhoneEntryView> {
  /// เวลาที่กดปุ่มได้อีกครั้งหลังโดน rate limit (null = ไม่ได้ติด)
  /// เก็บใน State ของหน้า ไม่ใช่ bloc state เพื่อไม่ให้นาฬิการีเซ็ตทุกครั้งที่ bloc เปลี่ยน state
  DateTime? _retryAt;

  bool get _rateLimited => RateLimitNotice.isBlocked(_retryAt);
  final _formKey = GlobalKey<FormState>();
  final _birthDateController = TextEditingController();
  final _mobileTelController = TextEditingController();
  DateTime? _selectedDate;

  /// true = เบอร์โทรครบ 10 หลักแล้ว — คู่กับ [_selectedDate] ใช้เปิด/ปิดปุ่ม "ถัดไป"
  /// (ยังไม่ครบทั้งคู่ = ปุ่มเทา กดไม่ได้)
  bool _mobileTelComplete = false;

  @override
  void initState() {
    super.initState();
    _mobileTelController.addListener(_onMobileTelChanged);
  }

  void _onMobileTelChanged() {
    final complete =
        stripPhoneDashes(_mobileTelController.text).length == phoneDigitLength;
    if (complete == _mobileTelComplete) return;
    setState(() => _mobileTelComplete = complete);
  }

  @override
  void dispose() {
    _birthDateController.dispose();
    _mobileTelController.removeListener(_onMobileTelChanged);
    _mobileTelController.dispose();
    super.dispose();
  }

  Future<void> _pickDate(BuildContext context) async {
    await BirthDateWheelSheet.show(
      context,
      initialDate: _selectedDate,
      onConfirm: (picked) {
        setState(() {
          _selectedDate = picked;
          _birthDateController.text =
              '${picked.day} ${thaiMonthFull[picked.month - 1]} พ.ศ. ${picked.year + 543}';
        });
      },
    );
  }

  String? _validateMobileTel(String? value) {
    // ตัดขีดออกก่อนเช็คความยาว เพราะ value ที่แสดงจะมีขีดปนอยู่ เช่น 081-000-0000
    final digitsOnly = stripPhoneDashes(value ?? '');
    if (digitsOnly.isEmpty) return 'กรุณากรอกเบอร์โทรศัพท์';
    // ⚠️ ต้อง 10 หลักเป๊ะ — ของเดิมรับ 9 หลักด้วย ทำให้กดถัดไปไปทั้งที่เบอร์ไม่ครบ
    if (digitsOnly.length != phoneDigitLength) {
      return 'เบอร์โทรศัพท์ต้องมี $phoneDigitLength หลัก';
    }
    return null;
  }

  void _submit(BuildContext context) {
    if (_selectedDate == null) {
      showAppSnackBar(
        context,
        message: 'กรุณาเลือกวันเกิด',
        type: AppSnackBarType.error,
      );
      return;
    }
    if (!_formKey.currentState!.validate()) return;

    final birthDateIso =
        '${_selectedDate!.year}-'
        '${_selectedDate!.month.toString().padLeft(2, '0')}-'
        '${_selectedDate!.day.toString().padLeft(2, '0')}';

    final digitsOnly = stripPhoneDashes(_mobileTelController.text);
    context.read<BirthPhoneEntryBloc>().add(
      BirthPhoneSubmitted(birthDate: birthDateIso, mobileTel: digitsOnly),
    );
  }

  /// ล้มเหลว 3 ครั้งจนต้องเริ่มใหม่ — ใช้ bottom sheet ตัวกลาง showAppActionSheet
  /// ตัวเดียวกับ flow ลืม PIN (ของเดิมก๊อป markup ของ sheet มาไว้ในหน้านี้เอง
  /// ปุ่มจึงเป็นทรงพื้นอ่อนคนละแบบกับ sheet ใบอื่นในแอป)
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
      context.go(AppRoutes.verifyIdentity); // กลับ step 1 ใหม่ทั้งหมด
    });
  }

  @override
  Widget build(BuildContext context) {
    return IdentityFlowBackGuard(
      child: BlocConsumer<BirthPhoneEntryBloc, BirthPhoneEntryState>(
        listener: (context, state) {
          if (state is BirthPhoneEntrySuccess) {
            // บัญชี demo ของทีมตรวจแอป: ข้ามหน้าถ่ายรูปบัตรไป OTP เลย
            // (server ออก photo_verify_token มาให้แล้ว ดู AuthRepository)
            context.push(
              state.skipIdCardPhoto
                  ? AppRoutes.otpEntry
                  : AppRoutes.idCardPhoto,
            );
          } else if (state is BirthPhoneEntryFailure) {
            // ⚠️ ห้ามโชว์ error ใต้ช่องวันเกิด/เบอร์โทร — กรอบแดงเท่ากับบอกว่าช่องไหน
            // ผิด ซึ่งทำให้เดาข้อมูลสมาชิกต่อได้ ใช้ snackbar กลางๆ ใบเดียวแทน
            // (ยกเว้น contactStaffRequired = เบอร์ไม่ตรง/ไม่มีในระบบ ที่เด้ง sheet
            // ให้ติดต่อสหกรณ์ เพราะกรอกใหม่เองไม่ช่วย)
            if (state.retryAfter != null) {
              // ติด rate limit -> ปิดปุ่มไว้ แล้วให้ RateLimitNotice นับถอยหลังบนหน้าเดิม
              setState(() => _retryAt = DateTime.now().add(state.retryAfter!));
            }
            if (state.contactStaffRequired) {
              _showContactStaffDialog(context, state.message);
            } else if (state.mustRestartFlow) {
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
          final isLoading = state is BirthPhoneEntryLoading;
          // ต้องเลือกวันเกิด "และ" กรอกเบอร์ครบ 10 หลัก ปุ่มจึงจะเขียว
          final canSubmit =
              !isLoading &&
              !_rateLimited &&
              _selectedDate != null &&
              _mobileTelComplete;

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
                            StepItem(status: StepStatus.completed),
                            StepItem(status: StepStatus.inProgress),
                            StepItem(status: StepStatus.pending),
                            StepItem(status: StepStatus.pending),
                          ],
                          currentStepLabel: 'วันเกิด และเบอร์โทรศัพท์',
                          compact: true,
                        ),
                        const SizedBox(height: 50),

                        Text(
                          'วันเกิด และเบอร์โทรศัพท์',
                          style: AppTextStyles.s18.copyWith(
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),

                        Text(
                          'กรุณากรอกวันเกิดและเบอร์โทรศัพท์ของท่าน',
                          style: AppTextStyles.s14.copyWith(
                            color: Colors.grey[600],
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 50),

                        TextFormField(
                          controller:
                              _birthDateController, // ตอนนี้ใช้แค่โชว์ผล ไม่ใช้ parse กลับแล้ว
                          readOnly: true,
                          textAlign: TextAlign.center,
                          style: AppTextStyles.s16,
                          decoration: InputDecoration(
                            hintText: 'วัน/เดือน/ปีเกิด',
                            suffixIcon: const Icon(
                              Icons.calendar_today_outlined,
                            ),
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
                              borderSide: const BorderSide(
                                color: AppColors.primary,
                                width: 1.5,
                              ),
                            ),
                            errorBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: const BorderSide(
                                color: AppColors.error,
                                width: 0.5,
                              ),
                            ),
                            focusedErrorBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: const BorderSide(
                                color: AppColors.error,
                                width: 1,
                              ),
                            ),
                          ),
                          onTap: isLoading ? null : () => _pickDate(context),
                        ),
                        const SizedBox(height: 16),

                        AutoHideKeyboard(
                          child: TextFormField(
                            controller: _mobileTelController,
                            keyboardType: TextInputType.phone,
                            textAlign: TextAlign.center,
                            style: AppTextStyles.s16.copyWith(letterSpacing: 1),
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              PhoneNumberFormatter(),
                            ],
                            decoration: InputDecoration(
                              hintText: 'xxx-xxx-xxxx',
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
                            maxLength: 12,
                            validator: _validateMobileTel,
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

  void _showContactStaffDialog(BuildContext context, String message) {
    // ⚠️ ใช้ bottom sheet ทรงเดียวกับ idle_timeout_guard.dart/connection_error_dialog.dart
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.35),
      elevation: 0,
      isScrollControlled: true,
      useSafeArea: true,
      isDismissible:
          false, // แตะข้างนอกปิดไม่ได้ (แทน barrierDismissible: false เดิม)
      enableDrag: false,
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
                    Icons.support_agent,
                    size: 40,
                    color: AppColors.primary,
                  ),
                  const SizedBox(height: 12),

                  const Text(
                    'ติดต่อสหกรณ์เพื่ออัปเดตข้อมูล',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 18,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // ⚠️ ห้ามใช้ SizedBox(width: double.infinity) ตรงๆ ใน Row —
                  // Row ไม่บังคับความกว้างให้ลูกแบบ Column ทำให้พังตอน layout
                  // ต้องห่อ Expanded ให้แบ่งพื้นที่คนละครึ่งแทน
                  Row(
                    spacing: 6,
                    children: [
                      Expanded(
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
                            'ปิด',
                            style: TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        // เบอร์สหกรณ์จริง (ตัวเดียวกับที่พิมพ์อยู่ในใบสเตทเมนต์ —
                        // ดู COOP_ADDRESS ใน statement_pdf.py ฝั่ง backend)
                        child: FilledButton(
                          style: FilledButton.styleFrom(
                            minimumSize: const Size(0, 52),
                            backgroundColor: AppColors.primary,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                          onPressed: () =>
                              launchUrl(Uri.parse('tel:075344443')),
                          child: const Text(
                            'โทรหาเจ้าหน้าที่',
                            style: TextStyle(
                              color: AppColors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

import 'dart:io';

import 'package:ameenx/core/di/injection.dart';
import 'package:ameenx/core/router/step_up_navigation.dart';
import 'package:ameenx/core/theme/app_colors.dart';
import 'package:ameenx/core/theme/app_text_styles.dart';
import 'package:ameenx/core/utils/thai_date_utils.dart';
import 'package:ameenx/data/models/nobook_transaction_models.dart';
import 'package:ameenx/data/models/saving_account_models.dart';
import 'package:ameenx/features/accounts/bloc/statement_cubit/statement_cubit.dart';
import 'package:ameenx/widget/splash_loading_view.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:ameenx/widget/app_action_sheet.dart';
import 'package:ameenx/widget/app_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:share_plus/share_plus.dart';

/// หน้า "ขอ Statement" — เลือกช่วงเดือน (สูงสุด 12 เดือน) ดูรายการ แล้ว export เป็น PDF
///
/// PDF สร้างที่ backend ไม่ใช่ในแอป (ดู app/core/statement_pdf.py) หน้านี้จึงมีหน้าที่
/// แค่เลือกช่วง แสดงผล และส่งไฟล์ที่ได้ต่อให้ระบบแชร์ของเครื่อง
class StatementPage extends StatelessWidget {
  final SavingAccountItem account;
  const StatementPage({super.key, required this.account});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<StatementCubit>(),
      child: _StatementView(account: account),
    );
  }
}

class _StatementView extends StatefulWidget {
  final SavingAccountItem account;
  const _StatementView({required this.account});

  @override
  State<_StatementView> createState() => _StatementViewState();
}

class _StatementViewState extends State<_StatementView> {
  late DateTime _from;
  late DateTime _to;

  @override
  void initState() {
    super.initState();
    // ค่าตั้งต้น 3 เดือนล่าสุด — ครอบเคสที่คนขอบ่อยที่สุดโดยไม่ต้องแตะตัวเลือกเลย
    final now = DateTime.now();
    _to = DateTime(now.year, now.month);
    _from = DateTime(now.year, now.month - 2);
  }

  int get _span => StatementCubit.monthSpan(
    fromYear: _from.year,
    fromMonth: _from.month,
    toYear: _to.year,
    toMonth: _to.month,
  );

  String? get _rangeError {
    if (_span <= 0) return 'เดือนสิ้นสุดต้องไม่ก่อนเดือนเริ่มต้น';
    if (_span > StatementCubit.maxMonths) {
      return 'เลือกได้ครั้งละไม่เกิน ${StatementCubit.maxMonths} เดือน '
          '(ตอนนี้เลือก $_span เดือน)';
    }
    return null;
  }

  Future<void> _pickMonth({required bool isFrom}) async {
    final picked = await showModalBottomSheet<DateTime>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _MonthPickerSheet(
        initial: isFrom ? _from : _to,
        title: isFrom ? 'เดือนเริ่มต้น' : 'เดือนสิ้นสุด',
      ),
    );
    if (picked != null && mounted) {
      setState(() => isFrom ? _from = picked : _to = picked);
    }
  }

  /// ⚠️ ขอ PIN ก่อนยิงเสมอ — ปุ่มนี้ดึงรายการเดินบัญชีย้อนหลังได้ถึง 12 เดือน
  /// เป็นข้อมูลการเงินก้อนใหญ่ที่สุดในแอป
  ///
  /// มี step_up_token ที่ยังไม่หมดอายุอยู่แล้วจะผ่านไปเลย ไม่ถามซ้ำ — พฤติกรรมเดียวกับ
  /// เมนู sensitive อื่นทั้งแอป (ดู ensureStepUp) จึงไม่โดนถาม 2 รอบตอนเพิ่งใส่ PIN
  /// ผ่านมาจากหน้าก่อนหน้า
  Future<void> _load() async {
    final unlocked = await ensureStepUp(context);
    if (!unlocked || !mounted) return;

    if (!context.mounted) return;
    context.read<StatementCubit>().load(
      AccountStatementRequest(
        accountNo: widget.account.accountNo,
        fromYear: _from.year,
        fromMonth: _from.month,
        toYear: _to.year,
        toMonth: _to.month,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('รายการเคลื่อนไหวบัญชี'),
        backgroundColor: AppColors.white,
      ),
      body: BlocBuilder<StatementCubit, StatementState>(
        builder: (context, state) {
          return Column(
            children: [
              _rangeCard(state),
              Expanded(child: _result(state)),
            ],
          );
        },
      ),
    );
  }

  Widget _rangeCard(StatementState state) {
    final error = _rangeError;
    final busy = state is StatementLoading;

    return Container(
      color: AppColors.white,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: _monthField(
                  label: 'ตั้งแต่',
                  value: _from,
                  onTap: () => _pickMonth(isFrom: true),
                ),
              ),
              const Gap(12),
              Expanded(
                child: _monthField(
                  label: 'ถึง',
                  value: _to,
                  onTap: () => _pickMonth(isFrom: false),
                ),
              ),
            ],
          ),
          if (error != null) ...[
            const Gap(8),
            Text(
              error,
              style: AppTextStyles.s12.copyWith(color: AppColors.danger),
            ),
          ],
          const Gap(12),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: (error != null || busy) ? null : _load,
              child: Text(
                busy ? 'กำลังสร้างเอกสาร...' : 'ดูรายการ',
                style: AppTextStyles.s16.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textOnPrimary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _monthField({
    required String label,
    required DateTime value,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 12,
          ),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(_monthLabel(value), style: AppTextStyles.s14),
            const Icon(Icons.expand_more, size: 18),
          ],
        ),
      ),
    );
  }

  /// บันทึกลงเครื่อง — เปิดหน้าเลือกโฟลเดอร์ของระบบ
  ///
  /// ⚠️ "แชร์" กับ "บันทึก" เป็นคนละเรื่องบน Android: SharePlus ใช้ ACTION_SEND
  /// ซึ่งแปลว่า "ส่งให้แอปอื่น" ไม่มีปลายทางแบบเซฟลงที่เก็บข้อมูลให้เลือกเลย
  /// การเซฟจริงต้องใช้ ACTION_CREATE_DOCUMENT (SAF) ผ่าน FilePicker.saveFile()
  Future<void> _saveToDevice(File file) async {
    final uri = await FilePicker.saveFile(
      fileName: file.uri.pathSegments.last,
      bytes: await file.readAsBytes(),
      mimeType: 'application/pdf',
      dialogTitle: 'บันทึกรายการเดินบัญชี',
    );
    if (!mounted) return;

    // กดยกเลิกในหน้าเลือกโฟลเดอร์ = คืน null ไม่ใช่ error
    // เคสยกเลิกใช้ snackbar พอ ไม่ต้องเด้ง sheet ขวางจอทั้งที่ผู้ใช้ตั้งใจยกเลิกเอง
    if (uri == null) {
      showAppSnackBar(context, message: 'ยกเลิกการบันทึก');
      return;
    }

    await showAppActionSheet(
      context,
      icon: Icons.download_done_rounded,
      title: 'บันทึกไฟล์เรียบร้อยแล้ว',
      message: 'รายการเดินบัญชีถูกบันทึกลงเครื่องของท่านแล้ว',
      confirmLabel: 'ตกลง',
    );
  }

  Future<void> _share(File file) async {
    // ต้องระบุ mimeType เอง — ไม่ระบุแล้ว iOS มองเป็น binary ก้อนหนึ่ง
    // จะไม่โชว์ "บันทึกในไฟล์" ในแผงแชร์
    await SharePlus.instance.share(
      ShareParams(
        files: [
          XFile(
            file.path,
            mimeType: 'application/pdf',
            name: file.uri.pathSegments.last,
          ),
        ],
      ),
    );
  }

  Widget _result(StatementState state) {
    return switch (state) {
      StatementInitial() => const _Hint(
        icon: Icons.receipt_long_outlined,
        text: 'เลือกช่วงเดือนแล้วกด "ดูรายการ"',
      ),
      StatementLoading() => const LoadingView(),
      StatementFailure(:final message) => _Hint(
        icon: Icons.error_outline,
        text: message,
      ),
      StatementLoaded(:final file) => _viewer(file),
    };
  }

  /// แสดง PDF ที่ backend สร้างให้ตรงๆ — ไม่วาดรายการเองในแอป
  /// สิ่งที่ผู้ใช้เห็นบนจอจึงเป็นเอกสารใบเดียวกับที่เซฟ/แชร์ออกไป ไม่มีทางคลาดกัน
  Widget _viewer(File file) {
    return Column(
      children: [
        Expanded(
          child: Container(
            margin: const EdgeInsets.fromLTRB(12, 12, 12, 0),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            clipBehavior: Clip.antiAlias,
            child: PDFView(
              filePath: file.path,
              autoSpacing: true,
              pageFling: true,
              pageSnap: false,
              fitPolicy: FitPolicy.WIDTH,
            ),
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
            child: Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => _share(file),
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      foregroundColor: AppColors.primary,
                      side: const BorderSide(color: AppColors.primary),
                      minimumSize: const Size.fromHeight(52),
                    ),
                    icon: const Icon(Icons.ios_share, size: 20),
                    label: Text(
                      'แชร์',
                      style: AppTextStyles.s14.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const Gap(10),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => _saveToDevice(file),
                    icon: const Icon(Icons.download_outlined, size: 20),
                    label: Text(
                      'บันทึกลงเครื่อง',
                      style: AppTextStyles.s14.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.textOnPrimary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

String _monthLabel(DateTime d) =>
    '${thaiMonthShort[d.month - 1]} ${ThaiDateUtils.toBuddhistYear(d.year)}';

/// เลือกเดือน/ปี — ปีเดินทีละปีด้วยลูกศร เดือนเลือกจากตาราง 3 คอลัมน์
class _MonthPickerSheet extends StatefulWidget {
  final DateTime initial;
  final String title;
  const _MonthPickerSheet({required this.initial, required this.title});

  @override
  State<_MonthPickerSheet> createState() => _MonthPickerSheetState();
}

class _MonthPickerSheetState extends State<_MonthPickerSheet> {
  late int _year = widget.initial.year;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();

    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.title,
                style: AppTextStyles.s16.copyWith(fontWeight: FontWeight.w600),
              ),
              const Gap(12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    onPressed: () => setState(() => _year--),
                    icon: const Icon(Icons.chevron_left),
                  ),
                  Text(
                    'พ.ศ. ${ThaiDateUtils.toBuddhistYear(_year)}',
                    style: AppTextStyles.s16.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  IconButton(
                    // ห้ามเลือกปีอนาคต — ยังไม่มีรายการให้ดูอยู่แล้ว
                    onPressed: _year >= now.year
                        ? null
                        : () => setState(() => _year++),
                    icon: const Icon(Icons.chevron_right),
                  ),
                ],
              ),
              const Gap(4),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 3,
                childAspectRatio: 2.4,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                children: List.generate(12, (i) {
                  final month = i + 1;
                  // เดือนในอนาคตของปีปัจจุบันเลือกไม่ได้
                  final disabled = _year == now.year && month > now.month;
                  final selected =
                      _year == widget.initial.year &&
                      month == widget.initial.month;

                  return FilledButton(
                    onPressed: disabled
                        ? null
                        : () =>
                              Navigator.of(context).pop(DateTime(_year, month)),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 52),
                      backgroundColor: selected
                          ? AppColors.primary.withValues(alpha: 0.1)
                          : Colors.transparent,
                      foregroundColor: selected
                          ? AppColors.primary
                          : AppColors.textPrimary,
                      side: BorderSide(
                        color: selected ? AppColors.primary : AppColors.border,
                      ),
                      padding: EdgeInsets.zero,
                    ),
                    child: Text(thaiMonthShort[i], style: AppTextStyles.s14),
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Hint extends StatelessWidget {
  final IconData icon;
  final String text;
  const _Hint({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 40, color: AppColors.disabled),
            const Gap(12),
            Text(
              text,
              textAlign: TextAlign.center,
              style: AppTextStyles.s14.copyWith(color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}

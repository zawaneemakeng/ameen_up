import 'package:ameenx/core/di/injection.dart';
import 'package:ameenx/core/router/app_routes.dart';
import 'package:ameenx/core/theme/app_colors.dart';
import 'package:ameenx/core/theme/app_text_styles.dart';
import 'package:ameenx/core/utils/format_currency.dart';
import 'package:ameenx/core/utils/text_mask.dart';
import 'package:ameenx/core/utils/thai_date_utils.dart';
import 'package:ameenx/data/models/member_models.dart';
import 'package:ameenx/features/share/cubit/member_detail_cubit/member_detail_cubit.dart';
import 'package:ameenx/features/welcome/cubit/member_basic_cubit/member_cubit.dart';
import 'package:ameenx/widget/app_refresh.dart';
import 'package:ameenx/widget/app_topic.dart';
import 'package:ameenx/widget/splash_loading_view.dart';
import 'package:ameenx/widget/error_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:go_router/go_router.dart';

String _formatBirthDate(DateTime date) {
  final local = date.toLocal();
  final buddhistYear = ThaiDateUtils.toBuddhistYear(local.year);
  return '${local.day} ${thaiMonthFull[local.month - 1]} พ.ศ. $buddhistYear';
}

/// รวมช่องที่อยู่ย่อย ๆ (บ้านเลขที่/หมู่/ซอย/ถนน/ตำบล/อำเภอ/จังหวัด/ไปรษณีย์)
/// ให้เป็นข้อความก้อนเดียวแบบที่คนไทยเขียนจริง — ช่องไหนว่างก็ข้ามไป ไม่ทิ้งคำนำหน้าค้างไว้
String? _composeAddress(MemberDetailResponse d) {
  String? part(String? value, {String prefix = ''}) {
    final v = value?.trim();
    if (v == null || v.isEmpty || v == '-') return null;
    if (prefix.isEmpty || v.startsWith(prefix)) return v;
    return '$prefix$v';
  }

  final line1 = [
    part(d.address),
    part(d.mooAddr, prefix: 'หมู่ '),
    part(d.soi, prefix: 'ซอย '),
    part(d.tanon, prefix: 'ถนน '),
  ].whereType<String>().join(' ');

  final line2 = [
    part(d.tumbol, prefix: 'ต.'),
    part(d.districtName ?? d.districtId, prefix: 'อ.'),
    part(d.provinceName ?? d.provinceId, prefix: 'จ.'),
    part(d.zipCode),
  ].whereType<String>().join(' ');

  final lines = [line1, line2].where((l) => l.isNotEmpty);
  return lines.isEmpty ? null : lines.join('\n');
}

String? _baht(double? v) => v == null ? null : '${formatCurrency(v)} บาท';

class MemberDetailPage extends StatelessWidget {
  const MemberDetailPage({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => getIt<MemberDetailCubit>()..load()),
        BlocProvider(create: (_) => getIt<MemberBasicCubit>()..load()),
      ],
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.background,
          elevation: 0,
          centerTitle: true,
          title: const Text('ข้อมูลส่วนตัว'),
        ),
        body: BlocConsumer<MemberDetailCubit, MemberDetailState>(
          listener: (context, state) {
            if (state is MemberDetailFailure && state.needsStepUp) {
              // step_up_token หมดอายุ -> เด้งกลับไปใส่ PIN ใหม่ แล้ว retry load() ถ้าผ่าน
              _handleStepUpRequired(context);
            }
          },
          builder: (context, state) {
            return switch (state) {
              MemberDetailLoading() ||
              MemberDetailInitial() => const Center(child: LoadingView()),
              MemberDetailLoaded(:final detail) => AppRefresh(
                onRefresh: () => Future.wait([
                  context.read<MemberDetailCubit>().load(),
                  context.read<MemberBasicCubit>().load(),
                ]),
                child: _DetailView(detail),
              ),
              MemberDetailFailure(:final message, :final needsStepUp) =>
                needsStepUp
                    ? const Center(child: LoadingView()) // กำลังจะเด้งไป PIN
                    : AppRefresh(
                        onRefresh: () =>
                            context.read<MemberDetailCubit>().load(),
                        child: AppRefreshFill(
                          child: ErrorView(
                            message: message,
                            onRetry: () =>
                                context.read<MemberDetailCubit>().load(),
                          ),
                        ),
                      ),
            };
          },
        ),
      ),
    );
  }

  Future<void> _handleStepUpRequired(BuildContext context) async {
    final stepUpSuccess = await context.push<bool>(AppRoutes.pinEntry);
    if (!context.mounted) return;

    if (stepUpSuccess == true) {
      context
          .read<MemberDetailCubit>()
          .load(); // ได้ step_up_token ใหม่แล้ว ลองใหม่
    } else {
      context.pop(); // ยกเลิก -> กลับไปหน้าก่อนหน้า (Home)
    }
  }
}

class _DetailView extends StatelessWidget {
  final MemberDetailResponse detail;
  const _DetailView(this.detail);

  @override
  Widget build(BuildContext context) {
    // ดึงชื่อจาก MemberBasicCubit แทน — MemberDetailResponse (detail) ไม่มีชื่ออยู่ในตัวเอง
    return BlocBuilder<MemberBasicCubit, MemberBasicState>(
      builder: (context, basicState) {
        final fullName = basicState is MemberBasicLoaded
            ? basicState.member.fullNameWithTitle
            : null;

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _SectionCard(
                title: 'ข้อมูลส่วนตัว',
                rows: [
                  _FieldRow('ชื่อ', fullName),

                  _FieldRow.secret(
                    'เลขบัตรประชาชน',
                    detail.idCard,
                    mask: MaskUtil.idCard,
                    reveal: MaskUtil.idCardFull,
                  ),

                  _FieldRow('วันเกิด', _formatBirthDate(detail.dmyBirth)),
                  _FieldRow('กรุ๊ปเลือด', detail.bloGroup),
                  _FieldRow('บิดา', detail.father),
                  _FieldRow('มารดา', detail.mother),
                ],
              ),
              const Gap(20),

              _SectionCard(
                title: 'ที่อยู่และการติดต่อ',
                rows: [
                  _FieldRow.secret(
                    'เบอร์มือถือ',
                    detail.mobileTel,
                    mask: MaskUtil.phone,
                    reveal: MaskUtil.phoneFull,
                  ),
                  _FieldRow.secret(
                    'เบอร์บ้าน',
                    detail.houseTel,
                    mask: MaskUtil.phone,
                    reveal: MaskUtil.phoneFull,
                  ),
                  // ที่อยู่โชว์เป็นก้อนเดียว อ่านรวดเดียวจบ ไม่ต้องไล่อ่านทีละช่อง
                  _FieldRow(
                    'ที่อยู่',
                    _composeAddress(detail),
                    multiline: true,
                  ),
                ],
              ),
              const Gap(20),
              _SectionCard(
                title: 'ข้อมูลหุ้นและผลประโยชน์',
                rows: [
                  // ⚠️ เลขที่สมาชิกไม่มีปุ่มตา ต่างจากสองแถวข้างบน — ไม่ใช่เพราะสิทธิ์ไม่ถึง
                  // (detail.memId มาจาก /member/me/detail ที่ผ่าน step-up PIN มาแล้ว
                  // เหมือนเลขบัตรประชาชน) แต่ปิดท้ายไว้เพื่อให้ตรงกับการ์ดโปรไฟล์ใน
                  // setting_page ที่ดึงจาก /member/me (access_token เท่านั้น เปิดเต็มไม่ได้)
                  // เลขเต็มดูได้ที่หน้าหุ้น/QR/ใบเสร็จ ที่โชว์ครบอยู่แล้ว
                  // (MaskUtil.memberNo ปิด 3 ตัวท้ายตามรูปแบบ 3-2-5 ของหน้าหุ้น/QR)
                  _FieldRow('เลขที่สมาชิก', MaskUtil.memberNo(detail.memId)),
                ],
              ),

              // ---- สัญญาของคนอื่นที่ฉันค้ำ (โชว์เฉพาะที่มีข้อมูล) ----
              // หลักประกันของสัญญาตัวเองอยู่หน้ารายละเอียดสินเชื่อ / ยอดติดค้ำอยู่หน้าบัญชีกับหน้าหุ้น
              if (detail.guaranteeing.isNotEmpty) ...[
                const Gap(20),
                _SectionCard(
                  title: 'สัญญาที่ฉันค้ำประกัน',
                  rows: [
                    for (final l in detail.guaranteeing)
                      _FieldRow(
                        'สัญญา',
                        [
                          l.lcontId,
                          l.borrowerName,
                          if (l.amount != null) 'วงเงินค้ำ ${_baht(l.amount)}',
                          if (l.loanBalance != null)
                            'หนี้คงเหลือ ${_baht(l.loanBalance)}',
                        ].whereType<String>().join('\n'),
                        multiline: true,
                      ),
                  ],
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

// _ProfileHeader/_AvatarPicker ย้ายไปอยู่หน้า Settings แล้ว (ดู setting_page.dart)
class _FieldRow {
  final String label;
  final String? value;

  /// true = ค่ายาวหลายบรรทัด (เช่น ที่อยู่) — label ยังอยู่ซ้ายเหมือนแถวอื่น
  /// แต่หุบความกว้าง label ลงเพื่อแบ่งที่ให้ข้อความฝั่งขวามากขึ้น
  final bool multiline;

  /// ไม่ null = ข้อมูลอ่อนไหว โชว์แบบปิด (x) ไว้ก่อน แล้วมีไอคอนตาให้กดสลับ
  final String Function(String)? mask;

  /// รูปแบบตอนเปิดเผย (จัดขีดให้อ่านง่าย) — ไม่ใส่ก็โชว์ค่าดิบ
  final String Function(String)? reveal;

  const _FieldRow(this.label, this.value, {this.multiline = false})
    : mask = null,
      reveal = null;

  const _FieldRow.secret(
    this.label,
    this.value, {
    required this.mask,
    this.reveal,
  }) : multiline = false;
}

/// การ์ดขาวมนมุมรวมข้อมูลเป็นหมวดหมู่ — มี AppTopic คั่นด้านบนแต่ละหมวด
class _SectionCard extends StatelessWidget {
  final String title;
  final List<_FieldRow> rows;
  const _SectionCard({required this.title, required this.rows});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppTopic(title: title, padding: const EdgeInsets.only(bottom: 10)),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            children: [
              for (var i = 0; i < rows.length; i++) ...[
                _rowWidget(rows[i]),
                if (i != rows.length - 1)
                  const Divider(height: 0.6, color: AppColors.divider),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _rowWidget(_FieldRow row) {
    final value = (row.value == null || row.value!.isEmpty) ? '-' : row.value!;
    final valueStyle = AppTextStyles.s14.copyWith(
      fontWeight: FontWeight.w500,
      color: AppColors.textPrimary,
    );
    final labelStyle = AppTextStyles.s14.copyWith(
      color: AppColors.textSecondary,
    );

    // ข้อมูลอ่อนไหวที่มีค่าจริง -> แถวที่กดเปิด/ปิดได้ (ค่าว่างไม่ต้องมีปุ่มตา)
    if (row.mask != null && row.value != null && row.value!.isNotEmpty) {
      return _SecretRow(
        row: row,
        labelStyle: labelStyle,
        valueStyle: valueStyle,
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: row.multiline ? 72 : 130,
            child: Text(row.label, style: labelStyle),
          ),
          Expanded(
            child: Text(
              value,
              style: row.multiline
                  ? valueStyle.copyWith(height: 1.45)
                  : valueStyle,
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }
}

/// แถวข้อมูลอ่อนไหว — ปิดค่าด้วย x ไว้ก่อน กดไอคอนตาเพื่อสลับเปิด/ปิด
/// สถานะอยู่ในแถวแต่ละแถว ไม่ค้างข้ามการเข้าหน้าใหม่ (รีเฟรช/กลับเข้ามา = ปิดอีกครั้ง)
class _SecretRow extends StatefulWidget {
  final _FieldRow row;
  final TextStyle labelStyle;
  final TextStyle valueStyle;

  const _SecretRow({
    required this.row,
    required this.labelStyle,
    required this.valueStyle,
  });

  @override
  State<_SecretRow> createState() => _SecretRowState();
}

class _SecretRowState extends State<_SecretRow> {
  bool _revealed = false;

  @override
  Widget build(BuildContext context) {
    final raw = widget.row.value!;
    final text = _revealed
        ? (widget.row.reveal?.call(raw) ?? raw)
        : widget.row.mask!(raw);

    return Padding(
      // 9 + ไอคอน 26 = สูงเท่าแถวปกติ (12 + ตัวหนังสือ) พอดี
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        children: [
          SizedBox(
            width: 130,
            child: Text(widget.row.label, style: widget.labelStyle),
          ),
          Expanded(
            child: Text(
              text,
              style: widget.valueStyle,
              textAlign: TextAlign.right,
            ),
          ),
          const Gap(8),
          Semantics(
            button: true,
            label: _revealed
                ? 'ซ่อน${widget.row.label}'
                : 'แสดง${widget.row.label}',
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => setState(() => _revealed = !_revealed),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
                child: HugeIcon(
                  icon: _revealed
                      ? HugeIcons.strokeRoundedView
                      : HugeIcons.strokeRoundedViewOffSlash,
                  size: 18,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

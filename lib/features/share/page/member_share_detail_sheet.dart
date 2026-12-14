import 'package:ameenx/core/di/injection.dart';
import 'package:ameenx/core/theme/app_colors.dart';
import 'package:ameenx/core/theme/app_text_styles.dart';
import 'package:ameenx/core/utils/format_currency.dart';
import 'package:ameenx/data/models/guarantee_models.dart';
import 'package:ameenx/data/models/member_share_models.dart';
import 'package:ameenx/features/qr_me/page/qr_coming_soon_page.dart';
import 'package:ameenx/features/share/cubit/member_share_cubit/member_share_cubit.dart';
import 'package:ameenx/widget/detail_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';

/// [shares] null = ยังไม่มีข้อมูลในมือ sheet จะยิงโหลดเอง (ใช้จากหน้าแรก)
/// ส่งมาเลย = แสดงทันที ไม่ยิงซ้ำ (หน้าหุ้นโหลดไว้อยู่แล้ว)
Future<void> showMemberShareDetailSheet(
  BuildContext context, {
  List<MemberShareItem>? shares,
  String? memberName,
  List<GuaranteeHold> guaranteeHolds = const [],
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    // พื้นหลังขาว+มุมโค้งอยู่ใน DecoratedBox ข้างใน ตรงนี้ตั้ง transparent
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => shares == null
        ? const _MemberShareDetailSheetLoader()
        : _MemberShareDetailSheetContent(
            shares: shares,
            memberName: memberName,
            guaranteeHolds: guaranteeHolds,
          ),
  );
}

class _MemberShareDetailSheetLoader extends StatelessWidget {
  const _MemberShareDetailSheetLoader();

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<MemberShareCubit>()..load(),
      child: BlocBuilder<MemberShareCubit, MemberShareState>(
        builder: (context, state) => switch (state) {
          MemberShareInitial() || MemberShareLoading() => const _SheetNotice(
            child: CircularProgressIndicator(strokeWidth: 2.5),
          ),
          MemberShareLoaded(
            :final shares,
            :final memberName,
            :final guaranteeHolds,
          ) =>
            shares.isEmpty
                ? const _SheetNotice(child: Text('ไม่พบข้อมูลหุ้น'))
                : _MemberShareDetailSheetContent(
                    shares: shares,
                    memberName: memberName,
                    guaranteeHolds: guaranteeHolds,
                  ),
          MemberShareFailure(:final message) => _SheetNotice(
            child: Text(message, textAlign: TextAlign.center),
          ),
        },
      ),
    );
  }
}

/// กล่องหน้าตาเดียวกับ sheet จริง ไว้ใส่ spinner หรือข้อความตอนยังไม่มีเนื้อหา
class _SheetNotice extends StatelessWidget {
  final Widget child;

  const _SheetNotice({required this.child});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 180,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Center(child: child),
          ),
        ),
      ),
    );
  }
}

class _MemberShareDetailSheetContent extends StatelessWidget {
  final List<MemberShareItem> shares;

  /// ชื่อเจ้าของหุ้น — null ได้ถ้า backend หาแถวสมาชิกไม่เจอ แล้วจะไม่แสดงแถวนี้
  final String? memberName;

  /// หุ้นที่ติดค้ำสัญญาที่ยังไม่ปิด แยกตามสัญญา — ว่าง = ไม่แสดงส่วนนี้
  final List<GuaranteeHold> guaranteeHolds;

  const _MemberShareDetailSheetContent({
    required this.shares,
    this.memberName,
    this.guaranteeHolds = const [],
  });

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.85,
      ),
      // พื้นหลังขาว+มุมโค้งอยู่นอก SafeArea เพื่อทาสีเต็มถึงขอบจอ
      child: DecoratedBox(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: SingleChildScrollView(
          child: SafeArea(
            top: false,
            // padding เนื้อหาอยู่ใน SafeArea เพื่อไม่ให้โดน home indicator บัง
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: Column(
                spacing: 12,
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // drag handle บางๆ ตรงกลาง — บอก user ว่านี่คือ sheet ลากปิดได้
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.border,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),

                  // Column ตั้ง crossAxisAlignment.start ไว้ (เพื่อให้ DetailRow ชิดซ้าย)
                  // หัวข้อจึงต้องห่อ Center เอง เหมือน drag handle ด้านบน
                  Center(
                    child: Text(
                      'รายละเอียดหุ้นของฉัน',
                      style: AppTextStyles.s16.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  Gap(8),
                  // ชื่อเจ้าของอยู่ระดับ sheet ไม่ใช่ในแต่ละใบหุ้น — สมาชิกคนเดียวอาจถือ
                  // หลาย shr_no ถ้าวางไว้ในลูปชื่อจะซ้ำทุกใบ
                  if (memberName != null && memberName!.isNotEmpty)
                    DetailRow.aligned(label: 'ชื่อสมาชิก', value: memberName!),

                  // สมาชิกอาจถือหุ้นหลาย shr_no ได้ — วน DetailRow ทีละ share คั่นด้วย Divider
                  for (var i = 0; i < shares.length; i++) ...[
                    if (i > 0)
                      const Divider(height: 1, color: AppColors.border),
                    _ShareDetailFields(share: shares[i]),
                  ],

                  // หุ้นที่ติดค้ำถอน/ลาออกไม่ได้จนกว่าสัญญาจะปิด — อยู่ระดับสมาชิก ไม่ผูกกับ
                  // shr_no ใบใดใบหนึ่ง (loan_t_shr ไม่มีเลขที่หุ้น) จึงวางท้ายรายการ
                  if (guaranteeHolds.isNotEmpty) ...[
                    const Divider(height: 1, color: AppColors.border),
                    for (final h in guaranteeHolds)
                      DetailRow.aligned(
                        label: 'ติดค้ำประกัน',
                        value:
                            '฿${formatCurrency(h.amount ?? 0)} (สัญญา ${h.lcontId})',
                      ),
                  ],

                  const Gap(26),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// รายละเอียดหุ้น 1 รายการ (1 shr_no) — โชว์เฉพาะ field ที่มีค่า
class _ShareDetailFields extends StatelessWidget {
  final MemberShareItem share;

  const _ShareDetailFields({required this.share});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        DetailRow.aligned(label: 'เลขที่หุ้น', value: share.shareNoFormatted),
        DetailRow.aligned(
          label: 'จำนวนหุ้นสะสม',
          value: share.shrSumQty != null ? '${share.shrSumQty} หุ้น' : '-',
        ),
        DetailRow.aligned(
          label: 'มูลค่ารวม',
          value: share.shrSumBth != null
              ? '฿${formatCurrency(share.shrSumBth!)}'
              : '-',
        ),

        if (share.shrBthNopay != null)
          DetailRow.aligned(
            label: 'ยังไม่ชำระ',
            value: '฿${formatCurrency(share.shrBthNopay!)}',
          ),
        // if (share.shrSumShrPrvyear != null)
        //   DetailRow.aligned(
        //     label: 'หุ้นสะสมปีก่อน',
        //     value: '${share.shrSumShrPrvyear} หุ้น',
        //   ),
        if (share.shrSumBthOld != null)
          DetailRow.aligned(
            label: 'มูลค่าสะสมปีก่อน',
            value: '฿${formatCurrency(share.shrSumBthOld!)}',
          ),
        if (share.recDate != null)
          DetailRow.aligned(
            label: 'ทำรายการล่าสุด',
            value: formatThaiDate(share.recDate!),
          ),
        if (share.shrEndDate != null)
          DetailRow.aligned(
            label: 'ปิดบัญชีหุ้นเมื่อ',
            value: formatThaiDate(share.shrEndDate!),
          ),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            SizedBox(
              width: 120,
              child: Text(
                'QR Code บัญชีหุ้น',
                style: AppTextStyles.s12.copyWith(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            InkWell(
              onTap: () async {
                _openQrPage(context);
              },
              child: Row(
                children: [
                  Text(
                    'แตะเพื่อดู',
                    textAlign: TextAlign.right,
                    style: AppTextStyles.s14.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Icon(Icons.chevron_right, size: 20, color: AppColors.primary),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _openQrPage(BuildContext context) {
    showQrComingSoon(context);
    Navigator.of(context).pop(); // ปิด bottom sheet
  }
}

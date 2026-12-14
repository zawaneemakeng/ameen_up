import 'dart:io';
import 'dart:typed_data';
import 'dart:ui';

import 'package:ameenx/core/theme/app_colors.dart';
import 'package:ameenx/core/theme/app_text_styles.dart';
import 'package:ameenx/core/utils/number_format.dart';
import 'package:ameenx/core/utils/thai_date_utils.dart';
import 'package:ameenx/data/models/loan_payment_models.dart';
import 'package:ameenx/widget/app_snackbar.dart';
import 'package:ameenx/widget/receipt_slip.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:gal/gal.dart';
import 'package:gap/gap.dart';
import 'package:share_plus/share_plus.dart';

class LoanPaymentReceiptPage extends StatelessWidget {
  final LoanPaymentItem item;

  /// เลขที่สัญญา — ไม่ได้อยู่ในแต่ละงวด ต้องรับมาจากหน้าที่เปิด
  final String lcontId;

  final String? memberName;
  final String? memberNo;

  LoanPaymentReceiptPage({
    super.key,
    required this.item,
    required this.lcontId,
    this.memberName,
    this.memberNo,
  });

  final GlobalKey _slipKey = GlobalKey();

  String get _fileName => 'loan_receipt_${item.lregRecno ?? lcontId}';

  Future<Uint8List?> _capture() async {
    final boundary =
        _slipKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    if (boundary == null) return null;
    final image = await boundary.toImage(pixelRatio: 3.0);
    final data = await image.toByteData(format: ImageByteFormat.png);
    return data?.buffer.asUint8List();
  }

  Future<void> _saveToGallery(BuildContext context) async {
    try {
      if (!await Gal.hasAccess(toAlbum: true)) {
        await Gal.requestAccess(toAlbum: true);
      }
      final bytes = await _capture();
      if (bytes == null) return;
      await Gal.putImageBytes(bytes, name: _fileName, album: 'AmeenX');
      if (!context.mounted) return;
      showAppSnackBar(
        context,
        message: 'บันทึกใบเสร็จลงคลังภาพแล้ว',
        type: AppSnackBarType.success,
      );
    } catch (_) {
      if (!context.mounted) return;
      showAppSnackBar(
        context,
        message: 'บันทึกไม่สำเร็จ กรุณาลองใหม่',
        type: AppSnackBarType.error,
      );
    }
  }

  Future<void> _share(BuildContext context) async {
    try {
      final bytes = await _capture();
      if (bytes == null) return;
      final dir = await Directory.systemTemp.createTemp();
      final file = File('${dir.path}/$_fileName.png');
      await file.writeAsBytes(bytes);
      await SharePlus.instance.share(
        ShareParams(files: [XFile(file.path, mimeType: 'image/png')]),
      );
    } catch (_) {
      if (!context.mounted) return;
      showAppSnackBar(
        context,
        message: 'แชร์ไม่สำเร็จ กรุณาลองใหม่',
        type: AppSnackBarType.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        centerTitle: true,
        title: const Text('ใบเสร็จรับเงิน'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 380),
            child: ReceiptSlipPaper(
              captureKey: _slipKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Gap(4),
                  Text(
                    'สหกรณ์ออมทรัพย์ อัล-อะมีน จำกัด',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.s14.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const Gap(2),
                  Text(
                    'ใบเสร็จรับเงิน (อย่างย่อ)',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.s12.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),

                  const ReceiptSlipDivider(),

                  ReceiptSlipRow(
                    label: 'เลขที่ใบเสร็จ',
                    value: item.lregRecno ?? '-',
                  ),
                  ReceiptSlipRow(
                    label: 'วันที่',
                    value: item.lpdDate == null
                        ? '-'
                        : '${ThaiDateUtils.formatDateShort(item.lpdDate!)} '
                              '${ThaiDateUtils.formatTime(item.lpdDate!)}',
                  ),
                  ReceiptSlipRow(label: 'เลขที่สัญญา', value: lcontId),
                  if (item.brName != null || (item.brNo?.isNotEmpty ?? false))
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'สาขา',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.s12.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const Gap(12),
                        Flexible(
                          child: Text(
                            item.brName ?? 'สาขา ${item.brNo}',
                            textAlign: TextAlign.right,
                            softWrap: false,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.s12.copyWith(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w600,
                              // ตัวเลขในสลิปต้องเรียงคอลัมน์ตรงกัน ไม่งั้นอ่านยอดเทียบกันยาก
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),

                  const ReceiptSlipDivider(),

                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          'ชำระสินเชื่อประจำงวด',
                          style: AppTextStyles.s13.copyWith(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const Gap(12),
                      ReceiptSlipAmount(
                        item.sumSal,
                        style: AppTextStyles.s13.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),

                  // แยกให้เห็นว่ายอดงวดนี้ถูกตัดเป็นเงินต้นเท่าไร กำไรเท่าไร — ค่ามาจาก
                  // lpd_sal / lpd_inte ของระบบหลักตรงๆ ไม่ได้คำนวณในแอป และโชว์เฉพาะ
                  // ที่ระบบส่งมา (ใบเก่าบางใบไม่มีสองค่านี้) ไม่งั้นจะได้ '-' คาสลิป
                  if (item.lpdSal != null)
                    ReceiptSlipRow(
                      label: 'ชำระเงินต้น',
                      value: _baht(item.lpdSal),
                    ),
                  if (item.lpdInte != null)
                    ReceiptSlipRow(
                      label: 'ชำระกำไร',
                      value: _baht(item.lpdInte),
                    ),

                  const ReceiptSlipDivider(),

                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'ยอดสุทธิ',
                          style: AppTextStyles.s14.copyWith(
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      ReceiptSlipAmount(
                        item.sumSal,
                        style: AppTextStyles.s14.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),

                  if (item.lcontBalAmount != null) ...[
                    const ReceiptSlipDivider(),
                    ReceiptSlipRow(
                      label: 'ยอดคงเหลือหลังชำระ',
                      value: _baht(item.lcontBalAmount),
                    ),
                  ],

                  if (memberName != null || memberNo != null) ...[
                    const ReceiptSlipDivider(),
                    if (memberName != null)
                      ReceiptSlipRow(label: 'สมาชิก', value: 'คุณ$memberName'),
                    if (memberNo != null)
                      ReceiptSlipRow(label: 'เลขที่สมาชิก', value: memberNo!),
                  ],

                  const ReceiptSlipDivider(),

                  Text(
                    'เอกสารนี้ออกจากระบบอิเล็กทรอนิกส์\nไม่ต้องมีลายมือชื่อ',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.s12.copyWith(
                      color: AppColors.textSecondary,
                      height: 1.5,
                    ),
                  ),
                  const Gap(4),
                ],
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Row(
          spacing: 12,
          children: [
            Expanded(
              child: FilledButton.icon(
                onPressed: () => _saveToGallery(context),
                icon: const Icon(Icons.download_rounded, size: 20),
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, 52),
                  backgroundColor: Colors.transparent,
                  foregroundColor: AppColors.textPrimary,
                  side: const BorderSide(color: AppColors.border),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                label: const Text('บันทึกรูป'),
              ),
            ),
            Expanded(
              child: FilledButton.icon(
                onPressed: () => _share(context),
                icon: const Icon(Icons.ios_share_rounded, size: 20),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                label: const Text('แชร์'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String _baht(double? value) =>
    value == null ? '-' : '฿${formatter.format(value)}';

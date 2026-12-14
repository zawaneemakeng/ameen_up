import 'package:ameenx/core/theme/app_colors.dart';
import 'package:ameenx/core/theme/app_text_styles.dart';
import 'package:ameenx/core/utils/number_format.dart';
import 'package:ameenx/core/utils/thai_date_utils.dart';
import 'package:ameenx/widget/receipt_slip.dart';
import 'package:ameenx/data/models/share_payment_models.dart';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui';

import 'package:ameenx/widget/app_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:gal/gal.dart';
import 'package:share_plus/share_plus.dart';
import 'package:gap/gap.dart';

class SharePaymentReceiptPage extends StatelessWidget {
  final SharePaymentItem item;

  final String? memberName;

  final String? memberNo;

  SharePaymentReceiptPage({
    super.key,
    required this.item,
    this.memberName,
    this.memberNo,
  });

  final GlobalKey _slipKey = GlobalKey();

  String get _fileName => 'receipt_${item.slipNo}';

  String _period(SharePaymentItem i) {
    final ce = int.tryParse(i.tmpYear);
    return '${i.tmpMonth}/${ce == null ? i.tmpYear : ce + 543}';
  }

  Future<Uint8List?> _capture() async {
    final boundary =
        _slipKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    if (boundary == null) return null;
    // 3.0 ให้คมพอส่งต่อ/ปริ้นได้ ไม่ใช่ภาพเบลอตามความละเอียดจอ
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
      // ระบุ mimeType เอง ไม่งั้น iOS มองเป็นไฟล์ก้อนหนึ่ง แล้วไม่โชว์ปลายทางรูปภาพ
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
            // สลิปกระดาษจริงแคบ ไม่ยืดเต็มจอบนแท็บเล็ต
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

                  ReceiptSlipRow(label: 'เลขที่ใบเสร็จ', value: item.slipNo),
                  ReceiptSlipRow(
                    label: 'วันที่',
                    value: item.tmpDateRec == null
                        ? '-'
                        : '${ThaiDateUtils.formatDateShort(item.tmpDateRec!)} '
                              '${ThaiDateUtils.formatTime(item.tmpDateRec!)}',
                  ),
                  ReceiptSlipRow(
                    label: 'ประจำเดือน',
                    // API ส่ง tmp_year เป็น ค.ศ. เสมอ (ดู docstring ใน share_payment_model.py)
                    // ⚠️ tryParse แล้วใส่ ! จะ crash ถ้าปีไม่ใช่ตัวเลข — ตกกลับไปโชว์ค่าดิบดีกว่า
                    value: _period(item),
                  ),
                  if (item.brName != null || item.brNo.isNotEmpty)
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

                  // บรรทัดรายการ — ทรงเดียวกับสลิปร้านค้า: ชื่อรายการซ้าย จำนวนเงินขวา
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'ค่าหุ้นรายเดือน',
                              style: AppTextStyles.s13.copyWith(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            if (item.tmpShareQty != null)
                              Text(
                                '${item.tmpShareQty} หุ้น',
                                style: AppTextStyles.s12.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                          ],
                        ),
                      ),
                      const Gap(12),
                      ReceiptSlipAmount(
                        item.tmpShareBht,
                        style: AppTextStyles.s13.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),

                  const ReceiptSlipDivider(),

                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'ยอดสุทธิ',
                          style: AppTextStyles.s13.copyWith(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      ReceiptSlipAmount(
                        item.tmpShareBht,
                        style: AppTextStyles.s14.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),

                  if (item.shrSumBth != null) ...[
                    const ReceiptSlipDivider(),
                    ReceiptSlipRow(
                      label: 'หุ้นสะสมหลังรายการ',
                      value: '฿${formatter.format(item.shrSumBth!)}',
                    ),
                  ],

                  if (memberName != null || memberNo != null) ...[
                    const ReceiptSlipDivider(),
                    if (memberName != null)
                      ReceiptSlipRow(label: 'สมาชิก', value: 'คุณ$memberName'),
                    if (memberNo != null)
                      // ไม่ปิดบังเลขในหน้านี้โดยตั้งใจ — ใบเสร็จต้องอ้างอิงได้เต็มเลข
                      // (ต่างจาก setting_page / member_detail_page ที่ใช้ MaskUtil)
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
      // ปุ่มอยู่นอกกรอบ capture โดยตั้งใจ รูปที่บันทึก/แชร์จะได้ไม่ติดปุ่มไปด้วย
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

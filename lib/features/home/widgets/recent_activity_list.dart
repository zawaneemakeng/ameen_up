import 'package:ameenx/core/theme/app_colors.dart';
import 'package:ameenx/core/theme/app_text_styles.dart';
import 'package:ameenx/core/utils/account_no_format.dart';
import 'package:ameenx/core/utils/number_format.dart';
import 'package:ameenx/core/utils/text_mask.dart';
import 'package:ameenx/core/utils/thai_date_utils.dart';
import 'package:ameenx/data/models/recent_activity_models.dart';
import 'package:ameenx/data/models/share_payment_models.dart';
import 'package:ameenx/features/share/page/share_payment_page.dart';
import 'package:ameenx/widget/app_snackbar.dart';
import 'package:ameenx/widget/transaction_receipt_sheet.dart';
import 'package:flutter/material.dart';

/// จัดกลุ่ม + แสดงรายการกิจกรรมล่าสุด ใช้ร่วมกันทั้งหน้า home และหน้า "ดูทั้งหมด"
class RecentActivityList extends StatelessWidget {
  final List<RecentActivityItem> items;

  /// จำกัดจำนวนรายการที่แสดง (นับจากบนสุด/ล่าสุดสุด) — null = แสดงทั้งหมด
  final int? limit;

  const RecentActivityList(this.items, {super.key, this.limit});

  DateTime? _dateKey(RecentActivityItem item) {
    final d = item.date;
    if (d == null) return null;
    final local = d.toLocal();
    return DateTime(local.year, local.month, local.day);
  }

  String _groupLabel(DateTime? key) {
    if (key == null) return 'ไม่ทราบวันที่';

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    if (key == today) return 'วันนี้';

    final yesterday = today.subtract(const Duration(days: 1));
    if (key == yesterday) return 'เมื่อวาน';

    final buddhistYear2Digit = (key.year + 543) % 100;
    return '${key.day} ${thaiMonthShort[key.month - 1]} ${buddhistYear2Digit.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final visibleItems = limit == null ? items : items.take(limit!).toList();

    // จัดกลุ่มแบบรักษาลำดับเดิม ใช้ list ของ (key, items) แทน Map
    final groups = <(DateTime?, List<RecentActivityItem>)>[];
    for (final item in visibleItems) {
      final key = _dateKey(item);
      if (groups.isNotEmpty && groups.last.$1 == key) {
        groups.last.$2.add(item);
      } else {
        groups.add((key, [item]));
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (index, group) in groups.indexed) ...[
          // เส้นคั่นก่อนวันถัดไป — กลุ่มแรกไม่มี ไม่งั้นจะมีเส้นลอยบนสุดของลิสต์
          if (index > 0) ...[
            const Divider(height: 0.6, color: AppColors.divider),
            const SizedBox(height: 12),
          ],
          Text(
            _groupLabel(group.$1),
            style: AppTextStyles.s14.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
          ...group.$2.map((item) => RecentActivityTile(item)),
        ],
      ],
    );
  }
}

String? _maskedReference(RecentActivityItem item) {
  final ref = item.reference;
  if (ref == null || ref.isEmpty) return null;

  switch (item.category) {
    case RecentActivityCategory.loan:
      return ref; // สินเชื่อ ไม่ต้อง mask
    case RecentActivityCategory.account:
      return MaskUtil.accountNo(ref);
    case RecentActivityCategory.share:
      // full_mem_no 10 หลัก = เลขที่บัญชีหุ้น ขีดแบบเดียวกับหน้าหุ้น/หน้า QR
      return ShareNoFormat.format(ref);
    default:
      return ref;
  }
}

String _partyLabel(RecentActivityItem item) => switch (item.category) {
  RecentActivityCategory.account => 'บัญชี',
  RecentActivityCategory.share => 'สมาชิก',
  RecentActivityCategory.loan => 'สัญญาสินเชื่อ',
  _ => 'อ้างอิง',
};

/// สีของยอดเงิน — ต้องใช้ตัวเดียวกันทั้งในแถวและใน sheet ไม่งั้นกดแล้วสีเปลี่ยน
Color _amountColor(RecentActivityItem item) {
  final amount = item.amount;
  if (amount == null) return AppColors.textSecondary;

  switch (item.category) {
    case RecentActivityCategory.account:
      return amount < 0 ? AppColors.withdraw : AppColors.deposit;
    case RecentActivityCategory.share:
      return AppColors.textSecondary;
    default:
      return AppColors.warning; // loan และ unknown
  }
}

/// null = ไม่มียอดให้แสดง — เฉพาะหมวดบัญชีที่มีเครื่องหมาย +/- (ฝาก/ถอน)
String? _amountText(RecentActivityItem item) {
  final amount = item.amount;
  if (amount == null) return null;

  final value = '฿${formatter.format(amount.abs())}';
  if (item.category != RecentActivityCategory.account) return value;
  return '${amount < 0 ? '-' : '+'}$value';
}

/// แถวเดียว 1 รายการในลิสต์ แตะที่ไหนก็ได้เพื่อเปิด bottom sheet แสดงรายละเอียดเต็ม
class RecentActivityTile extends StatelessWidget {
  final RecentActivityItem item;
  const RecentActivityTile(this.item, {super.key});

  @override
  Widget build(BuildContext context) {
    final maskedRef = _maskedReference(item);
    final amountColor = _amountColor(item);
    final amountText = _amountText(item);

    final timeAboveLabel = item.date != null
        ? '${item.date!.toLocal().hour.toString().padLeft(2, '0')}:${item.date!.toLocal().minute.toString().padLeft(2, '0')} น.'
        : null;

    return InkWell(
      onTap: () => _showDetailSheet(context),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                spacing: 4.0,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.label,
                    style: AppTextStyles.s14.copyWith(
                      fontWeight: FontWeight.w500,
                      color: AppColors.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (maskedRef != null)
                    Text(
                      maskedRef,
                      style: AppTextStyles.s12.copyWith(
                        fontWeight: FontWeight.w500,
                        color: AppColors.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (timeAboveLabel != null) ...[
                  Text(
                    timeAboveLabel,
                    style: AppTextStyles.s12.copyWith(
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                ],
                if (amountText != null)
                  Text(
                    amountText,
                    style: AppTextStyles.s12.copyWith(
                      fontWeight: FontWeight.w600,
                      color: amountColor,
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 4),
            Icon(
              Icons.keyboard_arrow_down,
              size: 22,
              color: Colors.grey.shade400,
            ),
          ],
        ),
      ),
    );
  }

  void _showDetailSheet(BuildContext context) {
    // หุ้น: เปิด sheet เดียวกับหน้าประวัติหุ้น (_SharePaymentReceiptSheet เดิม
    // ที่ตอนนี้แยกออกมาเป็น showSharePaymentReceiptSheet ให้เรียกร่วมกันได้)
    if (item.category == RecentActivityCategory.share) {
      _openShareReceipt(context);
      return;
    }

    showTransactionReceiptSheet(context, rows: _receiptRows());
  }

  void _openShareReceipt(BuildContext context) {
    // field พวกนี้มาจาก backend เฉพาะหมวดหุ้น — null ได้ถ้า API ยังไม่ deploy
    // เวอร์ชันที่ส่งมาด้วย (ดู recent_activity_service.py) กันไว้ไม่ให้ crash
    if (item.shareSlipNo == null ||
        item.shareTmpYear == null ||
        item.shareTmpMonth == null) {
      showAppSnackBar(
        context,
        message: 'ไม่สามารถเปิดใบเสร็จได้ กรุณาลองใหม่อีกครั้ง',
        type: AppSnackBarType.error,
      );
      return;
    }

    showSharePaymentReceiptSheet(
      context,
      item: SharePaymentItem(
        slipNo: item.shareSlipNo!,
        tmpYear: item.shareTmpYear!,
        tmpMonth: item.shareTmpMonth!,
        tmpShareQty: item.shareQty,
        tmpShareBht: item.amount,
        tmpDateRec: item.date,
        shrSumBth: item.balance,
        brNo: item.shareBrNo ?? '',
        brName: item.shareBrName,
      ),
    );
  }

  /// เรียงลำดับเดียวกับใบเสร็จในหน้าความเคลื่อนไหวบัญชี
  /// balance/detail มีเฉพาะหมวดบัญชี หมวดอื่น backend ส่ง null มาแถวจึงหายไปเอง
  List<ReceiptRow> _receiptRows() {
    final date = item.date?.toLocal();

    return [
      ReceiptRow(
        'จำนวนเงิน',
        _amountText(item) ?? '-',
        valueColor: _amountColor(item),
      ),
      ReceiptRow('ประเภท', item.label),
      if (item.balance != null)
        ReceiptRow('คงเหลือ', '฿${formatter.format(item.balance!)}'),
      if (date != null)
        ReceiptRow(
          'วันที่ทำรายการ',
          '${ThaiDateUtils.formatDateFull(date)} ${ThaiDateUtils.formatTime(date)}',
        ),
      // ต่างจากใบเสร็จในหน้าบัญชีตรงนี้ — ที่นั่นรู้อยู่แล้วว่าเป็นบัญชีไหน
      // แต่หน้าแรกรวมทุกบัญชี/ทุกสัญญาไว้ด้วยกัน จึงต้องบอกว่ารายการนี้ของอะไร
      if (item.reference != null)
        ReceiptRow(_partyLabel(item), item.reference!),
      if (item.detail != null && item.detail!.isNotEmpty)
        ReceiptRow('รายละเอียด', item.detail!),
    ];
  }
}

/// การ์ด error กลาง มีปุ่ม "ลองใหม่" ใช้ร่วมกันได้ทั้ง home section และหน้าดูทั้งหมด
class RecentActivityErrorCard extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const RecentActivityErrorCard({
    super.key,
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.transparent,
              foregroundColor: Theme.of(context).colorScheme.primary,
              minimumSize: const Size(0, 52),
            ),
            onPressed: onRetry,
            child: const Text('ลองใหม่'),
          ),
        ],
      ),
    );
  }
}

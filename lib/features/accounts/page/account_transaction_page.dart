import 'package:ameenx/core/router/app_routes.dart';
import 'package:ameenx/core/theme/app_colors.dart';
import 'package:ameenx/core/theme/app_text_styles.dart';
import 'package:ameenx/core/utils/format_currency.dart';
import 'package:ameenx/core/utils/thai_date_utils.dart';
import 'package:ameenx/data/models/nobook_transaction_models.dart';
import 'package:ameenx/features/accounts/bloc/nobook_transaction_cubit.dart';
import 'package:ameenx/widget/app_refresh.dart';
import 'package:ameenx/widget/month_selector.dart';
import 'package:ameenx/widget/skeleton/account_transaction_skeleton.dart';
import 'package:ameenx/widget/transaction_receipt_sheet.dart';
import 'package:ameenx/widget/error_view.dart';
import 'package:ameenx/core/utils/number_format.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';

class AccountTransactionPage extends StatelessWidget {
  final String accountNo;
  const AccountTransactionPage({super.key, required this.accountNo});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          getIt<AccountTransactionCubit>()..load(accountNo: accountNo),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: AccountTransactionView(accountNo: accountNo),
      ),
    );
  }
}

class AccountTransactionView extends StatelessWidget {
  final String accountNo;

  /// สิ่งที่หน้าที่ครอบอยู่อยากโหลดใหม่พร้อมกันตอนผู้ใช้ดึงรีเฟรช
  /// (หน้าบัญชีของฉันส่งการโหลดยอดเงินในการ์ดมา — ไม่งั้นลิสต์อัปเดตแต่ยอดค้างของเก่า)
  final Future<void> Function()? onRefreshExtra;

  const AccountTransactionView({
    super.key,
    required this.accountNo,
    this.onRefreshExtra,
  });

  Future<void> _refresh(BuildContext context, int year, int month) {
    return Future.wait([
      context.read<AccountTransactionCubit>().load(
        accountNo: accountNo,
        year: year,
        month: month,
      ),
      if (onRefreshExtra != null) onRefreshExtra!(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AccountTransactionCubit, AccountTransactionState>(
      listener: (context, state) {
        if (state is AccountTransactionFailure && state.needsStepUp) {
          _handleStepUpRequired(context, state.year, state.month);
        }
      },
      builder: (context, state) {
        final currentMonth = switch (state) {
          AccountTransactionLoading(:final month) => month,
          AccountTransactionLoaded(:final month) => month,
          AccountTransactionFailure(:final month) => month,
          _ => DateTime.now().month,
        };
        final currentYear = switch (state) {
          AccountTransactionLoading(:final year) => year,
          AccountTransactionLoaded(:final year) => year,
          AccountTransactionFailure(:final year) => year,
          _ => DateTime.now().year,
        };

        return Column(
          children: [
            MonthSelector(
              title: 'ประวัติการทำรายการ',
              selectedMonth: currentMonth,
              onChanged: (month) => context
                  .read<AccountTransactionCubit>()
                  .load(accountNo: accountNo, year: currentYear, month: month),
            ),
            Expanded(
              child: switch (state) {
                AccountTransactionLoading() || AccountTransactionInitial() =>
                  const AccountTransactionSkeleton(),

                AccountTransactionLoaded(:final items) => AppRefresh(
                  onRefresh: () => _refresh(context, currentYear, currentMonth),
                  child: TransactionListView(items),
                ),

                AccountTransactionFailure(:final message, :final needsStepUp) =>
                  needsStepUp
                      ? const AccountTransactionSkeleton()
                      : ErrorView(
                          message: message,
                          onRetry: () =>
                              context.read<AccountTransactionCubit>().load(
                                accountNo: accountNo,
                                year: currentYear,
                                month: currentMonth,
                              ),
                        ),
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> _handleStepUpRequired(
    BuildContext context,
    int year,
    int month,
  ) async {
    final stepUpSuccess = await context.push<bool>(AppRoutes.pinEntry);
    if (!context.mounted) return;

    if (stepUpSuccess == true) {
      context.read<AccountTransactionCubit>().load(
        accountNo: accountNo,
        year: year,
        month: month,
      );
    } else {
      context.pop();
    }
  }
}

class TransactionListView extends StatelessWidget {
  final List<AccountTransactionItem> items;
  const TransactionListView(this.items, {super.key});

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return AppRefreshFill(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 14,
            children: [
              Image.asset('assets/image/empty-box.png', width: 80, height: 80),
              Text(
                'เดือนนี้ยังไม่มีรายการนะ',
                style: AppTextStyles.s14.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              Gap(50),
            ],
          ),
        ),
      );
    }

    // รายการที่ไม่มีวันที่ ไปกองท้ายสุด, ที่เหลือเรียงล่าสุดก่อน (ใหม่ -> เก่า)
    final withDate = items.where((e) => e.currDate != null).toList()
      ..sort((a, b) => b.currDate!.compareTo(a.currDate!));
    final withoutDate = items.where((e) => e.currDate == null).toList();

    // group ตามวัน (key เรียงตามลำดับที่เจอ เพราะ withDate sort ไว้แล้ว)
    final Map<String, List<AccountTransactionItem>> grouped = {};
    for (final item in withDate) {
      final key = ThaiDateUtils.dateKey(item.currDate!);
      grouped.putIfAbsent(key, () => []).add(item);
    }

    final groupKeys = grouped.keys.toList();

    return ListView.builder(
      padding: EdgeInsets.fromLTRB(
        10,
        10,
        10,
        120 + MediaQuery.paddingOf(context).bottom,
      ),
      itemCount: groupKeys.length + (withoutDate.isEmpty ? 0 : 1),
      itemBuilder: (context, index) {
        // กลุ่มที่ไม่มีวันที่ ไว้ท้ายสุด
        if (index == groupKeys.length) {
          return _TransactionDateGroupSection(
            label: 'ไม่ระบุวันที่',
            items: withoutDate,
            // มีกลุ่มวันที่มาก่อนเสมอถ้ามาถึงตรงนี้ (index > 0)
            showDivider: index > 0,
          );
        }

        final key = groupKeys[index];
        final groupItems = grouped[key]!;
        final label = ThaiDateUtils.dateGroupLabel(groupItems.first.currDate!);

        return _TransactionDateGroupSection(
          label: label,
          items: groupItems,
          // เส้นคั่นก่อนวันถัดไป — กลุ่มแรกไม่ต้องมี ไม่งั้นจะมีเส้นลอยใต้หัวข้อ
          showDivider: index > 0,
        );
      },
    );
  }
}

class _TransactionDateGroupSection extends StatelessWidget {
  final String label;
  final List<AccountTransactionItem> items;

  /// เส้นคั่นเหนือหัวข้อวันที่ — แยกวันออกจากกันเวลาวันหนึ่งมีหลายรายการ
  /// ปิดไว้สำหรับกลุ่มแรกเพื่อไม่ให้มีเส้นลอยอยู่บนสุดของ list
  final bool showDivider;

  const _TransactionDateGroupSection({
    required this.label,
    required this.items,
    this.showDivider = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (showDivider) ...[
            const Divider(height: 0.6, color: AppColors.divider),
            const SizedBox(height: 12),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 4),
          for (final item in items) ...[
            _TransactionCard(item),
            const SizedBox(height: 4),
          ],
        ],
      ),
    );
  }
}

/// กดแล้วเปิด bottom sheet "รายละเอียดรายการ" — สไตล์เดียวกับหน้าชำระหุ้น/สินเชื่อ
class _TransactionCard extends StatelessWidget {
  final AccountTransactionItem item;
  const _TransactionCard(this.item);

  @override
  Widget build(BuildContext context) {
    final isDeposit = item.isDeposit;
    final amountColor = isDeposit ? Colors.green.shade700 : Colors.red.shade700;
    final amountPrefix = isDeposit ? '+' : '-';
    final amountValue = item.amount.abs();

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => _showReceiptSheet(context),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Text(
              item.label,
              style: AppTextStyles.s14.copyWith(
                fontWeight: FontWeight.w500,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (item.currDate != null) ...[
                const SizedBox(height: 2),
                Text(
                  ThaiDateUtils.formatTime(item.currDate!),
                  style: AppTextStyles.s12.copyWith(
                    color: Colors.grey.shade600,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
              Text(
                '$amountPrefix฿${formatter.format(amountValue)}',
                style: AppTextStyles.s14.copyWith(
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
            color: AppColors.textSecondary,
          ),
        ],
      ),
    );
  }

  void _showReceiptSheet(BuildContext context) {
    final isDeposit = item.isDeposit;
    final amountColor = isDeposit ? Colors.green.shade700 : Colors.red.shade700;
    final amountPrefix = isDeposit ? '+' : '-';

    showTransactionReceiptSheet(
      context,
      rows: [
        ReceiptRow(
          'จำนวนเงิน',
          '$amountPrefix฿${formatter.format(item.amount.abs())}',
          valueColor: amountColor,
        ),
        ReceiptRow('ประเภท', item.label),
        if (item.nBalance != null)
          ReceiptRow('คงเหลือ', '฿${formatter.format(item.nBalance!)}'),
        // curr_date เป็น nullable ในโมเดล — ของเดิม `!` ตรงนี้ทำให้จอขาวถ้าเจอแถวที่ไม่มีวันที่
        if (item.currDate != null)
          ReceiptRow(
            'วันที่ทำรายการ',
            '${ThaiDateUtils.formatDateFull(item.currDate!)} '
                '${ThaiDateUtils.formatTime(item.currDate!)}',
          ),
        if (item.nobookCause != null && item.nobookCause!.isNotEmpty)
          ReceiptRow('รายละเอียด', item.nobookCause!),
      ],
    );
  }
}

class TransactionTile extends StatelessWidget {
  final AccountTransactionItem item;
  const TransactionTile(this.item, {super.key});

  @override
  Widget build(BuildContext context) {
    final isDeposit = item.isDeposit;
    final amountColor = isDeposit ? Colors.green.shade700 : Colors.red.shade700;
    final amountPrefix = isDeposit ? '+' : '-';
    final amountValue = item.amount.abs();

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  // ใช้ item.label ตรงๆ แทนคำนวณเอง
                  item.label,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                if (item.currDate != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    item.currDate!.toLocal().toString().split(' ').first,
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                  ),
                ],
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '$amountPrefix฿${formatter.format(amountValue)}',
                style: TextStyle(
                  color: amountColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
              if (item.nBalance != null) ...[
                const SizedBox(height: 4),
                Text(
                  'คงเหลือ ฿${numberFormatter.format(item.nBalance)}',
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 11),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

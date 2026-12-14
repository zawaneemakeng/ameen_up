import 'package:ameenx/core/theme/app_colors.dart';
import 'package:ameenx/core/theme/app_text_styles.dart';
import 'package:ameenx/core/utils/thai_date_utils.dart';
import 'package:flutter/material.dart';

class MonthSelector extends StatelessWidget {
  final String title;
  final int selectedMonth;
  final ValueChanged<int> onChanged;
  const MonthSelector({
    super.key,
    required this.title,
    required this.selectedMonth,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: AppTextStyles.s16.copyWith(fontWeight: FontWeight.w600),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: () => _openMonthPicker(context),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    ' ${thaiMonthFull[selectedMonth - 1]}',
                    maxLines: 1,
                    softWrap: false,
                    style: const TextStyle(
                      fontWeight: FontWeight.w400,
                      color: AppColors.primary,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(width: 2),
                  const Icon(
                    Icons.keyboard_arrow_down,
                    size: 24,
                    color: AppColors.primary,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openMonthPicker(BuildContext context) async {
    // ⚠️ limit ไว้แค่ ม.ค. -> เดือนปัจจุบัน ของปีนี้ เหมือนของเดิม
    final currentMonth = DateTime.now().month;
    final months = List.generate(currentMonth, (i) => i + 1);

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.35),
      elevation: 0,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) {
        return _MonthWheelSheet(
          months: months,
          selectedMonth: selectedMonth,
          onConfirm: (month) {
            onChanged(month);
            Navigator.pop(sheetContext);
          },
        );
      },
    );
  }
}

class _MonthWheelSheet extends StatefulWidget {
  final List<int> months;
  final int selectedMonth;
  final ValueChanged<int> onConfirm;

  const _MonthWheelSheet({
    required this.months,
    required this.selectedMonth,
    required this.onConfirm,
  });

  @override
  State<_MonthWheelSheet> createState() => _MonthWheelSheetState();
}

class _MonthWheelSheetState extends State<_MonthWheelSheet> {
  late FixedExtentScrollController _controller;
  late int tempSelected;

  @override
  void initState() {
    super.initState();
    tempSelected = widget.selectedMonth;
    final initialIndex = widget.months
        .indexOf(widget.selectedMonth)
        .clamp(0, widget.months.length - 1);
    _controller = FixedExtentScrollController(initialItem: initialIndex);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 32),
      child: Material(
        color: Colors.white,
        elevation: 8,
        shadowColor: Colors.black.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      foregroundColor: Theme.of(context).colorScheme.primary,
                      minimumSize: const Size(0, 52),
                    ),
                    onPressed: () => Navigator.pop(context),
                    child: const Text(
                      'ยกเลิก',
                      style: TextStyle(color: Colors.grey, fontSize: 16),
                    ),
                  ),
                  const Text(
                    'เลือกเดือน',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                  ),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      foregroundColor: Theme.of(context).colorScheme.primary,
                      minimumSize: const Size(0, 52),
                    ),
                    onPressed: () => widget.onConfirm(tempSelected),
                    child: const Text(
                      'ตกลง',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Wheel
            SizedBox(
              height: 180,
              child: Stack(
                children: [
                  Center(
                    child: Container(
                      height: 46,
                      margin: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  ListWheelScrollView.useDelegate(
                    controller: _controller,
                    itemExtent: 50,
                    perspective: 0.005,
                    diameterRatio: 1.2,
                    physics: const FixedExtentScrollPhysics(),
                    onSelectedItemChanged: (index) {
                      setState(() {
                        tempSelected = widget.months[index];
                      });
                    },
                    childDelegate: ListWheelChildBuilderDelegate(
                      builder: (context, index) {
                        if (index < 0 || index >= widget.months.length) {
                          return null;
                        }

                        final month = widget.months[index];
                        final isSelected = month == tempSelected;

                        return Center(
                          child: Text(
                            thaiMonthFull[month -
                                1], // ✅ เปลี่ยนจาก thaiMonthShort เป็นชื่อเต็ม
                            style: AppTextStyles.s18.copyWith(
                              color: isSelected
                                  ? AppColors.primary
                                  : AppColors.textPrimary,
                              fontWeight: isSelected
                                  ? FontWeight.w600
                                  : FontWeight.w500,
                            ),
                          ),
                        );
                      },
                      childCount: widget.months.length,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

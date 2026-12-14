import 'package:ameenx/core/theme/app_colors.dart';
import 'package:ameenx/core/theme/app_text_styles.dart';
import 'package:ameenx/core/utils/thai_date_utils.dart';
import 'package:ameenx/widget/select_date_sheet/year_selector.dart';
import 'package:flutter/material.dart';

class MonthYearSelector extends StatelessWidget {
  final String title;
  final int selectedYear;
  final int selectedMonth;
  final void Function(int year, int month) onChanged;

  const MonthYearSelector({
    super.key,
    required this.title,
    required this.selectedYear,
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
            onTap: () => _openPicker(context),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    // แสดงแบบ "ก.ค. 69" ตามที่ขอ — ชื่อเดือนย่อไทย + พ.ศ. 2 หลัก
                    '${thaiMonthFull[selectedMonth - 1]} ${(toBuddhistYear(selectedYear) % 100).toString().padLeft(2, '0')}',
                    maxLines: 1,
                    softWrap: false,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                      fontSize: 18,
                    ),
                  ),
                  const SizedBox(width: 2),
                  const Icon(
                    Icons.keyboard_arrow_down,
                    size: 24,
                    color: AppColors.textPrimary,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openPicker(BuildContext context) async {
    final now = DateTime.now();
    final years = List.generate(5, (i) => now.year - i); // ย้อนหลัง 5 ปี

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.35),
      elevation: 0,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) {
        return _MonthYearWheelSheet(
          years: years,
          selectedYear: selectedYear,
          selectedMonth: selectedMonth,
          onConfirm: (year, month) {
            onChanged(year, month);
            Navigator.pop(sheetContext);
          },
        );
      },
    );
  }
}

class _MonthYearWheelSheet extends StatefulWidget {
  final List<int> years;
  final int selectedYear;
  final int selectedMonth;
  final void Function(int year, int month) onConfirm;

  const _MonthYearWheelSheet({
    required this.years,
    required this.selectedYear,
    required this.selectedMonth,
    required this.onConfirm,
  });

  @override
  State<_MonthYearWheelSheet> createState() => _MonthYearWheelSheetState();
}

class _MonthYearWheelSheetState extends State<_MonthYearWheelSheet> {
  late FixedExtentScrollController _monthController;
  late FixedExtentScrollController _yearController;
  late int tempYear;
  late int tempMonth;

  /// ปีปัจจุบันเลือกได้ถึงเดือนปัจจุบันเท่านั้น ปีที่ผ่านมาแล้วเลือกได้ครบ 12 เดือน
  int get _maxMonthForTempYear =>
      tempYear == DateTime.now().year ? DateTime.now().month : 12;

  @override
  void initState() {
    super.initState();
    tempYear = widget.selectedYear;
    tempMonth = widget.selectedMonth;

    final yearIndex = widget.years
        .indexOf(widget.selectedYear)
        .clamp(0, widget.years.length - 1);
    _yearController = FixedExtentScrollController(initialItem: yearIndex);
    _monthController = FixedExtentScrollController(initialItem: tempMonth - 1);
  }

  @override
  void dispose() {
    _monthController.dispose();
    _yearController.dispose();
    super.dispose();
  }

  void _onYearChanged(int index) {
    setState(() {
      tempYear = widget.years[index];
      // ⚠️ เปลี่ยนปีแล้วเดือนอาจเกินเดือนปัจจุบันของปีใหม่ ต้อง clamp + เลื่อน wheel ให้ตรง
      final maxMonth = _maxMonthForTempYear;
      if (tempMonth > maxMonth) {
        tempMonth = maxMonth;
        _monthController.jumpToItem(tempMonth - 1);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final months = List.generate(_maxMonthForTempYear, (i) => i + 1);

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
                    'เลือกเดือน/ปี',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                  ),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      foregroundColor: Theme.of(context).colorScheme.primary,
                      minimumSize: const Size(0, 52),
                    ),
                    // ✅ ส่ง year+month กลับ "พร้อมกันครั้งเดียว" ตามที่ควรเป็น
                    onPressed: () => widget.onConfirm(tempYear, tempMonth),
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
                  Row(
                    children: [
                      // wheel เดือน
                      Expanded(
                        child: ListWheelScrollView.useDelegate(
                          controller: _monthController,
                          itemExtent: 50,
                          perspective: 0.005,
                          diameterRatio: 1.2,
                          physics: const FixedExtentScrollPhysics(),
                          onSelectedItemChanged: (index) {
                            setState(() => tempMonth = months[index]);
                          },
                          childDelegate: ListWheelChildBuilderDelegate(
                            builder: (context, index) {
                              if (index < 0 || index >= months.length) {
                                return null;
                              }
                              final month = months[index];
                              final isSelected = month == tempMonth;
                              return Center(
                                child: Text(
                                  thaiMonthFull[month - 1],
                                  style: AppTextStyles.s16.copyWith(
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
                            childCount: months.length,
                          ),
                        ),
                      ),
                      // wheel ปี
                      Expanded(
                        child: ListWheelScrollView.useDelegate(
                          controller: _yearController,
                          itemExtent: 50,
                          perspective: 0.005,
                          diameterRatio: 1.2,
                          physics: const FixedExtentScrollPhysics(),
                          onSelectedItemChanged: _onYearChanged,
                          childDelegate: ListWheelChildBuilderDelegate(
                            builder: (context, index) {
                              if (index < 0 || index >= widget.years.length) {
                                return null;
                              }
                              final year = widget.years[index];
                              final isSelected = year == tempYear;
                              return Center(
                                child: Text(
                                  '${toBuddhistYear(year)}',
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
                            childCount: widget.years.length,
                          ),
                        ),
                      ),
                    ],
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

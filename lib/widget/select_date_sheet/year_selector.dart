import 'package:ameenx/core/theme/app_colors.dart';
import 'package:ameenx/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';

int toBuddhistYear(int ceYear) => ceYear + 543;

class YearSelector extends StatelessWidget {
  final String title;
  final int selectedYear;
  final ValueChanged<int> onChanged;
  final int yearRangeCount; // จำนวนปีย้อนหลังให้เลือก

  const YearSelector({
    super.key,
    required this.title,
    required this.selectedYear,
    required this.onChanged,
    this.yearRangeCount = 25,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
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
          onTap: () => _openYearPicker(context),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  // โชว์ พ.ศ. เต็ม 4 หลัก (2569) ให้ตรงกับตัวเลขในวงล้อเลือกปี
                  // ของเดิมตัดเหลือ 2 หลักท้าย (69) ทำให้อ่านแล้วไม่แน่ใจว่าปีอะไร
                  '${toBuddhistYear(selectedYear)}',
                  maxLines: 1,
                  softWrap: false,
                  style: AppTextStyles.s14.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 2),
                const Icon(
                  Icons.keyboard_arrow_down,
                  size: 22,
                  color: AppColors.primary,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _openYearPicker(BuildContext context) async {
    final currentYear = DateTime.now().year;
    final years = List.generate(yearRangeCount, (i) => currentYear - i);

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.35),
      elevation: 0,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) {
        return _YearWheelSheet(
          years: years,
          selectedYear: selectedYear,
          onConfirm: (year) {
            onChanged(year);
            Navigator.pop(sheetContext);
          },
        );
      },
    );
  }
}

class _YearWheelSheet extends StatefulWidget {
  final List<int> years;
  final int selectedYear;
  final ValueChanged<int> onConfirm;

  const _YearWheelSheet({
    required this.years,
    required this.selectedYear,
    required this.onConfirm,
  });

  @override
  State<_YearWheelSheet> createState() => _YearWheelSheetState();
}

class _YearWheelSheetState extends State<_YearWheelSheet> {
  late FixedExtentScrollController _controller;
  late int tempSelected;

  @override
  void initState() {
    super.initState();
    tempSelected = widget.selectedYear;
    final initialIndex = widget.years
        .indexOf(widget.selectedYear)
        .clamp(0, widget.years.length - 1);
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
                    'เลือกปี',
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
                        tempSelected = widget.years[index];
                      });
                    },
                    childDelegate: ListWheelChildBuilderDelegate(
                      builder: (context, index) {
                        if (index < 0 || index >= widget.years.length) {
                          return null;
                        }
                        final year = widget.years[index];
                        final isSelected = year == tempSelected;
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
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

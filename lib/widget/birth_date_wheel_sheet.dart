import 'package:ameenx/core/theme/app_colors.dart';
import 'package:ameenx/core/theme/app_text_styles.dart';
import 'package:ameenx/core/utils/thai_date_utils.dart';
import 'package:flutter/material.dart';

int _daysInMonth(int year, int month) => DateTime(year, month + 1, 0).day;

class BirthDateWheelSheet extends StatefulWidget {
  final DateTime? initialDate;
  final ValueChanged<DateTime> onConfirm;

  const BirthDateWheelSheet({
    super.key,
    required this.initialDate,
    required this.onConfirm,
  });

  static Future<void> show(
    BuildContext context, {
    required DateTime? initialDate,
    required ValueChanged<DateTime> onConfirm,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.35),
      elevation: 0,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) => BirthDateWheelSheet(
        initialDate: initialDate,
        onConfirm: (date) {
          onConfirm(date);
          Navigator.pop(sheetContext);
        },
      ),
    );
  }

  @override
  State<BirthDateWheelSheet> createState() => _BirthDateWheelSheetState();
}

class _BirthDateWheelSheetState extends State<BirthDateWheelSheet> {
  // ปีเก่าสุดที่ให้เลือกได้ (ค.ศ.) ปรับได้ตามต้องการ
  static const int _minAdYear = 1900;

  late int _selectedYear; // ค.ศ. (เก็บ/ส่งออกเป็น ค.ศ. เหมือนเดิม)
  late int _selectedMonth; // 1-12
  late int _selectedDay;

  late final FixedExtentScrollController _dayController;
  late final FixedExtentScrollController _monthController;
  late final FixedExtentScrollController _yearController;

  late final List<int> _years; // ค.ศ. เรียงน้อย -> มาก

  List<int> get _days =>
      List.generate(_daysInMonth(_selectedYear, _selectedMonth), (i) => i + 1);

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    final initial = widget.initialDate ?? DateTime(now.year - 25);

    _selectedYear = initial.year;
    _selectedMonth = initial.month;
    _selectedDay = initial.day;

    _years = List.generate(now.year - _minAdYear + 1, (i) => _minAdYear + i);

    _dayController = FixedExtentScrollController(initialItem: _selectedDay - 1);
    _monthController = FixedExtentScrollController(
      initialItem: _selectedMonth - 1,
    );
    _yearController = FixedExtentScrollController(
      initialItem: _years.indexOf(_selectedYear).clamp(0, _years.length - 1),
    );
  }

  @override
  void dispose() {
    _dayController.dispose();
    _monthController.dispose();
    _yearController.dispose();
    super.dispose();
  }

  /// ปรับวันที่ที่เลือกไว้ลงอัตโนมัติถ้าเกินจำนวนวันของเดือน/ปีใหม่
  void _clampDayIfNeeded() {
    final maxDay = _daysInMonth(_selectedYear, _selectedMonth);
    if (_selectedDay > maxDay) {
      setState(() => _selectedDay = maxDay);
      _dayController.animateToItem(
        maxDay - 1,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
      );
    }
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
                    'วัน/เดือน/ปีเกิด',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                  ),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      foregroundColor: Theme.of(context).colorScheme.primary,
                      minimumSize: const Size(0, 52),
                    ),
                    onPressed: () => widget.onConfirm(
                      DateTime(_selectedYear, _selectedMonth, _selectedDay),
                    ),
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

            // ล้อ 3 อัน: วัน / เดือน / ปี
            SizedBox(
              height: 200,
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
                      Expanded(
                        flex: 3,
                        child: ListWheelScrollView.useDelegate(
                          controller: _dayController,
                          itemExtent: 50,
                          perspective: 0.005,
                          diameterRatio: 1.2,
                          physics: const FixedExtentScrollPhysics(),
                          onSelectedItemChanged: (index) {
                            setState(() => _selectedDay = _days[index]);
                          },
                          childDelegate: ListWheelChildBuilderDelegate(
                            builder: (context, index) {
                              if (index < 0 || index >= _days.length) {
                                return null;
                              }
                              final day = _days[index];
                              final isSelected = day == _selectedDay;
                              return Center(
                                child: Text(
                                  '$day',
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
                            childCount: _days.length,
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 5,
                        child: ListWheelScrollView.useDelegate(
                          controller: _monthController,
                          itemExtent: 50,
                          perspective: 0.005,
                          diameterRatio: 1.2,
                          physics: const FixedExtentScrollPhysics(),
                          onSelectedItemChanged: (index) {
                            setState(() => _selectedMonth = index + 1);
                            _clampDayIfNeeded();
                          },
                          childDelegate: ListWheelChildBuilderDelegate(
                            builder: (context, index) {
                              if (index < 0 || index >= 12) return null;
                              final month = index + 1;
                              final isSelected = month == _selectedMonth;
                              return Center(
                                child: Text(
                                  thaiMonthFull[index],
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
                            childCount: 12,
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 4,
                        child: ListWheelScrollView.useDelegate(
                          controller: _yearController,
                          itemExtent: 50,
                          perspective: 0.005,
                          diameterRatio: 1.2,
                          physics: const FixedExtentScrollPhysics(),
                          onSelectedItemChanged: (index) {
                            setState(() => _selectedYear = _years[index]);
                            _clampDayIfNeeded();
                          },
                          childDelegate: ListWheelChildBuilderDelegate(
                            builder: (context, index) {
                              if (index < 0 || index >= _years.length) {
                                return null;
                              }
                              final adYear = _years[index];
                              final beYear = adYear + 543; // แสดงเป็น พ.ศ.
                              final isSelected = adYear == _selectedYear;
                              return Center(
                                child: Text(
                                  '$beYear',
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
                            childCount: _years.length,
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

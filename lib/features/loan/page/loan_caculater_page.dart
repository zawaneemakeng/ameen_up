import 'package:ameenx/core/theme/app_colors.dart';
import 'package:ameenx/core/theme/app_radius.dart';
import 'package:ameenx/core/theme/app_text_styles.dart';
import 'package:ameenx/widget/bg_back.dart';
import 'package:auto_hide_keyboard/auto_hide_keyboard.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gap/gap.dart';
import 'package:intl/intl.dart';

final _money = NumberFormat('#,##0.00', 'th');
final _plain = NumberFormat('#,##0', 'th');

/// ตัดศูนย์ท้ายของอัตรากำไรออก — 2.5 ไม่ใช่ 2.50, 4 ไม่ใช่ 4.0
final _rateText = NumberFormat('0.##', 'th');

/// พิมพ์ได้แค่ตัวเลข จุดเดียว และทศนิยมไม่เกิน 2 ตำแหน่ง
///
/// ⚠️ ห้ามใช้ digitsOnly กับช่องนี้ เพราะอัตรากำไรมีทศนิยม (เช่น 2.5) แต่ปล่อยว่าง
/// ไม่ได้เหมือนกัน — ของเดิมไม่มี formatter เลย พิมพ์ตัวอักษรลงไปได้แล้วผลลัพธ์
/// หายเงียบ ๆ โดยไม่บอกว่าผิดตรงไหน
final _rateInputFormatter = TextInputFormatter.withFunction((
  oldValue,
  newValue,
) {
  if (newValue.text.isEmpty) return newValue;
  return RegExp(r'^\d{0,3}(\.\d{0,2})?$').hasMatch(newValue.text)
      ? newValue
      : oldValue;
});

class LoanCalculaterPage extends StatefulWidget {
  const LoanCalculaterPage({super.key});

  @override
  State<LoanCalculaterPage> createState() => _LoanCalculaterPageState();
}

class _LoanCalculaterPageState extends State<LoanCalculaterPage> {
  /// งวดที่คนเลือกบ่อย — กดชิปเร็วกว่าพิมพ์บนมือถือ แต่ยังพิมพ์ค่าอื่นเองได้
  static const _quickInstallments = [12, 24, 36, 48, 60];

  final _amountCtrl = TextEditingController();
  final _installCtrl = TextEditingController();
  final _rateCtrl = TextEditingController();

  double? _principal, _monthly, _profit, _total;

  /// บรรทัดสรุปใต้ยอดผ่อน เช่น "120,000 บาท · 12 งวด · 4% ต่อปี"
  String? _summary;

  @override
  void initState() {
    super.initState();
    _amountCtrl.addListener(_calculate);
    _installCtrl.addListener(_calculate);
    _rateCtrl.addListener(_calculate);
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _installCtrl.dispose();
    _rateCtrl.dispose();
    super.dispose();
  }

  void _calculate() {
    final amount = double.tryParse(_amountCtrl.text.replaceAll(',', ''));
    final n = int.tryParse(_installCtrl.text);
    final rate = double.tryParse(_rateCtrl.text);

    // ⚠️ ต้องกัน n <= 0 ตรงนี้ ไม่ใช่ปล่อยไปหาร — งวด 0 ทำให้ total / n เป็น
    // Infinity แล้ว NumberFormat พิมพ์ออกมาเป็น '∞' คาหน้าจอ
    if (amount == null ||
        amount <= 0 ||
        n == null ||
        n <= 0 ||
        rate == null ||
        rate < 0) {
      setState(() {
        _principal = null;
        _monthly = null;
        _profit = null;
        _total = null;
        _summary = null;
      });
      return;
    }

    // Flat Rate — กำไรคิดจากเงินต้นเต็มจำนวนทุกงวด ไม่ใช่ลดต้นลดดอก
    final profit = amount * (rate / 100) * (n / 12);
    final total = amount + profit;

    setState(() {
      _principal = amount;
      _profit = profit;
      _total = total;
      _monthly = total / n;
      _summary =
          '${_plain.format(amount)} บาท · $n งวด · ${_rateText.format(rate)}% ต่อปี';
    });
  }

  void _pickInstallment(int n) {
    _installCtrl.text = '$n'; // listener คำนวนต่อให้เอง
  }

  @override
  Widget build(BuildContext context) {
    final installments = int.tryParse(_installCtrl.text);

    // ชิดขอบล่างแบบหน้าหุ้น — clamp กันค่าติดลบบนเครื่องที่ไม่มี home indicator
    final bottomGap = (MediaQuery.of(context).padding.bottom - 20).clamp(
      0.0,
      double.infinity,
    );

    return Scaffold(
      body: Stack(
        children: [
          const BGBack(title: 'คำนวนสินเชื่อ'),
          Positioned.fill(
            child: Column(
              children: [
                const Gap(100),

                // ยอดผ่อนต่อเดือนวางบนพื้น blob เลย ไม่ใส่การ์ด — ตัวเลขที่คน
                // เปิดหน้านี้มาดู ต้องเด่นกว่าอย่างอื่นทั้งหมด
                _MonthlyHeader(monthly: _monthly, summary: _summary),
                const Gap(30),

                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    margin: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: AppRadius.all(14),
                    ),
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _SectionTitle('ข้อมูลที่ใช้คำนวน'),
                          const Gap(4),
                          _InlineField(
                            label: 'วงเงิน',
                            unit: 'บาท',
                            controller: _amountCtrl,
                            formatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              ThousandsFormatter(),
                            ],
                          ),
                          const Divider(height: 1, color: AppColors.border),
                          _InlineField(
                            label: 'จำนวนงวด',
                            unit: 'งวด',
                            controller: _installCtrl,
                            formatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(3),
                            ],
                          ),
                          Padding(
                            padding: const EdgeInsets.only(bottom: 14),
                            child: Row(
                              spacing: 6,
                              children: [
                                for (final n in _quickInstallments)
                                  Expanded(
                                    child: _InstallmentChip(
                                      value: n,
                                      selected: installments == n,
                                      onTap: () => _pickInstallment(n),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          const Divider(height: 1, color: AppColors.border),
                          _InlineField(
                            label: 'อัตรากำไร',
                            unit: '%',
                            controller: _rateCtrl,
                            textInputAction: TextInputAction.done,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            formatters: [_rateInputFormatter],
                          ),

                          // โชว์เฉพาะตอนคำนวนได้จริง ไม่ต้องเอาหัวข้อที่มีแต่
                          // ขีด '-' มาคั่น
                          if (_total != null) ...[
                            const Gap(20),
                            _SectionTitle('ผลการคำนวน'),
                            const Gap(12),
                            _Breakdown(
                              principal: _principal!,
                              profit: _profit!,
                              total: _total!,
                            ),
                          ],

                          const Gap(20),
                          const _FlatRateNote(),
                        ],
                      ),
                    ),
                  ),
                ),
                SizedBox(height: bottomGap),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// ยอดผ่อนต่อเดือนบนพื้นหลัง blob — โครงเดียวกับยอดหุ้นสะสมในหน้าหุ้น
class _MonthlyHeader extends StatelessWidget {
  final double? monthly;
  final String? summary;

  const _MonthlyHeader({required this.monthly, required this.summary});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Gap(26),
        Text(
          'ผ่อนชำระต่อเดือน (บาท)',
          style: AppTextStyles.s14.copyWith(color: AppColors.textSecondary),
        ),
        const Gap(8),
        Text(
          monthly == null ? '–' : _money.format(monthly),
          style: AppTextStyles.s24.copyWith(
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const Gap(10),

        // แคปซูลสรุปเงื่อนไข ตำแหน่งเดียวกับปุ่ม 'รายละเอียด' ของหน้าหุ้น
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
          decoration: BoxDecoration(
            color: summary == null
                ? AppColors.textSecondary.withValues(alpha: 0.12)
                : AppColors.textPrimary,
            borderRadius: AppRadius.all(AppRadius.pill),
          ),
          child: Text(
            summary ?? 'กรอกวงเงิน จำนวนงวด และอัตรากำไรด้านล่าง',
            style: AppTextStyles.s12.copyWith(
              color: summary == null ? AppColors.textSecondary : Colors.white,
            ),
          ),
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;

  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: AppTextStyles.s14.copyWith(
        color: AppColors.textPrimary,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

/// ช่องกรอกในการ์ด: ป้ายอยู่ซ้าย ตัวเลขชิดขวา หน่วยต่อท้าย
class _InlineField extends StatelessWidget {
  final String label;
  final String unit;
  final TextEditingController controller;
  final List<TextInputFormatter> formatters;
  final TextInputType keyboardType;
  final TextInputAction textInputAction;

  const _InlineField({
    required this.label,
    required this.unit,
    required this.controller,
    required this.formatters,
    this.keyboardType = TextInputType.number,
    this.textInputAction = TextInputAction.next,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: AppTextStyles.s12.copyWith(color: AppColors.textSecondary),
            ),
          ),
          SizedBox(
            width: 140,
            child: AutoHideKeyboard(
              child: TextField(
                controller: controller,
                textAlign: TextAlign.right,
                keyboardType: keyboardType,
                textInputAction: textInputAction,
                inputFormatters: formatters,
                style: AppTextStyles.s18.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
                // ⚠️ InputDecorationTheme ของแอปใส่พื้นขาว + กรอบให้ทุกช่อง
                // ช่องที่อยู่ในการ์ดแบบนี้ต้องล้าง *Border ทุกตัว ไม่ใช่แค่ border
                // เพราะ theme ตั้ง enabledBorder/focusedBorder มาทับไว้แล้ว
                decoration: InputDecoration(
                  filled: false,
                  isDense: true,
                  contentPadding: EdgeInsets.zero,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  errorBorder: InputBorder.none,
                  focusedErrorBorder: InputBorder.none,
                  hintText: '0',
                  hintStyle: AppTextStyles.s18.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.disabled,
                  ),
                ),
              ),
            ),
          ),
          const Gap(4),
          Text(
            unit,
            style: AppTextStyles.s12.copyWith(color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _InstallmentChip extends StatelessWidget {
  final int value;
  final bool selected;
  final VoidCallback onTap;

  const _InstallmentChip({
    required this.value,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.all(AppRadius.md),
      child: Container(
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(vertical: 7),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.background,
          borderRadius: AppRadius.all(AppRadius.md),
        ),
        child: Text(
          '$value',
          style: AppTextStyles.s12.copyWith(
            color: selected ? Colors.white : AppColors.textSecondary,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ),
    );
  }
}

/// เงินต้นกับกำไรเทียบกันเท่าไร — แถบสัดส่วนบอกได้เร็วกว่าอ่านตัวเลขสองตัว
class _Breakdown extends StatelessWidget {
  final double principal;
  final double profit;
  final double total;

  const _Breakdown({
    required this.principal,
    required this.profit,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    // คิดเป็นพันส่วน — ใช้จำนวนเงินเป็น flex ตรง ๆ จะปัดเหลือ 0 เมื่อกำไรน้อย
    // แล้วแถบเหลืองหายไปเลย (อัตรา 0% = ไม่มีกำไร จึงไม่วาดส่วนเหลืองถูกแล้ว)
    final profitFlex = (profit / total * 1000).round();
    final principalFlex = 1000 - profitFlex;

    return Column(
      children: [
        ClipRRect(
          borderRadius: AppRadius.all(AppRadius.sm),
          child: SizedBox(
            height: 7,
            child: Row(
              children: [
                if (principalFlex > 0)
                  Expanded(
                    flex: principalFlex,
                    child: const ColoredBox(color: AppColors.primary),
                  ),
                if (profitFlex > 0)
                  Expanded(
                    flex: profitFlex,
                    child: const ColoredBox(color: AppColors.secondary),
                  ),
              ],
            ),
          ),
        ),
        const Gap(12),
        _LegendRow(
          color: AppColors.primary,
          label: 'เงินต้น',
          value: principal,
        ),
        const Gap(6),
        _LegendRow(
          color: AppColors.secondary,
          label: 'กำไรตลอดสัญญา',
          value: profit,
        ),
        const Divider(height: 21, color: AppColors.border),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'รวมชำระทั้งสิ้น',
              style: AppTextStyles.s14.copyWith(color: AppColors.textPrimary),
            ),
            Text(
              _money.format(total),
              style: AppTextStyles.s14.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _LegendRow extends StatelessWidget {
  final Color color;
  final String label;
  final double value;

  const _LegendRow({
    required this.color,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: color,
            borderRadius: AppRadius.all(AppRadius.xs),
          ),
        ),
        const Gap(6),
        Expanded(
          child: Text(
            label,
            style: AppTextStyles.s12.copyWith(color: AppColors.textSecondary),
          ),
        ),
        Text(
          _money.format(value),
          style: AppTextStyles.s12.copyWith(color: AppColors.textPrimary),
        ),
      ],
    );
  }
}

class _FlatRateNote extends StatelessWidget {
  const _FlatRateNote();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        // การ์ดใบนอกเป็นสีขาวแล้ว หมายเหตุจึงใช้พื้นเทาอ่อนให้แยกออกจากกัน
        color: AppColors.background,
        borderRadius: AppRadius.all(AppRadius.lg),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.info_outline_rounded,
            size: 16,
            color: AppColors.textSecondary,
          ),
          const Gap(8),
          Expanded(
            child: Text(
              'เป็นการคำนวนเบื้องต้นเท่านั้น หากต้องการยื่นขอสินเชื่อ '
              'กรุณาติดต่อเจ้าหน้าที่ เพื่อประเมินสินเชื่อที่เหมาะสม',
              style: AppTextStyles.s12.copyWith(
                color: AppColors.textSecondary,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ThousandsFormatter extends TextInputFormatter {
  final _formatter = NumberFormat('#,###');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text.replaceAll(',', '');

    if (text.isEmpty) {
      return newValue.copyWith(text: '');
    }

    final value = int.tryParse(text);
    if (value == null) return oldValue;

    final newText = _formatter.format(value);

    return TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: newText.length),
    );
  }
}

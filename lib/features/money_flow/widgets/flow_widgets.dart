import 'package:ameenx/core/theme/app_colors.dart';
import 'package:ameenx/core/theme/app_text_styles.dart';
import 'package:ameenx/core/utils/account_no_format.dart';
import 'package:ameenx/core/utils/format_currency.dart';
import 'package:ameenx/core/di/injection.dart';
import 'package:ameenx/data/models/saving_account_models.dart';
import 'package:ameenx/features/accounts/bloc/saving_account_cubit.dart';
import 'package:ameenx/widget/app_bar_header.dart';
import 'package:ameenx/widget/error_view.dart';
import 'package:ameenx/widget/skeleton/saving_account_skeleton.dart';
import 'package:ameenx/widget/bg_back.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/services.dart';
import 'package:gap/gap.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

// ---------------------------------------------------------------------------
// บัญชีต้นทาง — ข้อมูลจริงจาก SavingAccountCubit (POST /accounts/me)
// ---------------------------------------------------------------------------

/// บัญชีที่หน้าโอน/ชำระใช้ — ย่อมาจาก SavingAccountItem เหลือเฉพาะที่ต้องใช้
class FlowAccount {
  final String name;
  final String accountNo;
  final String type;

  /// ยอดที่ใช้ได้ (available) ถ้า backend ไม่ส่งมาใช้ยอดคงเหลือแทน
  final double balance;

  const FlowAccount(this.name, this.accountNo, this.type, this.balance);

  factory FlowAccount.fromSaving(SavingAccountItem a) => FlowAccount(
    a.accountName ?? '',
    a.accountNo,
    a.accTypeDesc ?? a.accType,
    a.available ?? a.balance ?? 0,
  );
}

/// โหลดบัญชีของสมาชิกก่อนแสดงหน้าโอน/ชำระ
/// โหลดอยู่ = skeleton, พัง = ErrorView ลองใหม่, ไม่มีบัญชี = แจ้งให้ติดต่อสหกรณ์
class FlowAccountsGate extends StatelessWidget {
  final String title;
  final Widget Function(List<FlowAccount> accounts) builder;

  const FlowAccountsGate({
    super.key,
    required this.title,
    required this.builder,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<SavingAccountCubit>()..load(),
      child: BlocBuilder<SavingAccountCubit, SavingAccountState>(
        builder: (context, state) => switch (state) {
          SavingAccountLoaded(:final accounts) when accounts.isNotEmpty =>
            builder(accounts.map(FlowAccount.fromSaving).toList()),
          SavingAccountLoaded() => _GateScaffold(
            title: title,
            child: ErrorView(
              message: 'คุณไม่มีบัญชีเงินฝาก กรุณาติดต่อสหกรณ์',
              onRetry: () => context.read<SavingAccountCubit>().load(),
            ),
          ),
          SavingAccountFailure(:final message) => _GateScaffold(
            title: title,
            child: ErrorView(
              message: message,
              onRetry: () => context.read<SavingAccountCubit>().load(),
            ),
          ),
          _ => _GateScaffold(
            title: title,
            alignTop: true,
            child: const SavingAccountSkeleton(),
          ),
        },
      ),
    );
  }
}

class _GateScaffold extends StatelessWidget {
  final String title;
  final Widget child;
  final bool alignTop;

  const _GateScaffold({
    required this.title,
    required this.child,
    this.alignTop = false,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          BGBack(title: title),
          Positioned.fill(
            child: Padding(
              padding: EdgeInsets.only(
                top: MediaQuery.of(context).padding.top + 64,
                left: 16,
                right: 16,
              ),
              child: alignTop ? child : Center(child: child),
            ),
          ),
        ],
      ),
    );
  }
}

double parseAmount(String text) =>
    double.tryParse(text.replaceAll(',', '')) ?? 0;

String baht(double v) => '฿${numberFormatter.format(v)}';

// ---------------------------------------------------------------------------
// โครงหน้า: พื้น blob + หัวข้อ (BGBack) / ส่วนบน / แผ่นขาวมุมโค้ง
// แนวเดียวกับหน้าบัญชีของฉันและหน้าคำนวณสินเชื่อ
// ---------------------------------------------------------------------------

class FlowPageLayout extends StatelessWidget {
  final String title;
  final Widget top;
  final Widget sheet;

  /// ปุ่มล่างสุดในแผ่นขาว — null = ไม่มีปุ่ม
  final Widget? bottom;

  /// false = ไม่มีลูกศรย้อนกลับ (หน้าสำเร็จ)
  final bool showBack;

  const FlowPageLayout({
    super.key,
    required this.title,
    required this.top,
    required this.sheet,
    this.bottom,
    this.showBack = true,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          showBack ? BGBack(title: title) : AppBarHeader(title: title),
          Positioned.fill(
            child: Column(
              children: [
                SizedBox(height: MediaQuery.of(context).padding.top + 64),
                top,
                const Gap(20),
                Expanded(
                  child: Container(
                    width: double.infinity,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(18),
                      ),
                    ),
                    child: Column(
                      children: [
                        Expanded(child: sheet),
                        if (bottom != null)
                          SafeArea(
                            top: false,
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                              child: bottom,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// ปุ่มหลักเต็มความกว้าง (disabled เมื่อ [onPressed] เป็น null)
class FlowPrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  const FlowPrimaryButton({super.key, required this.label, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          disabledBackgroundColor: Colors.grey[200],
        ),
        child: Text(label),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// การ์ดสี่เหลี่ยมจัตุรัส + carousel (เหมือน _AccountCard ในหน้าบัญชีของฉัน)
// ---------------------------------------------------------------------------

class SquareCardItem {
  /// ข้อความมุมซ้ายบนของการ์ด เช่น "บัญชีออมทรัพย์"
  final String label;

  /// ข้อความตัวใหญ่มุมขวาล่างในการ์ด เช่น ยอดเงิน
  final String title;

  /// บรรทัดใต้การ์ด เช่น ชื่อ · เลขบัญชี
  final String subtitle;

  const SquareCardItem({
    required this.label,
    required this.title,
    required this.subtitle,
  });
}

class SquareCardCarousel extends StatefulWidget {
  final List<SquareCardItem> items;
  final ValueChanged<int> onChanged;

  /// ใบที่แสดงตอนสร้าง (เช่น กดรายการโปรดของสัญญาใบที่ 2)
  final int initialIndex;

  const SquareCardCarousel({
    super.key,
    required this.items,
    required this.onChanged,
    this.initialIndex = 0,
  });

  @override
  State<SquareCardCarousel> createState() => _SquareCardCarouselState();
}

class _SquareCardCarouselState extends State<SquareCardCarousel> {
  final _controller = CarouselSliderController();
  late int _index = widget.initialIndex;

  @override
  Widget build(BuildContext context) {
    // ความสูงเฉพาะตัวการ์ด — ข้อความใต้การ์ดแยกออกมาแสดงด้านล่างแล้ว
    final height = MediaQuery.of(context).size.width * 0.4;
    final current = widget.items[_index.clamp(0, widget.items.length - 1)];
    return Column(
      children: [
        CarouselSlider.builder(
          carouselController: _controller,
          itemCount: widget.items.length,
          options: CarouselOptions(
            height: height,
            viewportFraction: 0.7,
            initialPage: widget.initialIndex,
            enableInfiniteScroll: false,
            onPageChanged: (i, _) {
              setState(() => _index = i);
              widget.onChanged(i);
            },
          ),
          itemBuilder: (_, i, _) => _SquareCard(widget.items[i]),
        ),
        // ยอด/ชื่อแสดงเฉพาะใบที่เลือกอยู่ ไม่ผูกกับแต่ละการ์ด
        // (เดิมข้อความกว้างกว่าการ์ด ชื่อของใบถัดไปเลยโผล่ที่ขอบจอ)
        // ยอดเงินย้ายเข้าไปอยู่ในการ์ดแล้ว — ใต้การ์ดเหลือแค่ชื่อ · เลขบัญชี
        const Gap(12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          // ' · ' คั่นชื่อกับเลข -> แยกเป็นคนละบรรทัด
          child: Text(
            current.subtitle.replaceAll(' · ', '\n'),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: AppTextStyles.s12.copyWith(color: AppColors.textSecondary),
          ),
        ),
        if (widget.items.length > 1) ...[
          const Gap(14),
          AnimatedSmoothIndicator(
            activeIndex: _index,
            count: widget.items.length,
            effect: ExpandingDotsEffect(
              dotHeight: 6,
              dotWidth: 6,
              spacing: 5,
              expansionFactor: 5,
              activeDotColor: AppColors.primary,
              dotColor: const Color(0xFFD9D9D9),
            ),
            onDotClicked: (i) => _controller.animateToPage(i),
          ),
        ],
      ],
    );
  }
}

class _SquareCard extends StatelessWidget {
  final SquareCardItem item;
  const _SquareCard(this.item);

  @override
  Widget build(BuildContext context) {
    return Center(
      child: AspectRatio(
        aspectRatio: 1,
        child: Container(
          padding: const EdgeInsets.all(6),
          // เขียวไล่สี + logo_re แบบเดียวกับการ์ดหน้าบัญชีเงินฝาก
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors.primary, Color(0xFF5BBF4A)],
            ),
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.25),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Center(
            child: FractionallySizedBox(
              widthFactor: 0.9,
              heightFactor: 0.9,
              child: Stack(
                children: [
                  IgnorePointer(
                    child: Image.asset(
                      'assets/logo/logo_re.png',
                      fit: BoxFit.cover,
                    ),
                  ),
                  // ยอดเงินมุมขวาล่าง — เงาบางๆ ให้อ่านออกแม้ทับตัวอักษรสีขาวของโลโก้
                  Align(
                    alignment: Alignment.bottomRight,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        item.title,
                        maxLines: 1,
                        style: AppTextStyles.s16.copyWith(
                          color: AppColors.white,
                          fontWeight: FontWeight.w700,
                          shadows: [
                            Shadow(
                              color: Colors.black.withValues(alpha: 0.25),
                              blurRadius: 4,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Align(
                    alignment: Alignment.topLeft,
                    child: Text(
                      item.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.s12.copyWith(
                        color: AppColors.white,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// แปลงบัญชีเป็นการ์ด
List<SquareCardItem> accountCards(List<FlowAccount> accounts) => [
  for (final a in accounts)
    SquareCardItem(
      label: 'บัญชี${a.type}',
      title: baht(a.balance),
      subtitle: '${a.name} · ${AccountNoFormat.format(a.accountNo)}',
    ),
];

// ---------------------------------------------------------------------------
// ตัวเลือกปุ่มวงกลม (แทนแท็บ) + ชิปเลือก
// ---------------------------------------------------------------------------

class FlowOption {
  final String label;
  final List<List<dynamic>> icon;
  const FlowOption(this.label, this.icon);
}

class FlowOptionCircles extends StatelessWidget {
  final List<FlowOption> options;
  final int selected;
  final ValueChanged<int> onChanged;

  const FlowOptionCircles({
    super.key,
    required this.options,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        for (var i = 0; i < options.length; i++)
          InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => onChanged(i),
            child: SizedBox(
              width: 88,
              child: Column(
                children: [
                  const Gap(4),
                  CircleAvatar(
                    radius: 26,
                    backgroundColor: i == selected
                        ? AppColors.primary
                        : AppColors.background,
                    child: HugeIcon(
                      icon: options[i].icon,
                      size: 22,
                      color: i == selected ? Colors.white : AppColors.primary,
                    ),
                  ),
                  const Gap(6),
                  Text(
                    options[i].label,
                    style: AppTextStyles.s12.copyWith(
                      color: i == selected
                          ? AppColors.primary
                          : AppColors.textPrimary,
                      fontWeight: i == selected
                          ? FontWeight.w600
                          : FontWeight.w500,
                    ),
                  ),
                  const Gap(4),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class FlowChoiceChips extends StatelessWidget {
  final List<String> labels;
  final int selected;
  final ValueChanged<int> onChanged;

  const FlowChoiceChips({
    super.key,
    required this.labels,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (var i = 0; i < labels.length; i++)
          FlowChip(
            label: labels[i],
            selected: i == selected,
            onTap: () => onChanged(i),
          ),
      ],
    );
  }
}

class FlowChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const FlowChip({
    super.key,
    required this.label,
    required this.onTap,
    this.selected = false,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        height: 36,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected
              ? AppColors.primary.withValues(alpha: 0.1)
              : Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
          ),
        ),
        child: Text(
          label,
          style: AppTextStyles.s12.copyWith(
            color: selected ? AppColors.primary : AppColors.textPrimary,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// ช่องกรอก + กล่องรายละเอียด
// ---------------------------------------------------------------------------

class FlowTextField extends StatelessWidget {
  final String label;
  final String? hint;
  final TextEditingController? controller;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final ValueChanged<String>? onChanged;
  final String? errorText;
  final String? helperText;
  final bool alignRight;
  final Widget? suffixIcon;

  const FlowTextField({
    super.key,
    required this.label,
    this.hint,
    this.controller,
    this.keyboardType,
    this.inputFormatters,
    this.onChanged,
    this.errorText,
    this.helperText,
    this.alignRight = false,
    this.suffixIcon,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      onChanged: onChanged,
      onTapOutside: (_) => FocusScope.of(context).unfocus(),
      textAlign: alignRight ? TextAlign.right : TextAlign.start,
      style: AppTextStyles.s16.copyWith(color: AppColors.textField),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        errorText: errorText,
        // ช่องชิดขวา (จำนวนเงิน) — ข้อความช่วยใต้ช่องชิดขวาตามตัวเลขด้วย
        helperText: alignRight ? null : helperText,
        helper: alignRight && helperText != null
            ? Align(
                alignment: Alignment.centerRight,
                child: Text(
                  helperText!,
                  style: AppTextStyles.s12.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              )
            : null,
        suffixIcon: suffixIcon,
      ),
    );
  }
}

/// ช่องจำนวนเงิน — ตัวเลข ทศนิยมไม่เกิน 2 ตำแหน่ง
class FlowAmountField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final String? errorText;
  final String? helperText;

  const FlowAmountField({
    super.key,
    required this.controller,
    required this.onChanged,
    this.label = 'จำนวนเงิน (บาท)',
    this.errorText,
    this.helperText,
  });

  @override
  Widget build(BuildContext context) {
    return FlowTextField(
      label: label,
      hint: '0.00',
      controller: controller,
      alignRight: true,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
      ],
      onChanged: onChanged,
      errorText: errorText,
      helperText: helperText,
    );
  }
}

/// ชื่อผู้รับที่ค้นเจอ — ไอคอนติ๊ก + ชื่อ
class FlowVerifiedName extends StatelessWidget {
  final String name;
  const FlowVerifiedName(this.name, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, top: 6),
      child: Row(
        children: [
          const Icon(
            Icons.check_circle_outline,
            size: 18,
            color: AppColors.primary,
          ),
          const Gap(6),
          Expanded(
            child: Text(
              name,
              style: AppTextStyles.s14.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// กล่องพื้นเทาอ่อนห่อแถว DetailRow
class FlowInfoBox extends StatelessWidget {
  final List<Widget> children;
  const FlowInfoBox({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F8F9),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(spacing: 8, children: children),
    );
  }
}

/// แถวรายการโปรด
class FavoriteTile extends StatelessWidget {
  final String name;
  final String subtitle;
  final String tag;
  final VoidCallback onTap;

  const FavoriteTile({
    super.key,
    required this.name,
    required this.subtitle,
    required this.tag,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: AppColors.background,
              child: Text(
                name.characters.first,
                style: AppTextStyles.s14.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const Gap(12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: AppTextStyles.s14.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: AppTextStyles.s12.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              tag,
              style: AppTextStyles.s12.copyWith(color: AppColors.primary),
            ),
            const Icon(Icons.chevron_right, size: 20, color: AppColors.primary),
          ],
        ),
      ),
    );
  }
}

/// ไอคอนสแกน QR สำหรับ suffix ของช่องกรอก
class FlowScanButton extends StatelessWidget {
  final VoidCallback? onPressed;
  const FlowScanButton({super.key, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'สแกน QR',
      // TODO: เปิดหน้าสแกน QR
      onPressed: onPressed ?? () {},
      icon: const HugeIcon(
        icon: HugeIcons.strokeRoundedQrCode,
        size: 22,
        color: AppColors.primary,
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// ช่องเลือกแบบ dropdown (เปิด bottom sheet) — หน้าตาเหมือนช่องกรอกในฟอร์ม
// ---------------------------------------------------------------------------

class FlowPickerOption {
  final String title;
  final String? subtitle;
  final List<List<dynamic>> icon;
  const FlowPickerOption(this.title, this.icon, {this.subtitle});
}

/// ช่องแสดงค่าที่เลือกอยู่ + ลูกศรลง แตะแล้วเปิดรายการให้เลือก
/// ใช้แทนชิปตนเอง/ผู้อื่น เพื่อไม่ให้ปนกับชิปเติมจำนวนเงิน
class FlowPickerField extends StatelessWidget {
  final String label;
  final String sheetTitle;
  final List<FlowPickerOption> options;
  final int selected;
  final ValueChanged<int> onChanged;

  const FlowPickerField({
    super.key,
    required this.label,
    required this.sheetTitle,
    required this.options,
    required this.selected,
    required this.onChanged,
  });

  Future<void> _open(BuildContext context) async {
    FocusScope.of(context).unfocus();
    final picked = await showModalBottomSheet<int>(
      context: context,
      backgroundColor: Colors.white,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                sheetTitle,
                style: AppTextStyles.s16.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const Gap(8),
              for (var i = 0; i < options.length; i++)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  onTap: () => Navigator.of(sheetContext).pop(i),
                  leading: CircleAvatar(
                    radius: 20,
                    backgroundColor: i == selected
                        ? AppColors.primary
                        : AppColors.background,
                    child: HugeIcon(
                      icon: options[i].icon,
                      size: 20,
                      color: i == selected
                          ? Colors.white
                          : AppColors.textSecondary,
                    ),
                  ),
                  title: Text(
                    options[i].title,
                    style: AppTextStyles.s14.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  subtitle: options[i].subtitle == null
                      ? null
                      : Text(
                          options[i].subtitle!,
                          style: AppTextStyles.s12.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                  trailing: i == selected
                      ? const Icon(Icons.check_circle, color: AppColors.primary)
                      : null,
                ),
            ],
          ),
        ),
      ),
    );
    if (picked != null && picked != selected) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    final option = options[selected];
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => _open(context),
      child: InputDecorator(
        isEmpty: false,
        decoration: InputDecoration(
          labelText: label,
          suffixIcon: const Icon(
            Icons.keyboard_arrow_down_rounded,
            color: AppColors.textSecondary,
          ),
        ),
        child: Row(
          children: [
            HugeIcon(icon: option.icon, size: 18, color: AppColors.primary),
            const Gap(8),
            Expanded(
              child: Text(
                option.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.s16.copyWith(color: AppColors.textField),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// จาก -> ไปยัง (หน้ายืนยัน / หน้าสำเร็จ)

/// ฝั่งหนึ่งของรายการ: บัญชีต้นทางหรือปลายทาง
class FlowParty {
  final String name;
  final String accountNo;
  final dynamic icon;

  /// รูปโลโก้ในวงกลม — ค่าเริ่มต้นโลโก้สหกรณ์ (บัญชีภายใน)
  /// ใส่ null เพื่อใช้ [icon] แทน (เช่นปลายทางที่ไม่ใช่บัญชีสหกรณ์)
  final String? logoAsset;

  const FlowParty({
    required this.name,
    required this.accountNo,
    this.icon = HugeIcons.strokeRoundedWallet01,
    this.logoAsset = 'assets/logo/logo.png',
  });
}

/// บล็อก "จาก" ไปยัง "ไปยัง" เรียงแนวตั้ง มีไอคอนวงกลม + เส้นประเชื่อม + ลูกศรลง
class FlowFromTo extends StatelessWidget {
  final FlowParty from;
  final FlowParty to;

  const FlowFromTo({super.key, required this.from, required this.to});

  static const double _iconSize = 40;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _PartyRow(
            label: 'จาก',
            party: from,
            circleColor: AppColors.logoGreen.withValues(alpha: 0.14),
            iconColor: AppColors.primary,
          ),
          // เส้นเชื่อมกึ่งกลางใต้วงกลม
          SizedBox(
            height: 28,
            child: Row(
              children: [
                SizedBox(
                  width: _iconSize,
                  child: Center(
                    child: HugeIcon(
                      icon: HugeIcons.strokeRoundedArrowDown01,
                      size: 18,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          _PartyRow(
            label: 'ไปยัง',
            party: to,
            circleColor: AppColors.logoYellow.withValues(alpha: 0.22),
            iconColor: const Color(0xFF9A6A00),
          ),
        ],
      ),
    );
  }
}

class _PartyRow extends StatelessWidget {
  final String label;
  final FlowParty party;
  final Color circleColor;
  final Color iconColor;

  const _PartyRow({
    required this.label,
    required this.party,
    required this.circleColor,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: FlowFromTo._iconSize,
          height: FlowFromTo._iconSize,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(color: circleColor, shape: BoxShape.circle),
          alignment: Alignment.center,
          child: party.logoAsset != null
              ? Image.asset(
                  party.logoAsset!,
                  width: FlowFromTo._iconSize,
                  height: FlowFromTo._iconSize,
                  fit: BoxFit.cover,
                )
              : HugeIcon(icon: party.icon, size: 20, color: iconColor),
        ),
        const Gap(12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AppTextStyles.s12.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              Text(
                party.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.s14.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                party.accountNo,
                style: AppTextStyles.s12.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

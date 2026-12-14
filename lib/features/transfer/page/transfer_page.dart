import 'package:ameenx/core/theme/app_colors.dart';
import 'package:ameenx/core/theme/app_text_styles.dart';
import 'package:ameenx/core/utils/account_no_format.dart';
import 'package:ameenx/features/money_flow/page/flow_confirm_page.dart';
import 'package:ameenx/features/money_flow/widgets/flow_widgets.dart';
import 'package:ameenx/widget/transaction_receipt_sheet.dart' show ReceiptRow;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gap/gap.dart';
import 'package:hugeicons/hugeicons.dart';

/// โอนเงิน — flow ตาม nurul_plus (รายการโปรด / บัญชีตนเอง / บัญชีผู้อื่น)
/// หน้าตาตามหน้าบัญชีของฉัน: เลือกบัญชีต้นทางจาก carousel ด้านบน
/// ตัวเลือกวงกลม + ฟอร์มอยู่ในแผ่นขาวด้านล่าง
/// ⚠️ mock UI ทั้งหมด ยังไม่ยิง API
class TransferPage extends StatelessWidget {
  final int initialOption;
  // ค่าเริ่มต้น = บัญชีตนเอง (index 1 ใน _options)
  const TransferPage({super.key, this.initialOption = 1});

  @override
  Widget build(BuildContext context) {
    return FlowAccountsGate(
      title: 'โอนเงิน',
      builder: (accounts) =>
          _TransferView(accounts: accounts, initialOption: initialOption),
    );
  }
}

class _TransferView extends StatefulWidget {
  final List<FlowAccount> accounts;
  final int initialOption;

  const _TransferView({required this.accounts, required this.initialOption});

  @override
  State<_TransferView> createState() => _TransferPageState();
}

class _FavoriteTransfer {
  final String name;
  final String accountNo;
  final bool isSelf;
  final String? amount;
  const _FavoriteTransfer(
    this.name,
    this.accountNo,
    this.isSelf, [
    this.amount,
  ]);
}

const _mockFavorites = <_FavoriteTransfer>[
  _FavoriteTransfer('ค่าเทอมลูก', '44455555556', false, '3500'),
  _FavoriteTransfer('สมหญิง รักเรียน', '22211111112', false),
  _FavoriteTransfer('ออมทรัพย์พิเศษ', '33333333347', true, '1000'),
];

// TODO: เปลี่ยนเป็น TransferAccountInquiry API (ค้นชื่อเจ้าของบัญชี)
const _mockReceiverName = 'นางสาวสมหญิง รักเรียน';

const _options = [
  FlowOption('รายการโปรด', HugeIcons.strokeRoundedStar),
  FlowOption('บัญชีตนเอง', HugeIcons.strokeRoundedWallet01),
  FlowOption('บัญชีผู้อื่น', HugeIcons.strokeRoundedUser),
];

class _TransferPageState extends State<_TransferView> {
  late int _option = widget.initialOption;
  int _source = 0;
  int? _selfTarget; // index ใน accounts

  final _accNo = TextEditingController();
  final _amount = TextEditingController();
  final _note = TextEditingController();

  FlowAccount get _sourceAcc => widget.accounts[_source];
  String get _digits => _accNo.text.replaceAll(RegExp(r'\D'), '');
  bool get _accComplete => _digits.length == 11;
  bool get _sameAsSource => _digits == _sourceAcc.accountNo;
  double get _value => parseAmount(_amount.text);
  bool get _exceed => _value > _sourceAcc.balance;

  bool get _valid {
    if (_value <= 0 || _exceed) return false;
    return switch (_option) {
      1 => _selfTarget != null && _selfTarget != _source,
      2 => _accComplete && !_sameAsSource,
      _ => false,
    };
  }

  @override
  void dispose() {
    _accNo.dispose();
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  void _changeOption(int option) {
    FocusScope.of(context).unfocus();
    setState(() {
      _option = option;
      _accNo.clear();
      _amount.clear();
      _note.clear();
      _selfTarget = null;
    });
  }

  void _useFavorite(_FavoriteTransfer fav) {
    setState(() {
      _option = fav.isSelf ? 1 : 2;
      _amount.text = fav.amount ?? '';
      _note.clear();
      if (fav.isSelf) {
        final i = widget.accounts.indexWhere(
          (a) => a.accountNo == fav.accountNo,
        );
        _selfTarget = i < 0 ? null : i;
        _accNo.clear();
      } else {
        _accNo.text = fav.accountNo;
      }
    });
  }

  void _submit() {
    final toNo = _option == 1
        ? widget.accounts[_selfTarget!].accountNo
        : _digits;
    final toName = _option == 1
        ? widget.accounts[_selfTarget!].name
        : _mockReceiverName;

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => FlowConfirmPage(
          amount: _value,
          amountLabel: 'จำนวนเงินที่โอน',
          confirmLabel: 'ยืนยันการโอน',
          successTitle: 'โอนเงินสำเร็จ',
          pinSubtitle: 'เพื่อยืนยันการโอน ${baht(_value)}',
          // จาก/ไปยัง แสดงเป็นบล็อกแนวตั้งมีไอคอน (FlowFromTo) แทนแถวข้อความ
          from: FlowParty(
            name: _sourceAcc.name,
            accountNo: AccountNoFormat.format(_sourceAcc.accountNo),
          ),
          to: FlowParty(name: toName, accountNo: AccountNoFormat.format(toNo)),
          rows: [
            if (_note.text.isNotEmpty) ReceiptRow('บันทึกช่วยจำ', _note.text),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FlowPageLayout(
      title: 'โอนเงิน',
      top: SquareCardCarousel(
        items: accountCards(widget.accounts),
        onChanged: (i) => setState(() {
          _source = i;
          // บัญชีปลายทางกลายเป็นบัญชีต้นทางพอดี -> ล้างตัวเลือก
          if (_selfTarget == i) _selfTarget = null;
        }),
      ),
      sheet: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          FlowOptionCircles(
            options: _options,
            selected: _option,
            onChanged: _changeOption,
          ),
          const Gap(16),
          ...switch (_option) {
            0 => _favoriteContent(),
            1 => _selfContent(),
            _ => _otherContent(),
          },
        ],
      ),
      bottom: _option == 0
          ? null
          : FlowPrimaryButton(
              label: 'ถัดไป',
              onPressed: _valid ? _submit : null,
            ),
    );
  }

  List<Widget> _favoriteContent() => [
    for (final fav in _mockFavorites)
      FavoriteTile(
        name: fav.name,
        subtitle: fav.amount == null
            ? AccountNoFormat.format(fav.accountNo)
            : '${AccountNoFormat.format(fav.accountNo)} · '
                  '${baht(double.parse(fav.amount!))}',
        tag: fav.isSelf ? 'บัญชีตนเอง' : 'บัญชีผู้อื่น',
        onTap: () => _useFavorite(fav),
      ),
  ];

  List<Widget> _selfContent() => [
    const Gap(14),
    Text(
      'โอนเข้าบัญชี',
      style: AppTextStyles.s14.copyWith(
        color: AppColors.textPrimary,
        fontWeight: FontWeight.w600,
      ),
    ),
    const Gap(4),
    if (widget.accounts.length < 2)
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Text(
          'คุณมีบัญชีเงินฝากเพียงบัญชีเดียว จึงโอนเข้าบัญชีตนเองไม่ได้',
          style: AppTextStyles.s14.copyWith(color: AppColors.textSecondary),
        ),
      ),
    for (var i = 0; i < widget.accounts.length; i++)
      if (i != _source)
        _SelfTargetTile(
          account: widget.accounts[i],
          selected: _selfTarget == i,
          onTap: () => setState(() => _selfTarget = i),
        ),
    const Gap(12),
    ..._amountAndNote(),
  ];

  List<Widget> _otherContent() => [
    FlowTextField(
      label: 'เลขที่บัญชีผู้รับ',
      hint: '000-00-00000-0',
      controller: _accNo,
      keyboardType: TextInputType.number,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(11),
      ],
      onChanged: (_) => setState(() {}),
      errorText: _accNo.text.isEmpty
          ? null
          : !_accComplete
          ? 'เลขบัญชีต้องมี 11 หลัก'
          : _sameAsSource
          ? 'ไม่สามารถโอนเข้าบัญชีต้นทางได้'
          : null,
      suffixIcon: const FlowScanButton(),
    ),
    if (_accComplete && !_sameAsSource)
      const FlowVerifiedName(_mockReceiverName),
    const Gap(16),
    ..._amountAndNote(),
  ];

  List<Widget> _amountAndNote() => [
    FlowAmountField(
      controller: _amount,
      onChanged: (_) => setState(() {}),
      errorText: _exceed ? 'ยอดเงินในบัญชีไม่เพียงพอ' : null,
      // TODO: วงเงินโอนต่อวันจาก API
      helperText: 'วงเงินโอนคงเหลือวันนี้ ${baht(50000)}',
    ),
    const Gap(16),
    FlowTextField(label: 'บันทึกช่วยจำ', hint: 'ไม่บังคับ', controller: _note),
  ];
}

class _SelfTargetTile extends StatelessWidget {
  final FlowAccount account;
  final bool selected;
  final VoidCallback onTap;

  const _SelfTargetTile({
    required this.account,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // การ์ดกดเลือก (ไม่ใช้ radio) — ที่เลือกอยู่ขอบเขียว + พื้นเขียวอ่อน
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: selected
                  ? AppColors.logoGreen.withValues(alpha: 0.08)
                  : AppColors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: selected ? AppColors.primary : AppColors.border,
                width: selected ? 1.5 : 1,
              ),
            ),
            child: Row(
              children: [
                ClipOval(
                  child: Image.asset(
                    'assets/logo/logo.png',
                    width: 40,
                    height: 40,
                    fit: BoxFit.cover,
                  ),
                ),
                const Gap(12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'บัญชี${account.type}',
                        style: AppTextStyles.s14.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        AccountNoFormat.format(account.accountNo),
                        style: AppTextStyles.s12.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  baht(account.balance),
                  style: AppTextStyles.s14.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

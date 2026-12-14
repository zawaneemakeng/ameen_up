import 'package:ameenx/core/di/injection.dart';
import 'package:ameenx/core/theme/app_colors.dart';
import 'package:ameenx/core/theme/app_text_styles.dart';
import 'package:ameenx/core/utils/account_no_format.dart';
import 'package:ameenx/data/models/loan_contact_models.dart';
import 'package:ameenx/data/models/member_share_models.dart';
import 'package:ameenx/features/loan/bloc/loan_contact_cubit.dart';
import 'package:ameenx/features/loan/bloc/loan_contact_state.dart';
import 'package:ameenx/features/money_flow/page/flow_confirm_page.dart';
import 'package:ameenx/features/money_flow/widgets/flow_widgets.dart';
import 'package:ameenx/features/share/cubit/member_share_cubit/member_share_cubit.dart';
import 'package:ameenx/widget/detail_row.dart';
import 'package:ameenx/widget/error_view.dart';
import 'package:ameenx/widget/transaction_receipt_sheet.dart' show ReceiptRow;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:hugeicons/hugeicons.dart';

/// ชำระเงิน — flow ตาม nurul_plus (รายการโปรด / ชำระหุ้น / ชำระสินเชื่อ)
///
/// ข้อมูลจริง: บัญชี (SavingAccountCubit), หุ้น (MemberShareCubit /shares/me),
/// สัญญาสินเชื่อ (LoanContactCubit /loans/me)
/// ⚠️ ยัง mock: ค้นชื่อสมาชิก/สัญญาของผู้อื่น และการยืนยันรายการจริงหลังใส่ PIN
class PaymentPage extends StatelessWidget {
  final int initialOption;
  const PaymentPage({super.key, this.initialOption = 1});

  /// ธงปิดชำระสินเชื่อชั่วคราว (เหมือน kLoanPaymentEnabled ของเดิม)
  static const bool loanPaymentEnabled = true;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => getIt<MemberShareCubit>()..load()),
        BlocProvider(create: (_) => getIt<LoanContactCubit>()..load()),
      ],
      child: FlowAccountsGate(
        title: 'ชำระเงิน',
        builder: (accounts) =>
            _PaymentView(accounts: accounts, initialOption: initialOption),
      ),
    );
  }
}

class _PaymentView extends StatefulWidget {
  final List<FlowAccount> accounts;
  final int initialOption;

  const _PaymentView({required this.accounts, required this.initialOption});

  @override
  State<_PaymentView> createState() => _PaymentPageState();
}

/// สัญญาที่ใช้ในหน้านี้ — ย่อจาก LoanContactItem
class _Loan {
  final String contractNo;
  final String type;
  final double outstanding;
  final double installment;
  const _Loan(this.contractNo, this.type, this.outstanding, this.installment);

  factory _Loan.fromContact(LoanContactItem l) => _Loan(
    l.lcontId,
    l.lsubName == null ? 'สินเชื่อ' : 'สินเชื่อ${l.lsubName}',
    l.lcontEndsal ?? 0,
    l.lcontSal ?? 0, // lcontSal = ยอดผ่อนต่อเดือน
  );
}

// TODO: เปลี่ยนเป็น MemberNoInquiry / LoanInquiry API (ค้นข้อมูลของผู้อื่น)
const _otherMemberName = 'นางมาลี ใจดี';
const _otherLoan = _Loan('ฉ.66/0789', 'สินเชื่อฉุกเฉิน', 9200, 1500);
const _otherBorrower = 'นายมานะ ขยันยิ่ง';

const _options = [
  FlowOption('รายการโปรด', HugeIcons.strokeRoundedStar),
  FlowOption('ชำระหุ้น', HugeIcons.strokeRoundedChartUp),
  FlowOption('ชำระสินเชื่อ', HugeIcons.strokeRoundedMoney03),
];

class _PaymentPageState extends State<_PaymentView> {
  late int _option = widget.initialOption;
  int _payFor = 0; // 0 = ตนเอง, 1 = ผู้อื่น
  int _source = 0;
  int _loan = 0;

  final _ref =
      TextEditingController(); // เลขสมาชิก (หุ้น) หรือเลขอ้างอิง (สินเชื่อ)
  final _amount = TextEditingController();
  final _note = TextEditingController();

  // ---- ข้อมูลจริงจาก cubit ----

  // ใช้ read ได้ทุกที่ (รวม callback) — build() เป็นคน watch ให้ rebuild
  MemberShareState get _shareState => context.read<MemberShareCubit>().state;
  LoanContactState get _loanState => context.read<LoanContactCubit>().state;

  /// หุ้นที่ยังไม่ปิด (สมาชิกมีเลขหุ้นเดียว แต่ backend ส่งเป็น list)
  MemberShareItem? get _myShare => switch (_shareState) {
    MemberShareLoaded(:final shares) =>
      shares.where((s) => s.shrEndDate == null).firstOrNull,
    _ => null,
  };

  String? get _memberName => switch (_shareState) {
    MemberShareLoaded(:final memberName) => memberName,
    _ => null,
  };

  /// สัญญาที่ยังมีหนี้คงเหลือ
  List<_Loan> get _myLoans => switch (_loanState) {
    LoanContactLoaded(:final loans) =>
      loans
          .where((l) => (l.lcontEndsal ?? 0) > 0)
          .map(_Loan.fromContact)
          .toList(),
    _ => const [],
  };

  // ---- สถานะฟอร์ม ----

  bool get _isLoan => _option == 2;
  bool get _showLoanCarousel => _isLoan && _payFor == 0;

  /// ชำระสินเชื่อของตนเองไม่มี carousel บัญชี -> ตัดจากบัญชีแรกเสมอ
  FlowAccount get _sourceAcc =>
      widget.accounts[_showLoanCarousel ? 0 : _source];

  String get _selfName => _memberName ?? _sourceAcc.name;

  String get _refDigits => _ref.text.replaceAll(RegExp(r'\D'), '');
  bool get _memberComplete => _refDigits.length == 10;
  bool get _loanRefComplete => _ref.text.trim().length >= 6;

  _Loan? get _selectedLoan {
    if (!_isLoan) return null;
    if (_payFor == 1) return _loanRefComplete ? _otherLoan : null;
    final loans = _myLoans;
    return loans.isEmpty ? null : loans[_loan.clamp(0, loans.length - 1)];
  }

  double get _value => parseAmount(_amount.text);
  bool get _exceedBalance => _value > _sourceAcc.balance;
  bool get _exceedLoan =>
      _selectedLoan != null && _value > _selectedLoan!.outstanding;

  String? get _amountError => _exceedBalance
      ? 'ยอดเงินในบัญชีไม่เพียงพอ'
      : _exceedLoan
      ? 'จำนวนเงินเกินยอดหนี้คงเหลือ'
      : null;

  bool get _valid {
    if (_value <= 0 || _amountError != null) return false;
    return switch (_option) {
      1 => _payFor == 0 ? _myShare != null : _memberComplete,
      2 => _selectedLoan != null,
      _ => false,
    };
  }

  @override
  void dispose() {
    _ref.dispose();
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  void _reset({int? option, int? payFor, int loan = 0}) {
    FocusScope.of(context).unfocus();
    final carouselBefore = _showLoanCarousel;
    setState(() {
      _option = option ?? _option;
      _payFor = payFor ?? _payFor;
      _ref.clear();
      _amount.clear();
      _note.clear();
      // carousel สลับชนิด (บัญชี <-> สัญญา) = สร้างใหม่ ให้ index ตรงกับใบที่แสดง
      // ถ้าชนิดเดิม carousel ยังค้างหน้าเดิมอยู่ ห้ามรีเซ็ต
      if (_showLoanCarousel != carouselBefore) {
        _loan = loan;
        _source = 0;
      }
    });
  }

  void _setAmount(double v) =>
      setState(() => _amount.text = v.toStringAsFixed(2));

  void _submit() {
    // จาก/ไปยัง แสดงเป็นบล็อกแนวตั้งมีโลโก้ (FlowFromTo) แทนแถวข้อความ
    final from = FlowParty(
      name: _sourceAcc.name,
      accountNo: AccountNoFormat.format(_sourceAcc.accountNo),
    );
    final note = [
      if (_note.text.isNotEmpty) ReceiptRow('บันทึกช่วยจำ', _note.text),
    ];

    final List<ReceiptRow> rows;
    final FlowParty to;
    final String success;
    if (_isLoan) {
      final loan = _selectedLoan!;
      success = 'ชำระสินเชื่อสำเร็จ';
      to = FlowParty(name: loan.type, accountNo: 'สัญญา ${loan.contractNo}');
      rows = [
        ReceiptRow('ชื่อผู้กู้', _payFor == 0 ? _selfName : _otherBorrower),
        ReceiptRow('หนี้คงเหลือหลังชำระ', baht(loan.outstanding - _value)),
        ...note,
      ];
    } else {
      success = 'ชำระหุ้นสำเร็จ';
      final shareNo = _payFor == 0
          ? _myShare!.shareNoFormatted
          : ShareNoFormat.format(_refDigits);
      to = FlowParty(name: 'หุ้นสหกรณ์', accountNo: 'เลขที่หุ้น $shareNo');
      rows = [
        ReceiptRow('ชื่อสมาชิก', _payFor == 0 ? _selfName : _otherMemberName),
        ...note,
      ];
    }

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => FlowConfirmPage(
          amount: _value,
          amountLabel: 'จำนวนเงินที่ชำระ',
          confirmLabel: 'ยืนยันการชำระ',
          successTitle: success,
          pinSubtitle: 'เพื่อยืนยันการชำระ ${baht(_value)}',
          from: from,
          to: to,
          rows: rows,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    context.watch<MemberShareCubit>();
    context.watch<LoanContactCubit>();
    return FlowPageLayout(
      title: 'ชำระเงิน',
      top: _showLoanCarousel ? _loanTop() : _accountTop(),
      sheet: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          FlowOptionCircles(
            options: _options,
            selected: _option,
            onChanged: (i) => _reset(option: i, payFor: 0),
          ),
          const Gap(16),
          ...switch (_option) {
            0 => _favoriteContent(),
            1 => _shareContent(),
            _ =>
              PaymentPage.loanPaymentEnabled
                  ? _loanContent()
                  : [const _LoanPaymentUnavailable()],
          },
        ],
      ),
      bottom: _option == 0 || (_isLoan && !PaymentPage.loanPaymentEnabled)
          ? null
          : FlowPrimaryButton(
              label: 'ถัดไป',
              onPressed: _valid ? _submit : null,
            ),
    );
  }

  // ---- ส่วนบน ----

  Widget _accountTop() => SquareCardCarousel(
    key: const ValueKey('accounts'),
    items: accountCards(widget.accounts),
    onChanged: (i) => setState(() => _source = i),
  );

  Widget _loanTop() {
    final loans = _myLoans;
    if (loans.isNotEmpty) {
      return SquareCardCarousel(
        key: const ValueKey('loans'),
        initialIndex: _loan.clamp(0, loans.length - 1),
        items: [
          for (final l in loans)
            SquareCardItem(
              label: l.type,
              title: 'หนี้คงเหลือ ${baht(l.outstanding)}',
              subtitle: 'สัญญา ${l.contractNo} · ค่างวด ${baht(l.installment)}',
            ),
        ],
        onChanged: (i) => setState(() {
          _loan = i;
          _amount.clear();
        }),
      );
    }
    // ยังไม่มีการ์ดให้แสดง — กันที่ไว้เท่าความสูง carousel ไม่ให้หน้ากระโดด
    final height = MediaQuery.of(context).size.width * 0.4 + 60;
    return SizedBox(
      height: height,
      child: Center(
        child: switch (_loanState) {
          LoanContactFailure(:final message) => ErrorView(
            message: message,
            dense: true,
            onRetry: () => context.read<LoanContactCubit>().load(),
          ),
          LoanContactLoaded() => Text(
            'ไม่มีสัญญาสินเชื่อที่ต้องชำระ',
            style: AppTextStyles.s14.copyWith(color: AppColors.textSecondary),
          ),
          _ => const CircularProgressIndicator(color: AppColors.primary),
        },
      ),
    );
  }

  // ---- ชำระให้ใคร ----

  Widget _payForPicker({required bool loan}) => FlowPickerField(
    label: 'ชำระให้',
    sheetTitle: loan ? 'ชำระสินเชื่อให้ใคร' : 'ชำระหุ้นให้ใคร',
    selected: _payFor,
    onChanged: (i) => _reset(payFor: i),
    options: [
      FlowPickerOption(
        'ตนเอง',
        HugeIcons.strokeRoundedUser,
        subtitle: loan ? 'เลือกจากสัญญาของคุณ' : _selfName,
      ),
      FlowPickerOption(
        loan ? 'ผู้กู้ท่านอื่น' : 'สมาชิกท่านอื่น',
        HugeIcons.strokeRoundedUserGroup,
        subtitle: loan ? 'กรอกเลขที่อ้างอิงสัญญา' : 'กรอกเลขที่สมาชิก 10 หลัก',
      ),
    ],
  );

  // ---- ยอดชำระสินเชื่อ (แบบเดียวกับช่อง ชำระให้) ----

  /// เลือกตามงวด / ปิดยอด จะเติมจำนวนเงินให้; กำหนดเอง = กรอกในช่องจำนวนเงินเอง
  /// ตัวที่เลือกอยู่คำนวณจากยอดในช่อง — พิมพ์ยอดอื่นเองจะกลายเป็น "กำหนดเอง"
  Widget _loanAmountPicker(_Loan loan) {
    final presets = <(FlowPickerOption, double)>[
      if (loan.installment > 0)
        (
          FlowPickerOption(
            'ชำระตามงวด',
            HugeIcons.strokeRoundedCalendar03,
            subtitle: baht(loan.installment),
          ),
          loan.installment,
        ),
      (
        FlowPickerOption(
          'ปิดยอดทั้งหมด',
          HugeIcons.strokeRoundedCheckmarkBadge01,
          subtitle: baht(loan.outstanding),
        ),
        loan.outstanding,
      ),
    ];
    final custom = presets.length;
    final match = presets.indexWhere((p) => _value > 0 && _value == p.$2);

    return FlowPickerField(
      label: 'ยอดชำระ',
      sheetTitle: 'เลือกยอดชำระ',
      selected: match >= 0 ? match : custom,
      onChanged: (i) {
        if (i < custom) {
          _setAmount(presets[i].$2);
        } else {
          setState(() => _amount.clear());
        }
      },
      options: [
        for (final p in presets) p.$1,
        const FlowPickerOption(
          'กำหนดเอง',
          HugeIcons.strokeRoundedEdit02,
          subtitle: 'กรอกจำนวนเงินเอง',
        ),
      ],
    );
  }

  // ---- เนื้อหาแต่ละตัวเลือก ----

  List<Widget> _favoriteContent() {
    final share = _myShare;
    final loans = _myLoans;
    final tiles = <Widget>[
      if (share != null && (share.shrBth ?? 0) > 0)
        FavoriteTile(
          name: 'ชำระหุ้นรายเดือน',
          subtitle:
              'เลขที่หุ้น ${share.shareNoFormatted} · ${baht(share.shrBth!)}',
          tag: 'หุ้น',
          onTap: () {
            _reset(option: 1, payFor: 0);
            _setAmount(share.shrBth!);
          },
        ),
      for (var i = 0; i < loans.length; i++)
        if (loans[i].installment > 0)
          FavoriteTile(
            name: loans[i].type,
            subtitle:
                'สัญญา ${loans[i].contractNo} · ${baht(loans[i].installment)}',
            tag: 'สินเชื่อ',
            onTap: () {
              _reset(option: 2, payFor: 0, loan: i);
              _setAmount(loans[i].installment);
            },
          ),
    ];
    if (tiles.isNotEmpty) return tiles;

    final loading =
        _shareState is MemberShareLoading || _loanState is LoanContactLoading;
    return [
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 32),
        child: Center(
          child: loading
              ? const CircularProgressIndicator(color: AppColors.primary)
              : Text(
                  'ยังไม่มีรายการโปรด',
                  style: AppTextStyles.s14.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
        ),
      ),
    ];
  }

  List<Widget> _shareContent() {
    final share = _myShare;
    final monthly = share?.shrBth ?? 0;
    return [
      _payForPicker(loan: false),
      const Gap(14),
      if (_payFor == 0)
        switch (_shareState) {
          MemberShareFailure(:final message) => ErrorView(
            message: message,
            dense: true,
            onRetry: () => context.read<MemberShareCubit>().load(),
          ),
          MemberShareLoaded() when share == null => Text(
            'ไม่พบข้อมูลหุ้นของคุณ กรุณาติดต่อสหกรณ์',
            style: AppTextStyles.s14.copyWith(color: AppColors.textSecondary),
          ),
          MemberShareLoaded() => FlowInfoBox(
            children: [
              DetailRow.aligned(
                label: 'เลขที่หุ้น',
                value: share!.shareNoFormatted,
              ),

              if (monthly > 0)
                DetailRow.aligned(
                  label: 'ค่าหุ้นรายเดือน',
                  value: baht(monthly),
                ),
            ],
          ),
          _ => const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            ),
          ),
        }
      else ...[
        FlowTextField(
          label: 'เลขที่สมาชิก 10 หลัก',
          hint: 'กรอกเลขที่สมาชิก',
          controller: _ref,
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(10),
          ],
          onChanged: (_) => setState(() {}),
          errorText: _ref.text.isNotEmpty && !_memberComplete
              ? 'เลขที่สมาชิกต้องมี 10 หลัก'
              : null,
        ),
        if (_memberComplete) const FlowVerifiedName(_otherMemberName),
      ],
      const Gap(16),
      FlowAmountField(
        label: 'จำนวนเงินที่ชำระ (บาท)',
        controller: _amount,
        onChanged: (_) => setState(() {}),
        errorText: _amountError,
      ),
      if (_payFor == 0 && monthly > 0) ...[
        const Gap(10),
        Wrap(
          spacing: 8,
          children: [
            FlowChip(
              label: 'ตามรายเดือน',
              selected: _value == monthly,
              onTap: () => _setAmount(monthly),
            ),
          ],
        ),
      ],
      const Gap(16),
      FlowTextField(
        label: 'บันทึกช่วยจำ',
        hint: 'ไม่บังคับ',
        controller: _note,
      ),
    ];
  }

  List<Widget> _loanContent() {
    final loan = _selectedLoan;
    return [
      const Gap(14),
      _payForPicker(loan: true),
      const Gap(14),
      if (_payFor == 1) ...[
        FlowTextField(
          label: 'เลขที่อ้างอิง',
          hint: 'กรอกเลขที่อ้างอิง',
          controller: _ref,
          onChanged: (_) => setState(() {}),
          // TODO: สแกนบาร์โค้ด/QR ใบแจ้งหนี้
          suffixIcon: const FlowScanButton(),
        ),
        if (loan != null) ...[
          const FlowVerifiedName(_otherBorrower),
          const Gap(10),
        ],
        const Gap(6),
      ],
      FlowInfoBox(
        children: [
          DetailRow.aligned(
            label: 'ยอดที่ใช้ได้',
            value: baht(_sourceAcc.balance),
          ),
          if (loan != null && _payFor == 1) ...[
            DetailRow.aligned(label: 'เลขที่สัญญา', value: loan.contractNo),
            DetailRow.aligned(
              label: 'หนี้คงเหลือ',
              value: baht(loan.outstanding),
            ),
          ],
        ],
      ),
      const Gap(16),
      if (loan != null) ...[_loanAmountPicker(loan), const Gap(14)],
      FlowAmountField(
        label: 'จำนวนเงินที่ชำระ (บาท)',
        controller: _amount,
        onChanged: (_) => setState(() {}),
        errorText: _amountError,
      ),
      const Gap(16),
      FlowTextField(
        label: 'บันทึกช่วยจำ',
        hint: 'ไม่บังคับ',
        controller: _note,
      ),
    ];
  }
}

class _LoanPaymentUnavailable extends StatelessWidget {
  const _LoanPaymentUnavailable();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Column(
        children: [
          const Icon(
            Icons.build_circle_outlined,
            size: 56,
            color: AppColors.disabled,
          ),
          const Gap(12),
          Text(
            'ระบบชำระสินเชื่อขณะนี้ปิดปรับปรุงชั่วคราว',
            textAlign: TextAlign.center,
            style: AppTextStyles.s14.copyWith(color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

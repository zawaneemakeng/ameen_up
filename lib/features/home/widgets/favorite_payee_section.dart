import 'package:ameenx/core/theme/app_colors.dart';
import 'package:ameenx/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:hugeicons/hugeicons.dart';

/// ธนาคารปลายทาง
///
/// [logo] = ไฟล์รูปในแอป วางไว้ที่ assets/banks/ ตามชื่อด้านล่าง (เช่น assets/banks/kbank.png)
/// ถ้ายังไม่มีไฟล์ จะแสดงวงกลมสีประจำธนาคาร + ตัวย่อแทน
class _Bank {
  final String shortName;
  final Color color;
  final Color textColor;
  final String? logo;

  const _Bank(
    this.shortName,
    this.color, {
    this.textColor = Colors.white,
    this.logo,
  });
}

// โลโก้แบบมีพื้นเขียวเต็มกรอบ — ใช้เต็มวงกลมเหมือนไอคอนธนาคารอื่น
const _ameen = _Bank('AM', AppColors.logoGreen, logo: 'assets/logo/logo.png');
const _kbank = _Bank('K', Color(0xFF138F2D), logo: 'assets/banks/kbank.png');
const _scb = _Bank('SCB', Color(0xFF4E2E7F), logo: 'assets/banks/scb.png');
const _bbl = _Bank('BBL', Color(0xFF1E4598), logo: 'assets/banks/bbl.png');
const _ktb = _Bank('KTB', Color(0xFF1BA5E1), logo: 'assets/banks/ktb.png');
const _bay = _Bank(
  'BAY',
  Color(0xFFFEC43B),
  textColor: Color(0xFF5A4300),
  logo: 'assets/banks/bay.png',
);
const _ttb = _Bank('ttb', Color(0xFF0B2E6B), logo: 'assets/banks/ttb.png');
const _gsb = _Bank('GSB', Color(0xFFEB198D), logo: 'assets/banks/gsb.png');

/// รายการโปรด (บัญชีผู้รับโปรด) — ตอนนี้เป็น mock UI สำหรับนำเสนอลูกค้า
/// TODO: ต่อ API จริงเมื่อ backend พร้อม (ใช้รหัสธนาคารจาก API เลือก [_Bank])
class _FavoritePayee {
  final String name;
  final _Bank bank;
  const _FavoritePayee(this.name, this.bank);
}

const _mockPayees = <_FavoritePayee>[
  _FavoritePayee('สมชาย', _ameen),
  _FavoritePayee('สมหญิง', _kbank),
  _FavoritePayee('มานะ', _scb),
  _FavoritePayee('วิไล', _bbl),
  _FavoritePayee('ประเสริฐ', _ktb),
  _FavoritePayee('อารีย์', _bay),
  _FavoritePayee('ธนา', _ttb),
  _FavoritePayee('กมล', _gsb),
];

const double _avatarSize = 46;

class FavoritePayeeSection extends StatelessWidget {
  const FavoritePayeeSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'รายการโปรด',
                  style: AppTextStyles.s16.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  'ดูทั้งหมด',
                  style: AppTextStyles.s12.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const Gap(12),
          SizedBox(
            height: _avatarSize + 32,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _mockPayees.length + 1,
              separatorBuilder: (_, _) => const Gap(16),
              itemBuilder: (_, i) => i == 0
                  ? const _AddPayeeTile()
                  : _PayeeTile(payee: _mockPayees[i - 1]),
            ),
          ),
        ],
      ),
    );
  }
}

class _PayeeTile extends StatelessWidget {
  final _FavoritePayee payee;
  const _PayeeTile({required this.payee});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: _avatarSize + 8,
      child: Column(
        children: [
          _BankIcon(bank: payee.bank),
          const Gap(6),
          Text(
            payee.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.s12.copyWith(color: AppColors.textPrimary),
          ),
        ],
      ),
    );
  }
}

class _BankIcon extends StatelessWidget {
  final _Bank bank;
  const _BankIcon({required this.bank});

  @override
  Widget build(BuildContext context) {
    final logo = bank.logo;
    final fallback = _initials();
    Widget? image;
    if (logo != null) {
      image = Image.asset(
        logo,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => fallback,
      );
    }

    return Container(
      width: _avatarSize,
      height: _avatarSize,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(color: bank.color, shape: BoxShape.circle),
      child: image == null ? fallback : SizedBox.expand(child: image),
    );
  }

  Widget _initials() => Center(
    child: Padding(
      padding: const EdgeInsets.all(8),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          bank.shortName,
          style: AppTextStyles.s16.copyWith(
            color: bank.textColor,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    ),
  );
}

class _AddPayeeTile extends StatelessWidget {
  const _AddPayeeTile();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: _avatarSize + 8,
      child: Column(
        children: [
          CustomPaint(
            painter: _DashedCirclePainter(color: AppColors.textSecondary),
            child: const SizedBox(
              width: _avatarSize,
              height: _avatarSize,
              child: Center(
                child: HugeIcon(
                  icon: HugeIcons.strokeRoundedAdd01,
                  size: 20,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ),
          const Gap(6),
          Text(
            'เพิ่ม',
            style: AppTextStyles.s12.copyWith(color: AppColors.textPrimary),
          ),
        ],
      ),
    );
  }
}

class _DashedCirclePainter extends CustomPainter {
  final Color color;
  const _DashedCirclePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    final radius = size.width / 2 - 1;
    final center = size.center(Offset.zero);
    const dashCount = 24;
    const sweep = 3.14159265 * 2 / dashCount;
    for (var i = 0; i < dashCount; i++) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        i * sweep,
        sweep * 0.55,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_DashedCirclePainter old) => old.color != color;
}

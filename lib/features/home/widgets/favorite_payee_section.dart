import 'package:ameenx/core/theme/app_colors.dart';
import 'package:ameenx/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:hugeicons/hugeicons.dart';

/// รายการโปรด (บัญชีผู้รับโปรด) — ตอนนี้เป็น mock UI สำหรับนำเสนอลูกค้า
/// TODO: ต่อ API จริงเมื่อ backend พร้อม (รูปจาก randomuser.me เป็นรูปฟรีใช้ชั่วคราว)
class _FavoritePayee {
  final String name;
  final String photoUrl;
  const _FavoritePayee(this.name, this.photoUrl);
}

const _mockPayees = <_FavoritePayee>[
  _FavoritePayee('สมชาย', 'https://randomuser.me/api/portraits/men/32.jpg'),
  _FavoritePayee('สมหญิง', 'https://randomuser.me/api/portraits/women/44.jpg'),
  _FavoritePayee('มานะ', 'https://randomuser.me/api/portraits/men/75.jpg'),
  _FavoritePayee('วิไล', 'https://randomuser.me/api/portraits/women/68.jpg'),
  _FavoritePayee('ประเสริฐ', 'https://randomuser.me/api/portraits/men/12.jpg'),
];

const double _avatarSize = 56;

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
            height: 88,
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
          ClipOval(
            child: Image.network(
              payee.photoUrl,
              width: _avatarSize,
              height: _avatarSize,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Container(
                width: _avatarSize,
                height: _avatarSize,
                color: AppColors.primary.withValues(alpha: 0.12),
                alignment: Alignment.center,
                child: Text(
                  payee.name.characters.first,
                  style: AppTextStyles.s16.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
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
                  size: 24,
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

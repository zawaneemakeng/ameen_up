import 'package:ameenx/core/theme/app_colors.dart';
import 'package:ameenx/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:gap/gap.dart';

class HomeMenuButton extends StatelessWidget {
  final dynamic icon;
  final String label;
  final VoidCallback onTap;

  /// สีวงกลมรองไอคอน — หน้า Home ใช้ขาว; บนพื้นขาวส่งสีอื่นเข้ามา ไม่งั้นวงกลมกลืนหาย
  final Color backgroundColor;

  /// ขนาดวงกลม — หน้า Home 62; จุดอื่นย่อได้ (ไอคอนย่อตามสัดส่วน)
  final double circleSize;

  /// สูงคงที่ให้แถวเมนูหน้า Home เรียงตรงกัน; null = สูงตามเนื้อหา
  final double? height;

  const HomeMenuButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.backgroundColor = AppColors.white,
    this.circleSize = 62,
    this.height = 110,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        height: height,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: circleSize,
              height: circleSize,
              decoration: BoxDecoration(
                color: backgroundColor,
                borderRadius: BorderRadius.circular(circleSize / 2),
              ),
              alignment: Alignment.center,
              child: HugeIcon(
                icon: icon,
                size: circleSize * 0.48,
                color: AppColors.primary,
              ),
            ),
            Gap(circleSize < 62 ? 6 : 8),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.visible,
              style: AppTextStyles.s13.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w500,
                height: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

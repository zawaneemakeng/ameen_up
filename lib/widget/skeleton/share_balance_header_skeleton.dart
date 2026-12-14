import 'package:ameenx/core/theme/app_colors.dart';
import 'package:ameenx/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:skeletonizer/skeletonizer.dart';

import 'skeleton_shimmer.dart';

class ShareBalanceHeaderSkeleton extends StatelessWidget {
  const ShareBalanceHeaderSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return SkeletonizerConfig(
      data: const SkeletonizerConfigData(effectResolver: ameenxShimmerEffect),
      child: Skeletonizer.zone(
        child: Column(
          children: [
            const Gap(22),

            // คงข้อความจริงไว้
            Text(
              'ยอดหุ้นสะสม (บาท)',
              style: AppTextStyles.s14.copyWith(color: AppColors.textSecondary),
            ),

            const Gap(8),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // แทน visibility icon
                Bone.circle(size: 22),
                const Gap(10),
                Bone(
                  width: 135,
                  height: 30,
                  borderRadius: BorderRadius.circular(6),
                ),
              ],
            ),
            const Gap(10),
            Bone(
              width: 100,
              height: 20,
              borderRadius: BorderRadius.circular(10),
            ),
            const Gap(50),
          ],
        ),
      ),
    );
  }
}

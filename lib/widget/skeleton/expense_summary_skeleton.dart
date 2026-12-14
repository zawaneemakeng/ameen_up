import 'package:flutter/material.dart';
import 'package:skeletonizer/skeletonizer.dart';

import 'skeleton_shimmer.dart';

class ExpenseSummarySkeleton extends StatelessWidget {
  const ExpenseSummarySkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return SkeletonizerConfig(
      data: const SkeletonizerConfigData(effectResolver: ameenxShimmerEffect),
      child: Skeletonizer.zone(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 10),
            // Progress bar
            Bone(
              width: double.infinity,
              height: 20,
              borderRadius: BorderRadius.circular(18),
            ),

            const SizedBox(height: 18),

            // Legend 3 ช่อง
            Row(
              children: const [
                Expanded(child: _ExpenseLegendSkeleton()),
                Expanded(child: _ExpenseLegendSkeleton()),
                Expanded(child: _ExpenseLegendSkeleton()),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ExpenseLegendSkeleton extends StatelessWidget {
  const _ExpenseLegendSkeleton();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // วงกลม + ชื่อ
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Bone.circle(size: 10),

            const SizedBox(width: 6),

            Bone(width: 42, height: 10, borderRadius: BorderRadius.circular(4)),
          ],
        ),

        const SizedBox(height: 6),

        // จำนวนเงิน
        Bone(width: 64, height: 14, borderRadius: BorderRadius.circular(4)),

        const SizedBox(height: 5),

        // %
        Bone(width: 28, height: 9, borderRadius: BorderRadius.circular(4)),
      ],
    );
  }
}

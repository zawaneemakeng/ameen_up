import 'package:flutter/material.dart';
import 'package:skeletonizer/skeletonizer.dart';

import 'skeleton_shimmer.dart';

/// Skeleton ของรายการ "ประวัติการจ่ายปันผล" ใช้ตอนกำลังโหลด แทน spinner เดิม
class DividendHistorySkeleton extends StatelessWidget {
  const DividendHistorySkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return SkeletonizerConfig(
      data: const SkeletonizerConfigData(effectResolver: ameenxShimmerEffect),
      child: Skeletonizer.zone(
        child: ListView.separated(
          padding: EdgeInsets.zero,
          itemCount: 5,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (_, _) => const _DividendCardSkeleton(),
        ),
      ),
    );
  }
}

class _DividendCardSkeleton extends StatelessWidget {
  const _DividendCardSkeleton();

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ซ้าย: เงินปันผลปี ... + อัตราปันผล
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Bone(
                width: 120,
                height: 16,
                borderRadius: BorderRadius.circular(4),
              ),
              const SizedBox(height: 6),
              Bone(
                width: 90,
                height: 12,
                borderRadius: BorderRadius.circular(4),
              ),
            ],
          ),
        ),

        const SizedBox(width: 12),

        // ขวา: จำนวนเงิน
        Bone(width: 70, height: 16, borderRadius: BorderRadius.circular(4)),
      ],
    );
  }
}

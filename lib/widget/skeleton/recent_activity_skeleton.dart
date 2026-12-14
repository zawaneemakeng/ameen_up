import 'package:flutter/material.dart';
import 'package:skeletonizer/skeletonizer.dart';

import 'skeleton_shimmer.dart';

class RecentActivitySkeleton extends StatelessWidget {
  const RecentActivitySkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return SkeletonizerConfig(
      data: const SkeletonizerConfigData(effectResolver: ameenxShimmerEffect),
      child: Skeletonizer.zone(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Bone(width: 60, height: 14, borderRadius: BorderRadius.circular(4)),

            const SizedBox(height: 10),

            const _RecentActivityItemSkeleton(),
            const _RecentActivityItemSkeleton(),
            const _RecentActivityItemSkeleton(),
            const _RecentActivityItemSkeleton(),
            const _RecentActivityItemSkeleton(),

            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _RecentActivityItemSkeleton extends StatelessWidget {
  const _RecentActivityItemSkeleton();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Bone(
                  width: 110,
                  height: 14,
                  borderRadius: BorderRadius.circular(4),
                ),

                const SizedBox(height: 6),

                Bone(
                  width: 85,
                  height: 12,
                  borderRadius: BorderRadius.circular(4),
                ),
              ],
            ),
          ),

          const SizedBox(width: 16),

          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Bone(
                width: 52,
                height: 12,
                borderRadius: BorderRadius.circular(4),
              ),

              const SizedBox(height: 6),

              Bone(
                width: 72,
                height: 14,
                borderRadius: BorderRadius.circular(4),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:skeletonizer/skeletonizer.dart';

import 'skeleton_shimmer.dart';

/// Skeleton หน้า "ติดต่อเรา" — เลียนแบบรูปทรงการ์ดสาขาจริง
class ContactUsSkeleton extends StatelessWidget {
  const ContactUsSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return SkeletonizerConfig(
      data: const SkeletonizerConfigData(effectResolver: ameenxShimmerEffect),
      child: Skeletonizer.zone(
        child: ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: 4,
          separatorBuilder: (_, _) => const SizedBox(height: 14),
          itemBuilder: (context, index) => const _BranchCardSkeleton(),
        ),
      ),
    );
  }
}

class _BranchCardSkeleton extends StatelessWidget {
  const _BranchCardSkeleton();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Bone(
                width: 40,
                height: 40,
                borderRadius: BorderRadius.circular(12),
              ),
              const SizedBox(width: 12),
              Bone(
                width: 140,
                height: 16,
                borderRadius: BorderRadius.circular(4),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(height: 1, color: Color(0xFFEAEAEA)),
          const SizedBox(height: 14),

          Bone(
            width: double.infinity,
            height: 13,
            borderRadius: BorderRadius.circular(4),
          ),
          const SizedBox(height: 10),
          Bone(width: 160, height: 13, borderRadius: BorderRadius.circular(4)),
          const SizedBox(height: 10),
          Bone(width: 160, height: 13, borderRadius: BorderRadius.circular(4)),
        ],
      ),
    );
  }
}

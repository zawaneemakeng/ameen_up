import 'package:flutter/material.dart';
import 'package:skeletonizer/skeletonizer.dart';

import 'skeleton_shimmer.dart';

class SharePaymentSkeleton extends StatelessWidget {
  const SharePaymentSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return SkeletonizerConfig(
      data: const SkeletonizerConfigData(effectResolver: ameenxShimmerEffect),
      child: Skeletonizer.zone(
        child: ListView(
          padding: const EdgeInsets.all(10),
          children: const [
            _SharePaymentDateGroupSkeleton(itemCount: 3),
            SizedBox(height: 4),
            _SharePaymentDateGroupSkeleton(itemCount: 2),
          ],
        ),
      ),
    );
  }
}

class _SharePaymentDateGroupSkeleton extends StatelessWidget {
  final int itemCount;

  const _SharePaymentDateGroupSkeleton({required this.itemCount});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // วันที่ เช่น "วันนี้", "10 ส.ค. 69"
          Bone(width: 72, height: 14, borderRadius: BorderRadius.circular(4)),

          const SizedBox(height: 10),

          for (int i = 0; i < itemCount; i++) ...[
            const _SharePaymentItemSkeleton(),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}

class _SharePaymentItemSkeleton extends StatelessWidget {
  const _SharePaymentItemSkeleton();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // ซ้าย: ชำระหุ้น
        Expanded(
          child: Bone(
            width: 80,
            height: 16,
            borderRadius: BorderRadius.circular(4),
          ),
        ),

        const SizedBox(width: 16),

        // ขวา: เวลา + จำนวนเงิน
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Bone(width: 48, height: 12, borderRadius: BorderRadius.circular(4)),

            const SizedBox(height: 5),

            Bone(width: 84, height: 16, borderRadius: BorderRadius.circular(4)),
          ],
        ),
      ],
    );
  }
}

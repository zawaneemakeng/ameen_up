import 'package:flutter/material.dart';
import 'package:skeletonizer/skeletonizer.dart';

import 'skeleton_shimmer.dart';

class AccountTransactionSkeleton extends StatelessWidget {
  const AccountTransactionSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return SkeletonizerConfig(
      data: const SkeletonizerConfigData(effectResolver: ameenxShimmerEffect),
      child: Skeletonizer.zone(
        child: ListView(
          padding: const EdgeInsets.all(10),
          children: const [
            _AccountTransactionDateSkeleton(itemCount: 3),

            SizedBox(height: 4),

            _AccountTransactionDateSkeleton(itemCount: 2),
          ],
        ),
      ),
    );
  }
}

class _AccountTransactionDateSkeleton extends StatelessWidget {
  final int itemCount;

  const _AccountTransactionDateSkeleton({required this.itemCount});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // วันที่ เช่น วันนี้ / 10 ส.ค. 69
          Bone(width: 70, height: 14, borderRadius: BorderRadius.circular(4)),

          const SizedBox(height: 12),

          for (int i = 0; i < itemCount; i++) ...[
            const _AccountTransactionCardSkeleton(),
            const SizedBox(height: 16),
          ],
        ],
      ),
    );
  }
}

class _AccountTransactionCardSkeleton extends StatelessWidget {
  const _AccountTransactionCardSkeleton();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // ชื่อรายการ เช่น ฝากเงิน / ถอนเงิน
        Expanded(
          child: Bone(
            width: 120,
            height: 16,
            borderRadius: BorderRadius.circular(4),
          ),
        ),

        const SizedBox(width: 16),

        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            // เวลา
            Bone(width: 50, height: 12, borderRadius: BorderRadius.circular(4)),

            const SizedBox(height: 5),

            // จำนวนเงิน
            Bone(width: 90, height: 16, borderRadius: BorderRadius.circular(4)),
          ],
        ),

        const SizedBox(width: 8),

        // ลูกศร expand — ใช้ Bone ไม่ใช่ Icon ของจริง
        // ตอนโหลดยังไม่มีรายการให้กด การโชว์ลูกศรจริงทำให้ดูเหมือนกดได้แล้ว
        // (ขนาด 22 เท่ากับ Icon ในแถวจริง เพื่อให้ความกว้างแถวไม่ขยับตอนโหลดเสร็จ)
        const Bone.icon(size: 22),
      ],
    );
  }
}

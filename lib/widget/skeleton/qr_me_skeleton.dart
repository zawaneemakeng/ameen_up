import 'package:ameenx/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:skeletonizer/skeletonizer.dart';

import 'skeleton_shimmer.dart';

class QrMeSkeleton extends StatelessWidget {
  const QrMeSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return SkeletonizerConfig(
      data: const SkeletonizerConfigData(effectResolver: ameenxShimmerEffect),
      child: Skeletonizer.zone(child: const _QrEntryCardSkeleton()),
    );
  }
}

class _QrEntryCardSkeleton extends StatelessWidget {
  const _QrEntryCardSkeleton();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // UI จริง
          Container(height: 4, color: AppColors.primary),

          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ชื่อสมาชิก
                      Bone(
                        width: 145,
                        height: 16,
                        borderRadius: BorderRadius.circular(4),
                      ),

                      const SizedBox(height: 8),

                      // subtitle
                      Bone(
                        width: 185,
                        height: 12,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ],
                  ),
                ),

                // ลูกศร — ใช้ Bone ไม่ใช่ Icon ของจริง
                // Skeletonizer แปลงเฉพาะ Bone ส่วน Icon จะโผล่ชัดอยู่ตัวเดียว
                // กลางแถบ shimmer (size 24 = ค่า default ของ Icon ในแถวจริง)
                const Bone.icon(size: 24),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:ameenx/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:skeletonizer/skeletonizer.dart';

import 'skeleton_shimmer.dart';

class SavingAccountSkeleton extends StatelessWidget {
  const SavingAccountSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return SkeletonizerConfig(
      data: const SkeletonizerConfigData(effectResolver: ameenxShimmerEffect),
      child: Skeletonizer.zone(
        child: Column(
          children: [
            LayoutBuilder(
              builder: (context, constraints) {
                final pageWidth = constraints.maxWidth;
                // ⚠️ ต้องตรงกับ CarouselOptions.height ใน saving_account_page.dart
                // ของเดิมเป็น 0.7 ทำให้กล่อง skeleton สูงกว่าการ์ดจริง แล้วเลย์เอาต์
                // กระตุกตอนโหลดเสร็จ
                final carouselHeight = pageWidth * 0.6;

                return SizedBox(
                  height: carouselHeight,
                  child: const _SavingAccountCardSkeleton(),
                );
              },
            ),

            const Gap(20),

            Expanded(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                ),
                child: const _AccountHistorySkeleton(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SavingAccountCardSkeleton extends StatelessWidget {
  const _SavingAccountCardSkeleton();

  @override
  Widget build(BuildContext context) {
    return FractionallySizedBox(
      widthFactor: 0.8,
      child: Column(
        children: [
          Expanded(
            child: Center(
              child: AspectRatio(
                aspectRatio: 1,
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: FractionallySizedBox(
                    widthFactor: 0.9,
                    heightFactor: 0.9,
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Stack(
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // ประเภทบัญชี
                              Bone(
                                width: 100,
                                height: 24,
                                borderRadius: BorderRadius.circular(20),
                              ),

                              const SizedBox(height: 8),

                              // เลขบัญชี
                              Bone(
                                width: 120,
                                height: 12,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ],
                          ),

                          // ตำแหน่ง Logo
                          Align(
                            alignment: const Alignment(0, 0.8),
                            child: FractionallySizedBox(
                              widthFactor: 0.7,
                              child: Bone(
                                width: double.infinity,
                                height: 42,
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),

          // ระยะและลำดับตามการ์ดจริง: ยอดเงิน (s14) อยู่บน ชื่อบัญชี (s12) อยู่ล่าง
          // คั่นด้วย spacing 2 ไม่ใช่ 8 — ของเดิมสลับลำดับและเว้นห่างเกิน
          const SizedBox(height: 14),

          // ยอดเงิน
          Bone(width: 110, height: 14, borderRadius: BorderRadius.circular(4)),

          const SizedBox(height: 2),

          // ชื่อบัญชี
          Bone(width: 150, height: 12, borderRadius: BorderRadius.circular(4)),

          const SizedBox(height: 4),
        ],
      ),
    );
  }
}

class _AccountHistorySkeleton extends StatelessWidget {
  const _AccountHistorySkeleton();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // หัวข้อ
        Bone(width: 130, height: 16, borderRadius: BorderRadius.circular(4)),

        const SizedBox(height: 20),

        // วันที่
        Bone(width: 65, height: 13, borderRadius: BorderRadius.circular(4)),

        const SizedBox(height: 12),

        const _AccountTransactionItemSkeleton(),
        const _AccountTransactionItemSkeleton(),
        const _AccountTransactionItemSkeleton(),
        const _AccountTransactionItemSkeleton(),
      ],
    );
  }
}

class _AccountTransactionItemSkeleton extends StatelessWidget {
  const _AccountTransactionItemSkeleton();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Bone(
                  width: 115,
                  height: 14,
                  borderRadius: BorderRadius.circular(4),
                ),

                const SizedBox(height: 6),

                Bone(
                  width: 80,
                  height: 11,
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
                width: 50,
                height: 11,
                borderRadius: BorderRadius.circular(4),
              ),

              const SizedBox(height: 6),

              Bone(
                width: 82,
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

import 'package:ameenx/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:skeletonizer/skeletonizer.dart';

import 'skeleton_shimmer.dart';

class LoanSkeleton extends StatelessWidget {
  const LoanSkeleton({super.key});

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
                // ⚠️ ต้องตรงกับ CarouselOptions.height ใน loan_contact_page.dart
                // ของเดิมเป็น 0.7 ทำให้กล่อง skeleton สูงกว่าการ์ดจริง
                final carouselHeight = pageWidth * 0.6;

                return SizedBox(
                  height: carouselHeight,
                  child: const _LoanCardSkeleton(),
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
                child: const _LoanPaymentHistorySkeleton(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LoanCardSkeleton extends StatelessWidget {
  const _LoanCardSkeleton();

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
                // ⚠️ การ์ดจริงไม่มี padding ที่กล่องนอก และกล่องในเป็น
                // Center(AspectRatio(1)) ไม่ใช่ FractionallySizedBox(0.9)
                // ของเดิมจึงได้กล่องในเล็กกว่าจริงอย่างเห็นได้ชัด
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Center(
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Stack(
                          children: [
                            // ป้ายประเภทสินเชื่อ มุมบนซ้าย
                            Align(
                              alignment: Alignment.topLeft,
                              child: Bone(
                                width: 100,
                                height: 24,
                                borderRadius: BorderRadius.circular(20),
                              ),
                            ),

                            Align(
                              alignment: const Alignment(0, 0.2),
                              child: FractionallySizedBox(
                                widthFactor: 0.45,
                                heightFactor: 0.45,
                                child: Bone(
                                  width: double.infinity,
                                  height: double.infinity,
                                  borderRadius: BorderRadius.circular(16),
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
          ),

          // ท้ายการ์ดจริง: SizedBox(12) แล้ว Column(spacing: 2) สองบรรทัด s14
          const SizedBox(height: 12),

          // ชื่อสินเชื่อ
          Bone(width: 140, height: 14, borderRadius: BorderRadius.circular(4)),

          const SizedBox(height: 2),

          // ยอดหนี้คงเหลือ
          Bone(width: 170, height: 14, borderRadius: BorderRadius.circular(4)),
        ],
      ),
    );
  }
}

class _LoanPaymentHistorySkeleton extends StatelessWidget {
  const _LoanPaymentHistorySkeleton();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // หัวข้อ "ประวัติเคลื่อนไหว" + ตัวเลือกปี (เทียบ YearSelector จริง)
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Bone(
              width: 130,
              height: 16,
              borderRadius: BorderRadius.circular(4),
            ),
            Bone(width: 60, height: 16, borderRadius: BorderRadius.circular(4)),
          ],
        ),

        const SizedBox(height: 20),

        // วันที่
        Bone(width: 65, height: 13, borderRadius: BorderRadius.circular(4)),

        const SizedBox(height: 12),

        const _LoanPaymentItemSkeleton(),
        const _LoanPaymentItemSkeleton(),
        const _LoanPaymentItemSkeleton(),
      ],
    );
  }
}

class _LoanPaymentItemSkeleton extends StatelessWidget {
  const _LoanPaymentItemSkeleton();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Bone(
              width: 100,
              height: 14,
              borderRadius: BorderRadius.circular(4),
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

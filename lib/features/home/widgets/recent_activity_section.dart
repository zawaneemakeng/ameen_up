import 'package:ameenx/core/router/app_routes.dart';
import 'package:ameenx/core/router/step_up_navigation.dart';
import 'package:ameenx/core/theme/app_colors.dart';
import 'package:ameenx/core/theme/app_text_styles.dart';
import 'package:ameenx/features/home/cubit/recent_activity_cubit/recent_activity_cubit.dart';
import 'package:ameenx/features/home/widgets/recent_activity_list.dart';
import 'package:ameenx/widget/app_topic.dart';
import 'package:ameenx/widget/skeleton/recent_activity_skeleton.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// step_up_token หมดอายุ -> ขอ PIN ใหม่ แล้วโหลดซ้ำถ้าผ่าน
///
/// ⚠️ ใช้ ensureStepUp() ไม่ใช่ push หน้า PIN ตรงๆ เพราะการ์ดอื่นบนหน้า Home
/// (เช่น สินทรัพย์และการลงทุน) หมดอายุพร้อมกันและจะขอ step-up มาพร้อมกัน —
/// ensureStepUp รวมคำขอที่ค้างอยู่ให้เหลือครั้งเดียว ไม่งั้นหน้า PIN ซ้อนกัน
Future<void> _askStepUp(BuildContext context) async {
  final cubit = context.read<RecentActivityCubit>();
  final unlocked = await ensureStepUp(context);
  if (!context.mounted) return;
  // ยกเลิก -> cancelStepUp() เปลี่ยนเป็น failure ที่ needsStepUp=false
  // การ์ดจะโชว์ปุ่ม "ลองใหม่" แทน ไม่วนขอ PIN ซ้ำ
  unlocked ? cubit.load() : cubit.cancelStepUp();
}

const int _homeItemLimit = 5;

class RecentActivitySection extends StatelessWidget {
  const RecentActivitySection({super.key});

  @override
  Widget build(BuildContext context) {
    // Layout บังคับยืนยันตัวตนมาแล้วตอนเข้า Home — แต่ step_up_token หมดอายุระหว่าง
    // ที่ผู้ใช้ค้างอยู่หน้านี้ได้ ต้องเด้งขอ PIN ใหม่เอง ไม่ใช่โชว์ข้อความ
    // "กรุณายืนยัน PIN อีกครั้ง" ทิ้งไว้ให้ผู้ใช้งงว่าต้องกดตรงไหน
    return BlocConsumer<RecentActivityCubit, RecentActivityState>(
      listener: (context, state) {
        if (state is RecentActivityFailure && state.needsStepUp) {
          _askStepUp(context);
        }
      },
      builder: (context, state) {
        final showViewAll =
            state is RecentActivityLoaded && state.items.isNotEmpty;

        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: Row(
                    children: [
                      Expanded(child: AppTopic(title: 'ประวัติทำรายการล่าสุด')),
                      if (showViewAll)
                        InkWell(
                          onTap: () =>
                              context.push(AppRoutes.recentActivityAll),
                          borderRadius: BorderRadius.circular(8),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 4,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'ดูทั้งหมด',
                                  style: AppTextStyles.s14.copyWith(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(width: 2),
                                Icon(
                                  Icons.chevron_right,
                                  size: 20,
                                  color: AppColors.primary,
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),

                switch (state) {
                  RecentActivityInitial() ||
                  RecentActivityLoading() => const RecentActivitySkeleton(),

                  RecentActivityLoaded(:final items) =>
                    items.isEmpty
                        ? const Padding(
                            padding: EdgeInsets.all(16),
                            child: Text('ยังไม่มีรายการล่าสุด'),
                          )
                        : RecentActivityList(items, limit: _homeItemLimit),

                  // needsStepUp = listener กำลังเด้งหน้า PIN อยู่ โชว์ skeleton คั่นไว้
                  // เหมือนตอนโหลด ไม่ต้องโชว์ข้อความ error ให้เห็นแวบนึงแล้วหายไป
                  RecentActivityFailure(:final message, :final needsStepUp) =>
                    needsStepUp
                        ? const RecentActivitySkeleton()
                        : RecentActivityErrorCard(
                            message: message,
                            onRetry: () =>
                                context.read<RecentActivityCubit>().load(),
                          ),
                },
              ],
            ),
          ),
        );
      },
    );
  }
}

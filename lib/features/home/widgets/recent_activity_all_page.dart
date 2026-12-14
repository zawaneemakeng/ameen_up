import 'package:ameenx/core/di/injection.dart';
import 'package:ameenx/core/router/step_up_navigation.dart';
import 'package:ameenx/core/theme/app_colors.dart';
import 'package:ameenx/features/home/cubit/recent_activity_cubit/recent_activity_cubit.dart';
import 'package:ameenx/features/home/widgets/recent_activity_list.dart';
import 'package:ameenx/widget/app_refresh.dart';
import 'package:ameenx/widget/select_date_sheet/year_selector.dart';
import 'package:ameenx/widget/splash_loading_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class RecentActivityAllPage extends StatelessWidget {
  const RecentActivityAllPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          getIt<RecentActivityCubit>()..load(year: DateTime.now().year),
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(title: Text('ประวัติทำรายการทั้งหมด')),
        body: BlocConsumer<RecentActivityCubit, RecentActivityState>(
          listener: (context, state) {
            if (state is RecentActivityFailure && state.needsStepUp) {
              _handleStepUpRequired(context);
            }
          },
          builder: (context, state) {
            final selectedYear = switch (state) {
              RecentActivityLoading(:final year) => year,
              RecentActivityLoaded(:final year) => year,
              RecentActivityFailure(:final year) => year,
              RecentActivityInitial() => DateTime.now().year,
            };

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                  child: YearSelector(
                    title: 'ประวัติทำรายการ',
                    selectedYear: selectedYear ?? DateTime.now().year,
                    onChanged: (year) =>
                        context.read<RecentActivityCubit>().load(year: year),
                  ),
                ),

                Expanded(
                  child: switch (state) {
                    RecentActivityInitial() || RecentActivityLoading() =>
                      const Center(child: LoadingView()),
                    RecentActivityLoaded(:final items) =>
                      items.isEmpty
                          ? AppRefresh(
                              onRefresh: () => context
                                  .read<RecentActivityCubit>()
                                  .load(year: selectedYear),
                              child: const AppRefreshFill(
                                child: Center(
                                  child: Text('ไม่มีรายการในปีที่เลือก'),
                                ),
                              ),
                            )
                          : AppRefresh(
                              onRefresh: () => context
                                  .read<RecentActivityCubit>()
                                  .load(year: selectedYear),
                              child: SingleChildScrollView(
                                padding: const EdgeInsets.all(16),
                                child: RecentActivityList(items),
                              ),
                            ),
                    RecentActivityFailure(:final message, :final needsStepUp) =>
                      needsStepUp
                          ? const SizedBox.shrink() // กำลังจะเด้งขอ PIN
                          : AppRefresh(
                              onRefresh: () => context
                                  .read<RecentActivityCubit>()
                                  .load(year: selectedYear),
                              child: AppRefreshFill(
                                child: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: RecentActivityErrorCard(
                                    message: message,
                                    onRetry: () => context
                                        .read<RecentActivityCubit>()
                                        .load(year: selectedYear),
                                  ),
                                ),
                              ),
                            ),
                  },
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Future<void> _handleStepUpRequired(BuildContext context) async {
    final cubit = context.read<RecentActivityCubit>();
    final unlocked = await ensureStepUp(context);
    if (!context.mounted) return;

    if (unlocked) {
      cubit.load();
    } else {
      cubit.cancelStepUp();
    }
  }
}

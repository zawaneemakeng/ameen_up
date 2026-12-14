import 'package:ameenx/core/di/injection.dart';
import 'package:ameenx/core/router/app_routes.dart';
import 'package:ameenx/core/theme/app_colors.dart';
import 'package:ameenx/core/theme/app_text_styles.dart';
import 'package:ameenx/core/utils/thai_date_utils.dart';
import 'package:ameenx/data/models/welfare_models.dart';
import 'package:ameenx/features/welfare/bloc/welfare_cubit.dart';
import 'package:ameenx/features/welfare/page/welfare_promotion_view.dart';
import 'package:ameenx/widget/app_refresh.dart';
import 'package:ameenx/widget/splash_loading_view.dart';
import 'package:ameenx/widget/error_view.dart';
import 'package:ameenx/core/utils/number_format.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';

class WelfareHistoryPage extends StatefulWidget {
  const WelfareHistoryPage({super.key});

  @override
  State<WelfareHistoryPage> createState() => _WelfareHistoryPageState();
}

class _WelfareHistoryPageState extends State<WelfareHistoryPage>
    with SingleTickerProviderStateMixin {
  static const _tabTitles = ['สวัสดิการแนะนำ', 'ประวัติใช้สวัสดิการ'];

  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabTitles.length, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        centerTitle: true,
        title: Text(
          'สวัสดิการ',
          style: AppTextStyles.s18.copyWith(
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textSecondary,
          indicatorColor: AppColors.primary,
          indicatorWeight: 3,
          labelStyle: AppTextStyles.s14.copyWith(fontWeight: FontWeight.w600),
          unselectedLabelStyle: AppTextStyles.s14,
          tabs: _tabTitles.map((title) => Tab(text: title)).toList(),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [WelfarePromotionView(), _WelfareHistoryTab()],
      ),
    );
  }
}

/// แท็บประวัติ — เนื้อหาเดิมของหน้านี้ ย้ายมาเป็น widget ลูกเพื่อให้ใส่ในแท็บได้
class _WelfareHistoryTab extends StatelessWidget {
  const _WelfareHistoryTab();

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<WelfareCubit>()..load(),
      child: BlocConsumer<WelfareCubit, WelfareState>(
        listener: (context, state) {
          if (state is WelfareFailure && state.needsStepUp) {
            _handleStepUpRequired(context, state.year);
          }
        },
        builder: (context, state) {
          final currentYear = switch (state) {
            WelfareLoading(:final year) => year,
            WelfareLoaded(:final year) => year,
            WelfareFailure(:final year) => year,
            _ => DateTime.now().year,
          };

          return switch (state) {
            WelfareLoading() ||
            WelfareInitial() => const Center(child: LoadingView()),
            WelfareLoaded(:final items) => AppRefresh(
              onRefresh: () =>
                  context.read<WelfareCubit>().load(year: currentYear),
              child: _WelfareListView(items),
            ),
            WelfareFailure(:final message, :final needsStepUp) =>
              needsStepUp
                  ? const Center(child: LoadingView())
                  : AppRefresh(
                      onRefresh: () =>
                          context.read<WelfareCubit>().load(year: currentYear),
                      child: AppRefreshFill(
                        child: ErrorView(
                          message: message,
                          onRetry: () => context.read<WelfareCubit>().load(
                            year: currentYear,
                          ),
                        ),
                      ),
                    ),
          };
        },
      ),
    );
  }

  Future<void> _handleStepUpRequired(BuildContext context, int year) async {
    final stepUpSuccess = await context.push<bool>(AppRoutes.pinEntry);
    if (!context.mounted) return;

    if (stepUpSuccess == true) {
      context.read<WelfareCubit>().load(year: year);
    } else {
      // ไม่ผ่าน PIN -> ออกจากหน้าสวัสดิการทั้งหน้า ไม่ใช่แค่แท็บ
      context.pop();
    }
  }
}

class _WelfareListView extends StatelessWidget {
  final List<WelfareItem> items;
  const _WelfareListView(this.items);

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 16,
          children: [
            Image.asset('assets/image/empty-box.png', width: 76, height: 76),
            Text(
              'ยังไม่มีประวัติการใช้สวัสดิการนะ',
              style: AppTextStyles.s14.copyWith(color: AppColors.textSecondary),
            ),
            Gap(50),
          ],
        ),
      );
    }

    // รายการไม่มีวันที่ไปกองท้ายสุด ที่เหลือเรียงใหม่ -> เก่า (sort ซ้ำกัน grouping เพี้ยน)
    final withDate = items.where((e) => e.recDate != null).toList()
      ..sort((a, b) => b.recDate!.compareTo(a.recDate!));
    final withoutDate = items.where((e) => e.recDate == null).toList();

    final Map<String, List<WelfareItem>> grouped = {};
    for (final item in withDate) {
      final key = ThaiDateUtils.dateKey(item.recDate!);
      grouped.putIfAbsent(key, () => []).add(item);
    }

    final groupKeys = grouped.keys.toList();

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      itemCount: groupKeys.length + (withoutDate.isEmpty ? 0 : 1),
      itemBuilder: (context, index) {
        // กลุ่มที่ไม่มีวันที่ ไว้ท้ายสุด
        if (index == groupKeys.length) {
          return _WelfareDateGroupSection(
            label: 'ไม่ระบุวันที่',
            items: withoutDate,
          );
        }

        final key = groupKeys[index];
        final groupItems = grouped[key]!;
        final label = ThaiDateUtils.dateGroupLabel(groupItems.first.recDate!);

        return _WelfareDateGroupSection(label: label, items: groupItems);
      },
    );
  }
}

class _WelfareDateGroupSection extends StatelessWidget {
  final String label;
  final List<WelfareItem> items;
  const _WelfareDateGroupSection({required this.label, required this.items});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.grey.shade600,
          ),
        ),
        const SizedBox(height: 8),
        for (final item in items) ...[
          _WelfareTile(item),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}

class _WelfareTile extends StatelessWidget {
  final WelfareItem item;
  const _WelfareTile(this.item);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Text(
              (item.detail != null && item.detail!.isNotEmpty)
                  ? item.detail!
                  : 'รายการสวัสดิการ',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            item.amount != null ? '฿${formatter.format(item.amount!)}' : '-',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 15,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}

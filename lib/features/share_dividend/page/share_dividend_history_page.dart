import 'package:ameenx/core/di/injection.dart';
import 'package:ameenx/core/router/app_routes.dart';
import 'package:ameenx/core/theme/app_colors.dart';
import 'package:ameenx/core/theme/app_text_styles.dart';
import 'package:ameenx/data/models/share_dividend_models.dart';
import 'package:ameenx/features/share/page/share_payment_page.dart'
    as ThaiDateUtils;
import 'package:ameenx/features/share_dividend/cubit/share_dividend_cubit.dart';
import 'package:ameenx/widget/app_refresh.dart';
import 'package:ameenx/widget/splash_loading_view.dart';
import 'package:ameenx/widget/error_view.dart';
import 'package:ameenx/core/utils/number_format.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// สร้าง ShareDividendCubit ใหม่ของตัวเองแล้วเรียก loadAll() ทันที (ไล่โหลดจนสุดประวัติ)
class ShareDividendHistoryPage extends StatelessWidget {
  const ShareDividendHistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<ShareDividendCubit>()..loadAll(),
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.background,
          elevation: 0,
          centerTitle: true,
          title: Text(
            'ประวัติการจ่ายปันผล',
            style: AppTextStyles.s18.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        body: BlocConsumer<ShareDividendCubit, ShareDividendState>(
          // ⚠️ ขาด listener ตัวนี้เมื่อไหร่ หน้าจะค้างอยู่ที่ LoadingView ตลอดไป —
          // builder ข้างล่างโชว์ spinner ตอน needsStepUp โดยถือว่ามีใครเด้งหน้า PIN
          // ให้อยู่ ถ้าไม่มีคนเด้งก็ไม่มีอะไรมาเปลี่ยน state ต่อ
          listener: (context, state) {
            if (state is ShareDividendFailure && state.needsStepUp) {
              _handleStepUpRequired(context);
            }
          },
          builder: (context, state) {
            return switch (state) {
              ShareDividendLoading() ||
              ShareDividendInitial() => const Center(child: LoadingView()),
              ShareDividendLoaded(:final items) => AppRefresh(
                onRefresh: () => context.read<ShareDividendCubit>().loadAll(),
                child: items.isEmpty
                    ? const AppRefreshFill(
                        child: Center(child: Text('ไม่พบข้อมูลเงินปันผล')),
                      )
                    : Padding(
                        padding: const EdgeInsets.all(16),
                        child: ListView.separated(
                          padding: EdgeInsets.zero,
                          itemCount: items.length,
                          separatorBuilder: (_, _) => const Divider(
                            height: 0.5,
                            color: AppColors.divider,
                          ),
                          itemBuilder: (context, index) =>
                              _DividendCard(items[index]),
                        ),
                      ),
              ),
              ShareDividendEmpty() => AppRefresh(
                onRefresh: () => context.read<ShareDividendCubit>().loadAll(),
                child: const AppRefreshFill(
                  child: Center(child: Text('ยังไม่มีข้อมูลเงินปันผล')),
                ),
              ),
              ShareDividendFailure(:final message, :final needsStepUp) =>
                needsStepUp
                    ? const Center(child: LoadingView())
                    : AppRefresh(
                        onRefresh: () =>
                            context.read<ShareDividendCubit>().loadAll(),
                        child: AppRefreshFill(
                          child: ErrorView(
                            message: message,
                            onRetry: () =>
                                context.read<ShareDividendCubit>().loadAll(),
                          ),
                        ),
                      ),
            };
          },
        ),
      ),
    );
  }

  /// step_up_token หมดอายุ -> เด้งหน้า PIN แล้ว retry ถ้าผ่าน
  /// ยกเลิก -> กลับหน้าก่อนหน้า (แบบเดียวกับ ShareDividendPage)
  Future<void> _handleStepUpRequired(BuildContext context) async {
    final stepUpSuccess = await context.push<bool>(AppRoutes.pinEntry);
    if (!context.mounted) return;

    if (stepUpSuccess == true) {
      context.read<ShareDividendCubit>().loadAll();
    } else {
      context.pop();
    }
  }
}

class _DividendCard extends StatelessWidget {
  final ShareDividendData data;
  const _DividendCard(this.data);

  @override
  Widget build(BuildContext context) {
    final year = int.tryParse(data.shrYear);
    final yearLabel = year != null
        ? ThaiDateUtils.toBuddhistYear(year).toString()
        : data.shrYear;

    // ปีที่ยังไม่ประกาศจ่ายปันผล — sumup เป็น null ไม่โชว์ "-" เพราะอ่านแล้ว
    // เหมือนข้อมูลหาย ทั้งที่เป็นสถานะปกติของปีที่ยังไม่ถึงรอบจ่าย
    final announced = data.shrSumupDiv != null;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'เงินปันผลปี $yearLabel',
                  style: const TextStyle(fontSize: 16),
                ),
                Text(
                  announced
                      ? 'อัตราปันผล ${data.shrRateDiv != null ? '${data.shrRateDiv!.toStringAsFixed(2)}%' : '-'}'
                      : 'ยังไม่ประกาศจ่ายปันผล',
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          if (announced)
            Text(
              '฿${formatter.format(data.shrSumupDiv!)}',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
        ],
      ),
    );
  }
}

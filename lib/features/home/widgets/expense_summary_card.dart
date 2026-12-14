import 'package:ameenx/core/router/step_up_navigation.dart';
import 'package:ameenx/core/theme/app_colors.dart';
import 'package:ameenx/core/utils/format_currency.dart';
import 'package:ameenx/data/models/overview_models.dart';
import 'package:ameenx/features/home/cubit/overview_cubit/overview_cubit.dart';
import 'package:ameenx/widget/app_topic.dart';
import 'package:ameenx/widget/skeleton/expense_summary_skeleton.dart';
import 'package:ameenx/widget/error_view.dart';
import 'package:ameenx/core/utils/number_format.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// สีทึบธรรมดา ไม่มีไล่สี ไม่มีลายเส้น — ทุกก้อนลงสีเต็มเหมือนกันหมด
const Map<String, Color> _segmentColors = {
  'share': AppColors.divider, // หุ้น = เทา
  'account': AppColors.primary, // เงินฝาก = เขียว
  'loan': Color(0xFFFF9F45), // สินเชื่อ = ส้ม
};

// key ที่ไม่รู้จัก (ฝั่ง API เพิ่มประเภทใหม่มาโดยแอปยังไม่รู้จัก) — ดีกว่าปล่อยแท่งโปร่งใส
const _unknownSegmentColor = AppColors.divider;
const _maskedAmount = 'xxxxxxx';

class ExpenseSummaryCard extends StatefulWidget {
  const ExpenseSummaryCard({super.key});

  @override
  State<ExpenseSummaryCard> createState() => _ExpenseSummaryCardState();
}

class _ExpenseSummaryCardState extends State<ExpenseSummaryCard> {
  bool _isVisible = true;

  @override
  Widget build(BuildContext context) {
    // Layout บังคับยืนยันตัวตนมาแล้วตอนเข้า Home — แต่ step_up_token หมดอายุระหว่าง
    // ที่ผู้ใช้ค้างอยู่หน้านี้ได้ ต้องเด้งขอ PIN ใหม่เอง ไม่ใช่โชว์ข้อความ
    // "กรุณายืนยัน PIN อีกครั้ง" ทิ้งไว้ให้ผู้ใช้งงว่าต้องกดตรงไหน
    return BlocConsumer<OverviewCubit, OverviewState>(
      listener: (context, state) {
        if (state is OverviewFailure && state.needsStepUp) _askStepUp(context);
      },
      builder: (context, state) {
        return switch (state) {
          OverviewInitial() || OverviewLoading() => _CardShell(
            isVisible: !_isVisible,
            onToggleVisible: _toggleVisible,
            child: const ExpenseSummarySkeleton(),
          ),
          OverviewLoaded(:final data) => _CardShell(
            isVisible: !_isVisible,
            onToggleVisible: _toggleVisible,
            child: data.segments.isEmpty
                ? const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Text('ยังไม่มีข้อมูลภาพรวม'),
                  )
                : _OverviewContent(data.segments, isVisible: !_isVisible),
          ),
          // needsStepUp = listener กำลังเด้งหน้า PIN อยู่ โชว์ skeleton คั่นไว้
          // เหมือนตอนโหลด ไม่ต้องโชว์ข้อความ error ให้เห็นแวบนึงแล้วหายไป
          OverviewFailure(:final message, :final needsStepUp) => _CardShell(
            isVisible: needsStepUp ? !_isVisible : _isVisible,
            onToggleVisible: _toggleVisible,
            child: needsStepUp
                ? const ExpenseSummarySkeleton()
                : ErrorView(
                    center: false,
                    dense: true,
                    message: message,
                    onRetry: () => context.read<OverviewCubit>().load(),
                  ),
          ),
        };
      },
    );
  }

  /// step_up_token หมดอายุ -> ขอ PIN ใหม่ แล้วโหลดซ้ำถ้าผ่าน
  ///
  /// ⚠️ ใช้ ensureStepUp() ไม่ใช่ push หน้า PIN ตรงๆ เพราะการ์ดอื่นบนหน้า Home
  /// (เช่น รายการล่าสุด) หมดอายุพร้อมกันและจะขอ step-up มาพร้อมกัน —
  /// ensureStepUp รวมคำขอที่ค้างอยู่ให้เหลือครั้งเดียว ไม่งั้นหน้า PIN ซ้อนกัน
  Future<void> _askStepUp(BuildContext context) async {
    final cubit = context.read<OverviewCubit>();
    final unlocked = await ensureStepUp(context);
    if (!mounted) return;
    // ยกเลิก -> cancelStepUp() เปลี่ยนเป็น failure ที่ needsStepUp=false
    // การ์ดจะโชว์ปุ่ม "ลองใหม่" แทน ไม่วนขอ PIN ซ้ำ
    unlocked ? cubit.load() : cubit.cancelStepUp();
  }

  void _toggleVisible() => setState(() => _isVisible = !_isVisible);
}

class _CardShell extends StatelessWidget {
  final Widget child;
  final bool isVisible;
  final VoidCallback onToggleVisible;

  const _CardShell({
    required this.child,
    required this.isVisible,
    required this.onToggleVisible,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              AppTopic(
                title: 'สินทรัพย์และการลงทุน',
                padding: const EdgeInsets.only(bottom: 12, top: 2),
              ),
              InkWell(
                onTap: onToggleVisible,
                borderRadius: BorderRadius.circular(20),
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 12, top: 2),
                  child: Icon(
                    isVisible
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    size: 20,
                    color: Colors.black45,
                  ),
                ),
              ),
            ],
          ),
          child,
        ],
      ),
    );
  }
}

class _OverviewContent extends StatelessWidget {
  final List<OverviewSegmentData> segments;
  final bool isVisible;
  const _OverviewContent(this.segments, {required this.isVisible});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: SizedBox(
            height: 20,
            child: Row(
              children: segments.map((seg) {
                // flex ต้อง >= 1 เสมอ ปัดขึ้นกัน percent 0.x% ทำให้แท่งหาย
                final flex = seg.percent.round().clamp(1, 100);
                return Expanded(
                  flex: flex,
                  child: Container(
                    color: _segmentColors[seg.key] ?? _unknownSegmentColor,
                  ),
                );
              }).toList(),
            ),
          ),
        ),

        const SizedBox(height: 18),

        Row(
          children: segments.asMap().entries.map((entry) {
            final index = entry.key;
            final seg = entry.value;
            final color = _segmentColors[seg.key] ?? _unknownSegmentColor;

            final AlignmentGeometry alignment;
            if (index == 0) {
              alignment = Alignment.centerLeft;
            } else if (index == segments.length - 1) {
              alignment = Alignment.centerRight;
            } else {
              alignment = Alignment.center;
            }

            return Expanded(
              child: Align(
                alignment: alignment,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: color,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          seg.label,
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppColors.textPrimary,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    // ทุก segment โชว์จำนวนเงิน (฿) เหมือนกัน ส่วน % ด้านล่างมาจาก seg.displayText
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        Opacity(
                          opacity: 0,
                          child: Text(
                            '฿${formatter.format(seg.amount)}',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Text(
                          isVisible
                              ? '฿${numberFormatter.format(seg.amount)}'
                              : _maskedAmount,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      seg.displayText ?? '${seg.percent.toStringAsFixed(0)}%',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

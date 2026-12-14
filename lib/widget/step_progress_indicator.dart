import 'package:ameenx/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

enum StepStatus { completed, inProgress, pending }

class StepItem {
  final StepStatus status;

  const StepItem({required this.status});
}

class StepProgressIndicator extends StatelessWidget {
  final List<StepItem> steps;

  final String currentStepLabel;

  final bool compact;

  const StepProgressIndicator({
    super.key,
    required this.steps,
    required this.currentStepLabel,
    this.compact = false,
  });

  int get _reached {
    if (steps.isEmpty) return 0;
    final completed = steps
        .where((s) => s.status == StepStatus.completed)
        .length;
    final hasInProgress = steps.any((s) => s.status == StepStatus.inProgress);
    return completed + (hasInProgress ? 1 : 0);
  }

  @override
  Widget build(BuildContext context) {
    final total = steps.length;
    final reached = _reached;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Text(
                currentStepLabel,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              'ขั้นตอนที่ $reached จาก $total',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[500],
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: List.generate(total, (i) {
            final filled = i < reached;
            return Expanded(
              child: Container(
                height: 6,
                margin: EdgeInsets.only(right: i == total - 1 ? 0 : 8),
                decoration: BoxDecoration(
                  color: filled ? AppColors.primary : const Color(0xFFE0E0E0),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }
}

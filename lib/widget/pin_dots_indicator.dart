// lib/features/auth/presentation/widgets/pin_dots_indicator.dart
import 'package:ameenx/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

class PinDotsIndicator extends StatelessWidget {
  final int length;
  final int total;
  final bool hasError;

  const PinDotsIndicator({
    super.key,
    required this.length,
    this.total = 6,
    this.hasError = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = hasError
        ? Theme.of(context).colorScheme.error
        : AppColors.primary;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(total, (i) {
        final filled = i < length;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          margin: const EdgeInsets.symmetric(horizontal: 8),
          width: 18,
          height: 18,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: filled ? color : Colors.transparent,
            border: Border.all(color: color, width: 1.5),
          ),
        );
      }),
    );
  }
}

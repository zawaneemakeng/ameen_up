import 'package:ameenx/core/theme/app_colors.dart';
import 'package:ameenx/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';

class AppTopic extends StatelessWidget {
  final String title;
  final EdgeInsetsGeometry? padding;

  const AppTopic({super.key, required this.title, this.padding});

  @override
  Widget build(BuildContext context) {
    final widget = Text(
      title,
      style: AppTextStyles.s14.copyWith(
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
      ),
    );

    if (padding != null) {
      return Padding(padding: padding!, child: widget);
    }

    return widget;
  }
}

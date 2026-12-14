import 'package:ameenx/core/theme/app_colors.dart';
import 'package:ameenx/core/theme/app_text_styles.dart';
import 'package:ameenx/widget/blob.dart';
import 'package:ameenx/widget/context_ext.dart';
import 'package:flutter/material.dart';

class AppBarHeader extends StatelessWidget {
  final String title;
  const AppBarHeader({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    final blobAreaHeight = context.screenHeight / 1.5;

    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          height: context.screenHeight,
          width: double.infinity,
          color: const Color.fromARGB(255, 244, 244, 244),
        ),
        Positioned(top: 80, left: 20, child: blob(150, AppColors.primary)),
        Positioned(
          top: blobAreaHeight * 0.30,
          right: -50,
          child: blob(160, AppColors.secondary),
        ),
        Positioned(
          top: blobAreaHeight * 0.60,
          left: -40,
          child: blob(100, AppColors.primary),
        ),

        // title ทับบนสุด
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Center(
                child: Text(
                  title,
                  style: AppTextStyles.s18.copyWith(
                    color: Colors.black87,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

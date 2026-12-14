import 'package:ameenx/core/theme/app_colors.dart';
import 'package:ameenx/core/theme/app_text_styles.dart';
import 'package:ameenx/widget/blob.dart';
import 'package:ameenx/widget/context_ext.dart';
import 'package:flutter/material.dart';

class BGBack extends StatelessWidget {
  final String title;
  const BGBack({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          height: context.screenHeight,
          width: double.infinity,
          color: const Color.fromARGB(255, 244, 244, 244),
        ),
        Positioned(top: 50, left: -50, child: blob(150, AppColors.primary)),
        Positioned(top: 200, right: -50, child: blob(200, AppColors.secondary)),
        // ตัด blob ที่ล้นออกนอกกรอบ
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: ClipRect(child: SizedBox(height: context.screenHeight / 3.5)),
        ),
        Positioned(top: 350, left: -40, child: blob(140, AppColors.primary)),

        // title ทับบนสุด
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: SizedBox(
                height: 40,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: GestureDetector(
                        onTap: () => Navigator.maybePop(context),
                        child: const Icon(
                          Icons.arrow_back_ios,
                          size: 24,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                    Text(
                      title,
                      style: AppTextStyles.s18.copyWith(
                        color: Colors.black87,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

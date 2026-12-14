import 'package:ameenx/core/theme/app_text_styles.dart';
import 'package:ameenx/widget/logo_watermark.dart';
import 'package:ameenx/widget/context_ext.dart';
import 'package:flutter/material.dart';

class AppBarHeader extends StatelessWidget {
  final String title;
  const AppBarHeader({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    final watermarkSize = context.screenWidth * 1.15;

    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          height: context.screenHeight,
          width: double.infinity,
          color: const Color.fromARGB(255, 244, 244, 244),
        ),
        Positioned(
          top: -watermarkSize * 0.05,
          right: -watermarkSize * 0.28,
          child: LogoWatermark(size: watermarkSize, animate: false),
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

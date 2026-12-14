import 'package:ameenx/core/theme/app_text_styles.dart';
import 'package:ameenx/widget/logo_watermark.dart';
import 'package:ameenx/widget/context_ext.dart';
import 'package:flutter/material.dart';

class BGBack extends StatelessWidget {
  final String title;
  const BGBack({super.key, required this.title});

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

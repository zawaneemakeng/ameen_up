import 'package:ameenx/core/theme/app_colors.dart';
import 'package:ameenx/widget/blob.dart';
import 'package:ameenx/widget/context_ext.dart';
import 'package:flutter/material.dart';

/// พื้นหลัง blob ตกแต่งของหน้า Home (โชว์แค่ครึ่งบนของหน้า)
class BGHome extends StatelessWidget {
  const BGHome({super.key});

  @override
  Widget build(BuildContext context) {
    final blobAreaHeight = context.screenHeight / 2;

    return ClipRect(
      child: SizedBox(
        width: double.infinity,
        height: blobAreaHeight,
        child: Stack(
          children: [
            Positioned(top: 40, left: 20, child: blob(150, AppColors.primary)),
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
          ],
        ),
      ),
    );
  }
}

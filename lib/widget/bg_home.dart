import 'package:ameenx/widget/logo_watermark.dart';
import 'package:ameenx/widget/context_ext.dart';
import 'package:flutter/material.dart';

/// พื้นหลังลายน้ำโลโก้ของหน้า Home (โชว์แค่ครึ่งบนของหน้า)
class BGHome extends StatelessWidget {
  const BGHome({super.key});

  @override
  Widget build(BuildContext context) {
    final areaHeight = context.screenHeight / 2;
    final watermarkSize = context.screenWidth * 1.15;

    return ClipRect(
      child: SizedBox(
        width: double.infinity,
        height: areaHeight,
        child: Stack(
          children: [
            Positioned(
              top: -watermarkSize * 0.12,
              right: -watermarkSize * 0.28,
              child: LogoWatermark(size: watermarkSize),
            ),
          ],
        ),
      ),
    );
  }
}

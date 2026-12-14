import 'package:flutter/material.dart';
import 'package:skeletonizer/skeletonizer.dart';

/// เอฟเฟกต์ shimmer มาตรฐานของทุกหน้า skeleton
///
/// skeletonizer 3.0.0 เลิกรับ `effect` ตรงๆ แล้วเปลี่ยนไปรับ `effectResolver`
/// ที่ส่ง [Brightness] เข้ามาให้เลือกเอฟเฟกต์ตามธีม — แอปนี้มีแต่ธีมสว่าง
/// จึงคืนค่าเดิมทุกกรณี และประกาศเป็น top-level function เพื่อให้ยังส่งเข้า
/// `const SkeletonizerConfigData` ได้
PaintingEffect ameenxShimmerEffect(Brightness brightness) =>
    const ShimmerEffect(
      baseColor: Color(0xFFFCFCFC),
      highlightColor: Color(0xFFF8F8F8),
    );

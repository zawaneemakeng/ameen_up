import 'package:ameenx/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

class AppGradient {
  static LinearGradient main = const LinearGradient(
    begin: Alignment.topLeft, // เฉียง
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF35A8E0),
      Color(0xFF4da3cb),
      Color(0xFF35AD6D),
      Color(0xFF60B462),
      Color(0xFF748188),
      Color(0xFF7C7C7C),
    ],
  );
  static LinearGradient second = const LinearGradient(
    begin: Alignment.topLeft, // เฉียง
    end: Alignment.bottomRight,
    colors: [Color(0xFF35A8E0), Color(0xFF35AD6D)],
  );

  /// เขียวจางมาก สำหรับการ์ดที่ต้องวางตัวอักษรสีเข้มทับ (ใช้ที่หน้าคำนวนสินเชื่อ)
  ///
  /// ไล่จากขาวมุมซ้ายบน -> เขียวจาง (primary ~10%) -> เขียวอ่อนจาง
  /// (secondary ~18%) มุมขวาล่าง ปล่อยมุมซ้ายบนโล่งไว้วางตัวอักษร
  static const LinearGradient softCard = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFFFFFFF), // ขาว — ให้มุมซ้ายบนโล่งไว้วางตัวอักษร
      Color(0xFFE6F4EA), // เขียวจาง (primary ~10%)
      Color(0xFFE6F5E0), // ตัวคั่นระหว่างสองเขียว
      Color(0xFFE6F7D5), // เขียวอ่อนจาง (secondary ~18%)
    ],
    stops: [0.0, 0.38, 0.68, 1.0],
  );

  static LinearGradient third = LinearGradient(
    begin: Alignment.topLeft, // เฉียง
    end: Alignment.bottomRight,
    colors: [
      AppColors.primary.withValues(alpha: 0.8),
      AppColors.primary.withValues(alpha: 0.8),
      AppColors.secondary.withValues(alpha: 0.8),
      Colors.grey.withValues(alpha: 0.2),
    ],
  );
}

import 'package:ameenx/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

/// ดึงลงรีเฟรช — ครอบ scroll view ของหน้าที่โหลดจาก API (ใช้แทน RefreshIndicator
/// ตรงๆ ทุกที่ เพื่อให้สีและพฤติกรรมเหมือนกันทั้งแอป)
///
/// ⚠️ ยัด AlwaysScrollableScrollPhysics ให้ลูกผ่าน ScrollConfiguration ไม่งั้นหน้าที่
/// เนื้อหาสั้นกว่าจอจะดึงไม่ลง (ลูกที่ตั้ง physics เองไว้ไม่โดนทับ)
///
/// onRefresh ต้อง await ครบทุก cubit ของหน้านั้น ไม่งั้นวงกลมหายก่อนข้อมูลมา
class AppRefresh extends StatelessWidget {
  final Future<void> Function() onRefresh;
  final Widget child;

  const AppRefresh({super.key, required this.onRefresh, required this.child});

  @override
  Widget build(BuildContext context) {
    final behavior = ScrollConfiguration.of(context);

    return ScrollConfiguration(
      behavior: behavior.copyWith(
        physics: AlwaysScrollableScrollPhysics(
          parent: behavior.getScrollPhysics(context),
        ),
      ),
      child: RefreshIndicator(
        backgroundColor: AppColors.background,
        color: AppColors.primary,
        onRefresh: onRefresh,
        child: child,
      ),
    );
  }
}

/// ทำให้ view ที่ไม่ได้เลื่อน (จอว่าง / ข้อความ error) ดึงลงรีเฟรชได้ — RefreshIndicator
/// รับรู้แค่ overscroll ของ scroll view ลูกที่เป็น Center เฉยๆ จะดึงไม่ลง
/// (ยืดเนื้อหาเท่าพื้นที่ที่มี ให้ยังอยู่กึ่งกลางจอ)
///
/// ⚠️ ห้ามใช้กับลูกที่เลื่อนได้อยู่แล้ว — scroll ซ้อน scroll แกนเดียวกัน ตัวในจะกินการลาก
/// ไปหมดจน RefreshIndicator ไม่ทำงาน ลูกแบบนั้นส่งให้ AppRefresh ตรงๆ
class AppRefreshFill extends StatelessWidget {
  final Widget child;

  const AppRefreshFill({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    // ⚠️ SliverFillRemaining ไม่ใช่ SingleChildScrollView — ลูกต้องได้ความสูงที่มีขอบเขต
    // ไม่งั้น Expanded ข้างในพังด้วย 'RenderBox was not laid out'
    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [SliverFillRemaining(hasScrollBody: false, child: child)],
    );
  }
}

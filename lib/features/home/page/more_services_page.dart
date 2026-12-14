import 'package:ameenx/core/router/app_routes.dart';
import 'package:ameenx/core/router/step_up_navigation.dart';
import 'package:ameenx/core/theme/app_colors.dart';
import 'package:ameenx/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';

/// หน้าของปุ่ม "อื่นๆ" บนหน้าแรก — รวมเมนูที่ไม่ได้ขึ้นหน้าแรกไว้เป็นลิสต์
///
/// ของเดิมปุ่มนี้เปิด bottom sheet "เมนูทั้งหมด" ที่โชว์เมนูซ้ำกับหน้าแรกทั้งหมด
/// เปลี่ยนมาเป็นหน้าของตัวเองเพื่อให้เหลือแต่เมนูที่หน้าแรกไม่มี
class MoreServicesPage extends StatelessWidget {
  const MoreServicesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('บริการอื่นๆ')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          children: [
            _Card(
              children: [
                _ServiceItem(
                  icon: HugeIcons.strokeRoundedIdea01,
                  title: 'แนะนำสินเชื่อ',
                  subtitle: 'ผลิตภัณฑ์สินเชื่อที่เปิดให้ยื่นกู้',
                  // รายการแนะนำเป็น endpoint public ไม่ต้อง step-up
                  // (ต่างจากเมนู 'สินเชื่อ' ที่เป็นสัญญาของตัวเอง)
                  onTap: () => context.push(AppRoutes.loanPromotion),
                ),
                const _ItemDivider(),

                _ServiceItem(
                  icon: HugeIcons.strokeRoundedBitcoinGraph,
                  title: 'รวมค่าใช้จ่าย',
                  onTap: () =>
                      stepUpNavigation(context, AppRoutes.yearlySummary),
                ),
                const _ItemDivider(),

                // ⚠️ ยังไม่มีหน้าเอกสาร — โชว์จางไว้ให้สมาชิกเห็นว่ากำลังจะมี แต่กดไม่ติด
                // ห้ามปล่อยให้กดได้แล้วเงียบ ผู้ใช้จะคิดว่าแอปค้าง
                _ServiceItem(
                  icon: HugeIcons.strokeRoundedDocumentAttachment,
                  title: 'เอกสาร',
                  subtitle: 'เร็วๆ นี้',
                  enabled: false,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// การ์ดครอบลิสต์ ทรงเดียวกับหน้าตั้งค่าแจ้งเตือน
class _Card extends StatelessWidget {
  final List<Widget> children;

  const _Card({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      child: Column(children: children),
    );
  }
}

class _ItemDivider extends StatelessWidget {
  const _ItemDivider();

  @override
  Widget build(BuildContext context) =>
      const Divider(height: 0.5, color: AppColors.divider);
}

class _ServiceItem extends StatelessWidget {
  final dynamic icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;

  /// false = เมนูที่ยังไม่เปิดใช้ — จางทั้งแถวและกดไม่ติด (ทรงเดียวกับ _SwitchItem
  /// ในหน้าตั้งค่าแจ้งเตือน ใช้ opacity เท่ากันให้หน้าตาเป็นภาษาเดียวกัน)
  final bool enabled;

  const _ServiceItem({
    required this.icon,
    required this.title,
    this.subtitle,
    this.onTap,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: enabled ? 1 : 0.45,
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Row(
            children: [
              HugeIcon(icon: icon, size: 22, color: AppColors.primary),
              const Gap(12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTextStyles.s14.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    if (subtitle != null) ...[
                      const Gap(2),
                      Text(
                        subtitle!,
                        style: AppTextStyles.s12.copyWith(
                          color: AppColors.textSecondary,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              // ไม่มีลูกศรตอนกดไม่ได้ — ลูกศรแปลว่า "กดแล้วไปต่อได้"
              if (enabled)
                Icon(Icons.chevron_right, size: 20, color: Colors.grey[400]),
            ],
          ),
        ),
      ),
    );
  }
}

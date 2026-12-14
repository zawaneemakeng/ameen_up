import 'package:ameenx/core/theme/app_colors.dart';
import 'package:ameenx/core/update/app_upgrader.dart';
import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// โชว์เวอร์ชันแอปปัจจุบัน + ป้าย "มีอัปเดตใหม่" ถ้าสโตร์มีเวอร์ชันใหม่กว่า
///
/// ⚠️ เดิมใช้ check_app_version ยิงไปที่ Env.appVersionCheckUrl ซึ่งไม่เคยถูกตั้งค่า
/// (ค้างเป็น https://example.com/TODO-app-version.json) การเช็คจึง fail เงียบๆ
/// ตลอดมาและป้ายอัปเดตไม่เคยขึ้นเลย ตอนนี้ย้ายมาใช้ upgrader ตัวเดียวกับที่ครอบ
/// ทั้งแอปใน app.dart — แหล่งข้อมูลเดียว ไม่เด้ง dialog ซ้อนกัน
class AppVersionItem extends StatefulWidget {
  const AppVersionItem({super.key});

  @override
  State<AppVersionItem> createState() => _AppVersionItemState();
}

class _AppVersionItemState extends State<AppVersionItem> {
  String? _versionLabel;
  bool _hasUpdate = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final info = await PackageInfo.fromPlatform();
    if (!mounted) return;
    // โชว์แค่เลขเวอร์ชัน ไม่โชว์ build number ต่อท้าย
    setState(() => _versionLabel = 'v${info.version}');

    try {
      await appUpgrader.initialize();
      if (!mounted) return;
      setState(() => _hasUpdate = appUpgrader.isUpdateAvailable());
    } catch (_) {
      // ยังไม่ publish ขึ้นสโตร์ / ไม่มีเน็ต -> เงียบไว้ ไม่รบกวนผู้ใช้
    }
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      // พาไปสโตร์ตรงๆ ไม่เปิด dialog ที่กดปิดได้ — ทั้งแอปบังคับอัปเดตอยู่แล้ว
      // (ดู ForceUpdateGate) การมีทางเลือก "ไว้ทีหลัง" ตรงนี้จะขัดกันเอง
      onTap: _hasUpdate ? appUpgrader.sendUserToAppStore : null,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            HugeIcon(
              icon: HugeIcons.strokeRoundedInformationCircle,
              color: AppColors.textPrimary,
              size: 22,
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'เวอร์ชันแอป',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
              ),
            ),
            if (_hasUpdate) ...[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.secondary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'มีอัปเดตใหม่',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.secondary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
            ],
            Text(
              _versionLabel ?? '...',
              style: TextStyle(fontSize: 14, color: Colors.grey[600]),
            ),
          ],
        ),
      ),
    );
  }
}

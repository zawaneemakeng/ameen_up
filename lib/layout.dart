import 'package:hugeicons/hugeicons.dart';
import 'dart:async';

import 'package:ameenx/core/deeplink/deep_link_service.dart';
import 'package:ameenx/core/di/injection.dart';
import 'package:ameenx/core/notifications/push_notification_service.dart';
import 'package:ameenx/core/router/app_routes.dart';
import 'package:ameenx/core/router/step_up_navigation.dart';
import 'package:ameenx/core/storage/biometric_prefs.dart';
import 'package:ameenx/core/storage/menu_tutorial_prefs.dart';
import 'package:ameenx/core/theme/app_colors.dart';
import 'package:ameenx/core/theme/app_text_styles.dart';
import 'package:ameenx/features/accounts/page/saving_account_page.dart';
import 'package:ameenx/features/home/page/home_page.dart';
import 'package:ameenx/features/home/widgets/biometric_enable_sheet.dart';
import 'package:ameenx/features/home/widgets/coach_mark_overlay.dart';
import 'package:ameenx/features/qr_me/page/qr_me_page.dart';
import 'package:ameenx/features/setting/line_link_ticket_flow.dart';
import 'package:ameenx/features/setting/page/setting_page.dart';
import 'package:ameenx/features/share/page/share_page.dart';
import 'package:ameenx/features/verify_identity/domain/repositories/auth_repository.dart';
import 'package:flutter/material.dart';


class Layout extends StatefulWidget {
  const Layout({super.key});

  @override
  State<Layout> createState() => _LayoutState();
}

class _LayoutState extends State<Layout> {
  int _currentIndex = 0;

  bool _stepUpReady = false;

  bool _stepUpChecking = true;

  // ตั๋วผูก LINE ที่มาทาง deep link — ทำต่อได้เฉพาะตอนผ่าน step-up แล้วเท่านั้น
  StreamSubscription<String>? _lineTicketSub;
  bool _handlingLineTicket = false;

  // การกด notification — ต้องผ่าน step-up ก่อนเหมือนกัน กล่องแจ้งเตือนเป็นเมนู sensitive
  StreamSubscription<NotificationTap>? _notificationTapSub;
  bool _handlingNotificationTap = false;

  final _menuKey = GlobalKey();
  final _notificationKey = GlobalKey();
  final _bottomNavKey = GlobalKey();
  bool _showTutorial = false;

  late final List<Widget> _pages = [
    HomePage(menuKey: _menuKey, notificationKey: _notificationKey),
    SharePage(),
    const QrMePage(),
    SavingAccountPage(),
    SettingPage(),
  ];

  final List<_NavItemData> _navItems = [
    _NavItemData(icon: HugeIcons.strokeRoundedHome01, label: 'หน้าหลัก'),
    _NavItemData(icon: HugeIcons.strokeRoundedUserGroup03, label: 'หุ้น'),
    _NavItemData(icon: HugeIcons.strokeRoundedQrCode, label: 'คิวอาร์โค้ด'),
    _NavItemData(icon: HugeIcons.strokeRoundedCreditCard, label: 'บัญชี'),
    _NavItemData(icon: HugeIcons.strokeRoundedSettings01, label: 'ตั้งค่า'),
  ];

  @override
  void initState() {
    super.initState();

    _stepUpReady = getIt<AuthRepository>().hasValidStepUp;
    _stepUpChecking = !_stepUpReady;

    Future<void> boot() async {
      if (mounted) await _ensureHomeStepUp();
    }

    Future.microtask(boot);
  }

  Future<void> _ensureHomeStepUp() async {
    // กดปุ่มจากการ์ดยืนยันตัวตน -> กลับไปสถานะกำลังเช็ค (ตอน boot เป็น true อยู่แล้ว)
    // เช็ค _stepUpReady ด้วย ไม่งั้นตอนที่ step-up ผ่านอยู่แล้วจะ setState เปล่าๆ
    // แล้ว HomePage ถูก rebuild ทิ้งหนึ่งรอบตอนเปิดแอป
    if (!_stepUpReady && !_stepUpChecking) {
      setState(() => _stepUpChecking = true);
    }

    final unlocked = await ensureStepUp(context);
    if (!mounted) return;

    if (!unlocked) {
      // เช็คจบแล้วและไม่ผ่าน -> ตอนนี้ค่อยโชว์การ์ดให้กดยืนยันตัวตนเอง
      setState(() => _stepUpChecking = false);
      return;
    }

    setState(() {
      _stepUpReady = true;
      _stepUpChecking = false;
    });
    _listenLineTicket();
    _listenNotificationTap();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;

      await _consumeLineTicket(getIt<DeepLinkService>().takePendingTicket());
      if (!mounted) return;

      // กด notification เข้ามา = ผู้ใช้ตั้งใจจะดูเรื่องนั้นก่อน พาไปกล่องแจ้งเตือนเลย
      // แล้วข้ามทัวร์/ชวนเปิด biometric รอบนี้ไป (ยังไม่ mark ว่าเห็นแล้ว เดี๋ยวรอบหน้าโชว์)
      final openedInbox = await _consumeNotificationTap(
        getIt<PushNotificationService>().takePendingTap(),
      );
      if (openedInbox || !mounted) return;

      final willShowTutorial = await _checkTutorial();
      if (!willShowTutorial) {
        await _maybeShowBiometricPrompt();
      }
    });
  }

  void _listenNotificationTap() {
    final push = getIt<PushNotificationService>();

    _notificationTapSub ??= push.onNotificationTap.listen((_) {
      // อ่านผ่าน takePendingTap() เสมอ เพื่อให้สถานะค้างถูกล้างที่เดียว
      _consumeNotificationTap(push.takePendingTap());
    });
  }

  /// คืน true เมื่อพาไปหน้ากล่องแจ้งเตือนจริง
  Future<bool> _consumeNotificationTap(NotificationTap? tap) async {
    // กันเปิดซ้อน เผื่อผู้ใช้กดแจ้งเตือนรัวๆ ตอนหน้ากล่องยังเปิดค้างอยู่
    if (tap == null || _handlingNotificationTap || !mounted) return false;

    _handlingNotificationTap = true;
    try {
      // ยังไม่รองรับเปิดตรงไปทีละรายการ — tap.notificationId เก็บไว้ให้ต่อยอดทีหลัง
      await navigateToSensitiveMenu(context, AppRoutes.noti);
    } finally {
      _handlingNotificationTap = false;
    }
    return true;
  }

  void _listenLineTicket() {
    final deepLink = getIt<DeepLinkService>();

    _lineTicketSub ??= deepLink.onTicket.listen((_) {
      // อ่านผ่าน takePendingTicket() เสมอ เพื่อให้ตั๋วถูกล้างทิ้งที่เดียว
      _consumeLineTicket(deepLink.takePendingTicket());
    });
  }

  Future<void> _consumeLineTicket(String? ticket) async {
    // กันเปิด sheet ซ้อน เผื่อผู้ใช้กดลิงก์รัวหรือกดซ้ำระหว่างยังยืนยันไม่เสร็จ
    if (ticket == null || _handlingLineTicket || !mounted) return;

    _handlingLineTicket = true;
    try {
      await handleLineLinkTicket(context, ticket);
    } finally {
      _handlingLineTicket = false;
    }
  }

  // ชวนเปิด biometric ครั้งเดียวตลอดชีพแอป หลัง step-up ผ่านและไม่ชนทัวร์เท่านั้น
  Future<void> _maybeShowBiometricPrompt() async {
    final alreadyShown = await hasShownBiometricPrompt();
    if (!mounted || alreadyShown) return;

    // กันอีกชั้น: ห้ามเปิด sheet นี้ตราบใดที่ coach mark overlay ยังค้างอยู่
    if (_showTutorial) return;

    // รอ HomePage build เฟรมแรกเสร็จก่อนค่อยยิง bottom sheet กันชนกับ step-up gate setState
    await Future.microtask(() {});
    if (!mounted || _showTutorial) return;

    await showBiometricEnableSheet(context);
  }

  Future<bool> _checkTutorial() async {
    final seen = await hasSeenHomeTutorial();
    if (!seen && mounted) {
      setState(() => _showTutorial = true);
      return true;
    }
    return false;
  }

  Future<void> _finishTutorial() async {
    setState(() => _showTutorial = false);
    markHomeTutorialSeen();

    await Future.delayed(const Duration(milliseconds: 250));
    if (!mounted) return;

    await _maybeShowBiometricPrompt();
  }

  @override
  void dispose() {
    _lineTicketSub?.cancel();
    _notificationTapSub?.cancel();
    super.dispose();
  }

  Future<void> _onTap(int index) async {
    // กันไว้อีกชั้นนอกจากที่ปิด onTap ไว้แล้ว — แท็บที่ปิดอยู่ไม่ควรถึงขั้นขอ PIN
    if (!_navItems[index].enabled) return;

    // ทุกแท็บต้องเช็ค step-up สดทุกครั้ง ไม่ใช่ bool ค้าง เพราะ token หมดอายุได้
    final unlocked = await ensureStepUp(context);
    if (!mounted) return;

    if (unlocked) {
      setState(() => _currentIndex = index);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_stepUpReady) {
      return _stepUpChecking
          ? const Scaffold(backgroundColor: Colors.white)
          : _HomeStepUpGate(onRetry: _ensureHomeStepUp);
    }

    return Stack(
      children: [
        Scaffold(
          backgroundColor: Colors.white,
          extendBody: true,
          body: _pages[_currentIndex],
          bottomNavigationBar: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 30),
            child: Container(
              key: _bottomNavKey,
              height: 60,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(26),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 20,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: List.generate(_navItems.length, (index) {
                  final item = _navItems[index];
                  final isSelected = _currentIndex == index;
                  return GestureDetector(
                    // onTap เป็น null = กดไม่ติด แต่ behavior opaque ยังกลืนแตะไว้
                    // ไม่ให้ทะลุไปโดนอะไรข้างหลัง
                    onTap: item.enabled ? () => _onTap(index) : null,
                    behavior: HitTestBehavior.opaque,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      curve: Curves.easeOut,
                      padding: EdgeInsets.symmetric(
                        horizontal: isSelected ? 16 : 10,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.primary.withValues(alpha: 0.1)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          HugeIcon(
                            icon: item.icon,
                            size: 24,
                            color: !item.enabled
                                ? Colors.grey[300]!
                                : isSelected
                                ? AppColors.primary
                                : Colors.grey[500]!,
                          ),
                          AnimatedSize(
                            duration: const Duration(milliseconds: 250),
                            curve: Curves.easeOut,
                            child: isSelected
                                ? Padding(
                                    padding: const EdgeInsets.only(left: 6),
                                    child: Text(
                                      item.label,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                  )
                                : const SizedBox.shrink(),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
        ),
        if (_showTutorial)
          Positioned.fill(
            child: Material(
              type: MaterialType.transparency,
              child: CoachMarkOverlay(
                steps: [
                  CoachMarkStep(
                    targetKey: _notificationKey,
                    message: 'แตะเพื่อดูการแจ้งเตือนล่าสุด',
                    hintIcon: Icons.notifications_outlined,
                    debugLabel: 'แจ้งเตือน',
                    handOffset: const Offset(100, 0),
                  ),
                  CoachMarkStep(
                    targetKey: _menuKey,
                    message: 'ปัดซ้าย-ขวาเพื่อดูเมนูอื่นได้เพิ่มเติม',
                    hintIcon: Icons.swipe_outlined,
                    debugLabel: 'เมนู',
                    autoScroll: false, //
                  ),
                  CoachMarkStep(
                    targetKey: _bottomNavKey,
                    message: 'แตะเมนูด้านล่างเพื่อสลับไปหน้าอื่นได้เลย',
                    hintIcon: Icons.touch_app_outlined,
                    debugLabel: 'bottom nav',
                  ),
                ],
                onFinished: _finishTutorial,
              ),
            ),
          ),
      ],
    );
  }
}

class _HomeStepUpGate extends StatelessWidget {
  final VoidCallback onRetry;
  const _HomeStepUpGate({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.lock_outline,
                size: 40,
                color: AppColors.textSecondary,
              ),
              const SizedBox(height: 12),
              Text(
                'กรุณายืนยันตัวตนเพื่อเข้าใช้งาน',
                textAlign: TextAlign.center,
                style: AppTextStyles.s16.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: onRetry,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 12,
                  ),
                ),
                child: const Text('ยืนยันตัวตน'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItemData {
  final List<List> icon;
  final String label;

  final bool enabled;

  _NavItemData({required this.icon, required this.label, this.enabled = true});
}

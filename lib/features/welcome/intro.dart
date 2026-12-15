import 'package:ameenx/core/router/app_routes.dart';
import 'package:ameenx/core/theme/app_colors.dart';
import 'package:ameenx/core/theme/app_text_styles.dart';
import 'package:ameenx/features/emergency_alert/emergency_alert_banner.dart';
import 'package:ameenx/features/welcome/cubit/home_background_cubit/home_background_cubit.dart';
import 'package:ameenx/features/welcome/cubit/member_basic_cubit/member_cubit.dart';
import 'package:ameenx/features/welcome/welcome_background.dart';
import 'package:ameenx/widget/context_ext.dart';
import 'package:ameenx/widget/logo_loading_indicator.dart';
import 'package:ameenx/widget/logo_watermark.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:ameenx/core/di/injection.dart';
import 'package:ameenx/core/storage/in_memory_session.dart';

class _Greeting {
  final String line1;
  final String? line2;
  const _Greeting(this.line1, [this.line2]);
}

class Intro extends StatefulWidget {
  final bool hasSession;

  const Intro({super.key, required this.hasSession});

  @override
  State<Intro> createState() => _IntroState();
}

class _IntroState extends State<Intro> {
  bool _opening = false;
  bool get hasSession => widget.hasSession;

  @override
  Widget build(BuildContext context) {
    if (!hasSession) {
      return _buildContent(context, greeting: null);
    }
    final session = getIt<InMemorySession>();
    if (session.cachedGreetingName != null) {
      return _buildContent(
        context,
        greeting: _Greeting('สวัสดี', 'คุณ${session.cachedGreetingName}'),
      );
    }
    return BlocProvider(
      create: (_) => getIt<MemberBasicCubit>()..load(),
      child: BlocConsumer<MemberBasicCubit, MemberBasicState>(
        listener: (context, state) {
          if (state is MemberBasicLoaded) {
            session.setCachedGreetingName(state.member.fullName);
            session.setCachedMemberNo(state.member.memId);
          }
        },
        builder: (context, state) {
          final isLoadingMember =
              state is MemberBasicInitial || state is MemberBasicLoading;

          final greeting = switch (state) {
            MemberBasicLoaded(:final member) => _Greeting(
              'สวัสดี',
              'คุณ${member.fullName}',
            ),
            _ => null,
          };
          return _buildContent(
            context,
            greeting: greeting,
            isLoadingMember: isLoadingMember,
          );
        },
      ),
    );
  }

  Widget _buildContent(
    BuildContext context, {
    _Greeting? greeting,
    bool isLoadingMember = false,
  }) {
    final display = greeting ?? _fallbackGreeting();

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: BlocProvider(
          create: (_) => getIt<HomeBackgroundCubit>()..load(),
          // รูปพื้นหลังเต็มจอ แผ่นขาวด้านล่างวางทับ — มุมโค้งของแผ่นจะเห็นรูปลอดออกมา
          child: Stack(
            fit: StackFit.expand,
            children: [
              // รูปจาก admin (fallback = assets/image/lifestyle.png)
              const WelcomeBackground(darkenOpacity: 0.1),

              // ไล่ดำจางจากด้านบน ให้คำทักทายสีขาวอ่านออกทุกรูป
              const IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0x80000000), Color(0x00000000)],
                      stops: [0.0, 0.45],
                    ),
                  ),
                ),
              ),

              // ลายน้ำโลโก้ลอยขยับช้าๆ บนรูป — ทึบกว่าหน้าอื่นนิดหน่อย เพราะวางบนรูปถ่าย
              if (!isLoadingMember)
                Positioned(
                  top: -context.screenWidth * 0.06,
                  right: -context.screenWidth * 0.32,
                  child: LogoWatermark(
                    size: context.screenWidth * 1.15,
                    opacity: 0.18,
                    asset: 'assets/logo/logo_re.png',
                  ),
                ),

              if (isLoadingMember)
                // ⚠️ คลุมพื้นหลังด้วยโลโก้แบบ SplashLoadingView (ไม่ใช้ตรงๆ เพราะซ้อน Scaffold)
                const ColoredBox(
                  color: Colors.white,
                  child: Center(
                    child: LogoLoadingIndicator(
                      size: 72,
                      logoAsset: 'assets/logo/logo_tran.png',
                    ),
                  ),
                )
              else
                Column(
                  children: [
                    Expanded(
                      child: SafeArea(
                        bottom: false,
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              AnimatedSwitcher(
                                duration: const Duration(milliseconds: 300),
                                child: Column(
                                  key: ValueKey(
                                    '${display.line1}|${display.line2}',
                                  ),
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      display.line1,
                                      textAlign: TextAlign.left,
                                      style: AppTextStyles.s20.copyWith(
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.white,
                                      ),
                                    ),
                                    if (display.line2 != null)
                                      Text(
                                        display.line2!,
                                        textAlign: TextAlign.left,
                                        style: AppTextStyles.s16.copyWith(
                                          fontWeight: FontWeight.w500,
                                          color: AppColors.white,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              if (hasSession && greeting == null) ...[
                                const SizedBox(height: 8),
                                Text(
                                  'กรุณายืนยันตัวตนเพื่อใช้งานต่อ',
                                  style: AppTextStyles.s14.copyWith(
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.white,
                                  ),
                                ),
                              ],

                              const SizedBox(height: 16),
                              EmergencyAlertBanner(),
                            ],
                          ),
                        ),
                      ),
                    ),

                    // แผ่นขาวมุมโค้งด้านล่าง — แบบเดียวกับแผ่นคีย์แพดหน้า PIN
                    Container(
                      width: double.infinity,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(28),
                        ),
                      ),
                      child: SafeArea(
                        top: false,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: 12,
                            children: [
                              const _Taglines(),
                              const Gap(16),
                              FilledButton(
                                onPressed: _opening ? null : _onPressed,
                                child: _opening
                                    ? const SizedBox.square(
                                        dimension: 22,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : Text(
                                        hasSession
                                            ? 'เข้าใช้งาน'
                                            : 'เริ่มต้นใช้งาน',
                                      ),
                              ),
                              Center(
                                child: Text(
                                  'สหกรณ์ อัล-อามีนสตูล',
                                  style: AppTextStyles.s16.copyWith(
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  _Greeting _fallbackGreeting() {
    if (hasSession) return const _Greeting('ยินดีต้อนรับกลับ');
    return const _Greeting('ยินดีต้อนรับ', 'กรุณายืนยันตัวตนเพื่อเริ่มใช้งาน');
  }

  Future<void> _onPressed() async {
    if (_opening) return;

    setState(() => _opening = true);
    try {
      if (hasSession) {
        context.go(AppRoutes.home);
        await Future<void>.delayed(const Duration(milliseconds: 800));
      } else {
        await context.push(AppRoutes.policyAcceptance);
      }
    } finally {
      if (mounted) setState(() => _opening = false);
    }
  }
}

/// ข้อความเหนือปุ่ม — บรรทัดแรกเป็นหัวใหญ่ บรรทัดที่เหลือต่อกันเป็นคำโปรยตัวเล็ก
/// admin intranet แก้ได้ต่อรูปพื้นหลัง (tagline_1..3)
/// ระหว่างโหลด/โหลดไม่สำเร็จ ใช้ข้อความเดิมที่เคย hardcode ไว้ กันพื้นที่ว่าง
class _Taglines extends StatelessWidget {
  const _Taglines();

  static const _defaults = [
    'จัดการการเงิน',
    'วางแผนชีวิต',
    'ก้าวสู่ความมั่นคง',
  ];

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeBackgroundCubit, HomeBackgroundState>(
      builder: (context, state) {
        // admin ไม่ได้กรอก tagline (ว่างทั้งหมด) -> ใช้ข้อความ default แทน ไม่ให้พื้นที่หายไป
        final fromServer = state is HomeBackgroundLoaded
            ? state.image.taglines
            : const <String>[];
        final lines = fromServer.isNotEmpty ? fromServer : _defaults;

        final subtitle = lines.skip(1).join(' ');
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              lines.first,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.s24.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w700,
                height: 1.3,
              ),
            ),
            if (subtitle.isNotEmpty) ...[
              const Gap(6),
              Text(
                subtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.s14.copyWith(
                  color: AppColors.textSecondary,
                  height: 1.5,
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

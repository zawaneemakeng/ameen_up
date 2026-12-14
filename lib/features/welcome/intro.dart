import 'package:ameenx/core/router/app_routes.dart';
import 'package:ameenx/core/theme/app_colors.dart';
import 'package:ameenx/core/theme/app_text_styles.dart';
import 'package:ameenx/features/emergency_alert/emergency_alert_banner.dart';
import 'package:ameenx/features/welcome/cubit/home_background_cubit/home_background_cubit.dart';
import 'package:ameenx/features/welcome/cubit/member_basic_cubit/member_cubit.dart';
import 'package:ameenx/widget/logo_loading_indicator.dart';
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
          child: Column(
            children: [
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    const Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [AppColors.primary, Colors.white],
                            stops: [0.5, 1.0],
                          ),
                        ),
                      ),
                    ),

                    if (isLoadingMember)
                      // ⚠️ คลุมพื้นหลังด้วยโลโก้แบบ SplashLoadingView (ไม่ใช้ตรงๆ เพราะซ้อน Scaffold)
                      const Positioned.fill(
                        child: ColoredBox(
                          color: Colors.white,
                          child: Center(
                            child: LogoLoadingIndicator(
                              size: 72,
                              logoAsset: 'assets/logo/logo_tran.png',
                            ),
                          ),
                        ),
                      )
                    else ...[
                      SafeArea(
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
                    ],
                  ],
                ),
              ),
              if (!isLoadingMember)
                ColoredBox(
                  color: Colors.white,
                  child: SafeArea(
                    top: false,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 24,
                      ),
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

/// ข้อความ 3 บรรทัดเหนือปุ่ม — admin intranet แก้ได้ต่อรูปพื้นหลัง (tagline_1..3)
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
        final lines = state is HomeBackgroundLoaded
            ? state.image.taglines
            : _defaults;
        if (lines.isEmpty) return const SizedBox.shrink();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            for (final line in lines)
              Text(
                line,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.s22.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
          ],
        );
      },
    );
  }
}

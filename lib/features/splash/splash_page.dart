import 'package:ameenx/core/network/connection_error_dialog.dart';
import 'package:ameenx/core/network/connection_error_kind.dart';
import 'package:ameenx/core/router/app_routes.dart';
import 'package:ameenx/core/storage/in_memory_session.dart';
import 'package:ameenx/features/policy_update/bloc/policy_update_cubit.dart';
import 'package:ameenx/features/welcome/cubit/member_basic_cubit/member_cubit.dart';
import 'package:ameenx/features/welcome/cubit/home_background_cubit/home_background_cubit.dart';
import 'package:ameenx/widget/splash_loading_view.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/di/injection.dart';
import '../../core/bloc/bootstrap/bootstrap_bloc.dart';

class _BootstrapResult {
  final bool hasSession;

  /// null = คุยกับ server สำเร็จ / ไม่ null = พัง พร้อมบอกว่าพังเพราะอะไร
  final ConnectionErrorKind? errorKind;

  const _BootstrapResult({this.hasSession = false, this.errorKind});
}

class SplashPage extends StatefulWidget {
  final bool idleLock;

  const SplashPage({super.key, this.idleLock = false});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _prepareAndNavigate();
    });
  }

  Future<void> _prepareAndNavigate() async {
    final session = getIt<InMemorySession>();

    final imageFuture = session.cachedHomeBackgroundUrl != null
        ? Future<String?>.value(session.cachedHomeBackgroundUrl)
        : _loadWelcomeImage();

    bool hasSession;

    if (widget.idleLock) {
      hasSession = true;
    } else {
      final result = await _runBootstrap();
      final errorKind = result.errorKind;
      if (errorKind != null) {
        if (!mounted) return;

        // ปิดปรับปรุง = รอไปก็ไม่หาย กดลองใหม่ไม่ช่วย -> พาไปหน้า Welcome เลย
        // แล้วค่อยเด้ง dialog ทับ ไม่ปล่อยให้ค้างอยู่หน้า splash ใต้ dialog
        // ซึ่งพอปิด dialog แล้วเหลือแต่โลโก้หมุนค้าง ทำอะไรต่อไม่ได้
        if (errorKind == ConnectionErrorKind.maintenance) {
          final navigator = Navigator.of(context, rootNavigator: true);
          context.go(AppRoutes.welcome);
          // รอให้ route สลับเสร็จก่อน ไม่งั้น dialog ผูกกับ context ของ splash
          // ที่กำลังถูกทิ้ง แล้วหายไปพร้อมกัน
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!navigator.mounted) return;
            showConnectionErrorDialog(navigator.context, kind: errorKind);
          });
          return;
        }

        // เน็ตหลุด / ระบบขัดข้อง -> ยังอยู่หน้า splash เพราะกดลองใหม่แล้วมีโอกาสผ่าน
        showConnectionErrorDialog(
          context,
          kind: errorKind, // ข้อความตามสาเหตุจริง ไม่ใช่ "ปิดปรับปรุง" ทุกเคส
          onRetry:
              _prepareAndNavigate, // กดลองใหม่ -> เริ่ม flow นี้ทั้งหมดใหม่
        );
        return;
      }
      hasSession = result.hasSession;
    }

    if (hasSession && session.cachedGreetingName == null) {
      await _loadMemberBasic(session);
    }

    if (hasSession) {
      // context ถูกใช้ต่อหลัง await ข้างบน — หน้าถูกทิ้งไปแล้วได้
      if (!mounted) return;
      final stepUpSuccess = await context.push<bool>(AppRoutes.pinEntry);
      if (!mounted) return;
      if (stepUpSuccess == true) {
        // ด่านสุดท้ายก่อนเข้า Home — ต้องกดยอมรับข้อตกลง version ใหม่ก่อนเสมอ
        final policyOk = await _ensurePolicyAccepted();
        if (!mounted) return;
        if (policyOk) {
          context.go(AppRoutes.home);
        } else {
          _prepareAndNavigate();
        }
      }
      return;
    }

    final imageUrl = await imageFuture;

    if (imageUrl != null && mounted) {
      await precacheImage(
        NetworkImage(imageUrl),
        context,
        // ⚠️ precacheImage ไม่ใช่ widget จึงไม่มี errorBuilder ให้ใช้ — ไม่ใส่ onError
        // แล้วรูปโหลดไม่ขึ้น (404 เพราะแถวใน DB ชี้ไฟล์ที่ไม่มีใน shared volume)
        // จะโยน NetworkImageLoadException ขึ้นมาทุกครั้งที่เปิดแอป
        //
        // กลืนทิ้งได้เลยเพราะ precache เป็นแค่การโหลดล่วงหน้าให้ภาพไม่กระพริบ
        // ไม่ใช่ขั้นตอนที่จำเป็น — WelcomeBackground มี errorBuilder ตกไปใช้
        // assets/image/lifestyle.png อยู่แล้วถ้าโหลดจริงไม่ผ่าน
        onError: (_, _) {},
      ).timeout(const Duration(seconds: 5), onTimeout: () {});
    }

    if (!mounted) return;
    context.go(AppRoutes.welcome, extra: {'hasSession': hasSession});
  }

  Future<bool> _ensurePolicyAccepted() async {
    final cubit = getIt<PolicyUpdateCubit>();
    PolicyUpdateState state;
    try {
      await cubit.load().timeout(const Duration(seconds: 5), onTimeout: () {});
      state = cubit.state;
    } finally {
      await cubit.close();
    }

    if (state is PolicyUpdateAccepted) return true;

    if (!mounted) return false;
    final accepted = await context.push<bool>(AppRoutes.policyUpdate);
    return accepted == true;
  }

  Future<String?> _loadWelcomeImage() async {
    final cubit = getIt<HomeBackgroundCubit>();
    await cubit.load().timeout(const Duration(seconds: 5), onTimeout: () {});
    final state = cubit.state;
    return state is HomeBackgroundLoaded ? state.image.imageUrl : null;
  }

  Future<void> _loadMemberBasic(InMemorySession session) async {
    final cubit = getIt<MemberBasicCubit>();
    await cubit.load().timeout(const Duration(seconds: 5), onTimeout: () {});
    final state = cubit.state;
    if (state is MemberBasicLoaded) {
      session.setCachedGreetingName(state.member.fullName);
      session.setCachedMemberNo(state.member.memId);
    }
  }

  Future<_BootstrapResult> _runBootstrap() async {
    final bloc = getIt<BootstrapBloc>();
    bloc.add(const BootstrapStarted());

    final state = await bloc.stream.firstWhere(
      (s) =>
          s is BootstrapAuthenticated ||
          s is BootstrapUnauthenticated ||
          s is BootstrapNetworkError,
    );

    return switch (state) {
      BootstrapAuthenticated() => const _BootstrapResult(hasSession: true),
      BootstrapUnauthenticated() => const _BootstrapResult(hasSession: false),
      BootstrapNetworkError(:final kind) => _BootstrapResult(errorKind: kind),
      _ => const _BootstrapResult(errorKind: ConnectionErrorKind.serverError),
    };
  }

  @override
  Widget build(BuildContext context) {
    return const SplashLoadingView();
  }
}

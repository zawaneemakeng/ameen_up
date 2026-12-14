import 'package:ameenx/core/theme/app_colors.dart';
import 'package:ameenx/features/welcome/cubit/home_background_cubit/home_background_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class WelcomeBackground extends StatelessWidget {
  final double darkenOpacity;

  const WelcomeBackground({super.key, this.darkenOpacity = 0.1});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // cubit มาจาก Intro — ใช้ตัวเดียวกับข้อความ 3 บรรทัด ไม่ยิง API ซ้ำ
        BlocBuilder<HomeBackgroundCubit, HomeBackgroundState>(
          builder: (context, state) {
            if (state is! HomeBackgroundLoaded) {
              return const _FallbackAssetImage();
            }
            return Image.network(
              state.image.imageUrl,
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
              frameBuilder: (context, child, frame, _) =>
                  frame == null ? const _FallbackAssetImage() : child,
              errorBuilder: (context, error, stackTrace) =>
                  const _FallbackAssetImage(),
            );
          },
        ),

        // เลเยอร์ดำคลุมทับรูปสม่ำเสมอ — IgnorePointer กันไม่ให้บัง tap ข้างใต้
        if (darkenOpacity > 0)
          IgnorePointer(
            child: ColoredBox(
              color: Colors.black.withValues(alpha: darkenOpacity),
            ),
          ),
      ],
    );
  }
}

/// รูป local แทนพื้นหลังระหว่างรอ API หรือเชื่อมต่อไม่สำเร็จ โหลดจาก assets ทันที
class _FallbackAssetImage extends StatelessWidget {
  const _FallbackAssetImage();

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.background,
      child: Image.asset(
        'assets/image/lifestyle.png',
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
      ),
    );
  }
}

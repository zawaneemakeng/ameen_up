import 'package:ameenx/core/bloc/connectivity_cubit/connectivity_cubit.dart';
import 'package:ameenx/core/di/injection.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ConnectivityBanner extends StatelessWidget {
  final Widget child;
  const ConnectivityBanner({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: BlocProvider(
        create: (_) => getIt<ConnectivityCubit>(),
        child: Column(
          children: [
            const SafeArea(bottom: false, child: _StatusStrip()),
            Expanded(child: child),
          ],
        ),
      ),
    );
  }
}

class _StatusStrip extends StatefulWidget {
  const _StatusStrip();

  @override
  State<_StatusStrip> createState() => _StatusStripState();
}

class _StatusStripState extends State<_StatusStrip> {
  bool _showReconnected = false;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ConnectivityCubit, ConnectivityState>(
      listener: (context, state) {
        if (state is ConnectivityOnline && state.justReconnected) {
          setState(() => _showReconnected = true);
          // หายเองหลัง 2.5 วิ ไม่ต้องรอ user กดปิด (เป็นแค่ข้อความแจ้งเฉยๆ)
          Future.delayed(const Duration(milliseconds: 2500), () {
            if (mounted) setState(() => _showReconnected = false);
          });
        }
      },
      builder: (context, state) {
        final showOffline = state is ConnectivityOffline;
        final visible = showOffline || _showReconnected;

        final color = showOffline ? Colors.red.shade600 : Colors.green.shade600;
        final icon = showOffline ? Icons.wifi_off_rounded : Icons.wifi_rounded;
        final text = showOffline
            ? 'ไม่มีการเชื่อมต่ออินเทอร์เน็ต'
            : 'อินเทอร์เน็ตของคุณกลับมาแล้ว';

        return AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeInOut,
          height: visible ? 36 : 0,
          width: double.infinity,
          color: color,
          alignment: Alignment.center,
          // ClipRect กันเนื้อหาโผล่เกินขอบตอน height กำลัง animate จาก/ไป 0
          child: ClipRect(
            child: OverflowBox(
              maxHeight: 36,
              child: visible
                  ? Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(icon, color: Colors.white, size: 16),
                        const SizedBox(width: 8),
                        Text(
                          text,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    )
                  : const SizedBox.shrink(),
            ),
          ),
        );
      },
    );
  }
}

// เดิมชื่อ announcement_banner.dart — แก้ตาม backend (2026-08-20)
import 'package:ameenx/features/emergency_alert/cubit/emergency_alert_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../data/models/emergency_alert_models.dart';

/// ใส่ที่ Welcome/Home ได้เลย — โหลด+จัดการ timer เอง เป็น public ไม่ต้อง login
class EmergencyAlertBanner extends StatelessWidget {
  const EmergencyAlertBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<EmergencyAlertCubit>()..load(),
      child: BlocBuilder<EmergencyAlertCubit, EmergencyAlertState>(
        builder: (context, state) {
          if (state is! EmergencyAlertVisible) return const SizedBox.shrink();

          return Column(
            children: state.items
                .map((item) => _EmergencyAlertCard(item: item))
                .toList(),
          );
        },
      ),
    );
  }
}

class _EmergencyAlertCard extends StatelessWidget {
  final EmergencyAlertItem item;
  const _EmergencyAlertCard({required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.orange.withValues(alpha: 0.4)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.campaign_outlined, color: Colors.orange),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                Text(item.message, style: const TextStyle(fontSize: 13)),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close, size: 18),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            onPressed: () =>
                context.read<EmergencyAlertCubit>().dismiss(item.id),
          ),
        ],
      ),
    );
  }
}

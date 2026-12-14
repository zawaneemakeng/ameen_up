import 'package:ameenx/core/router/app_routes.dart';
import 'package:ameenx/core/theme/app_colors.dart';
import 'package:ameenx/core/theme/app_text_styles.dart';
import 'package:ameenx/features/verify_identity/bloc/policy_acceptance_cubit/policy_acceptance_cubit.dart';
import 'package:ameenx/widget/error_view.dart';
import 'package:ameenx/widget/loading_overlay.dart';
import 'package:ameenx/widget/skeleton/policy_acceptance_skeleton.dart';
import 'package:ameenx/widget/app_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';

class PolicyAcceptancePage extends StatelessWidget {
  const PolicyAcceptancePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<PolicyAcceptanceCubit>()..load(),
      child: const _PolicyAcceptanceView(),
    );
  }
}

class _PolicyAcceptanceView extends StatefulWidget {
  const _PolicyAcceptanceView();

  @override
  State<_PolicyAcceptanceView> createState() => _PolicyAcceptanceViewState();
}

class _PolicyAcceptanceViewState extends State<_PolicyAcceptanceView> {
  bool hasScrolledToBottom = false;

  /// ⚠️ เช็คทั้ง ScrollNotification และ ScrollMetricsNotification กันเนื้อหาสั้นเกินไม่มีให้เลื่อน
  void _checkReachedBottom(ScrollMetrics metrics) {
    if (hasScrolledToBottom) return;

    final reachedBottom =
        metrics.maxScrollExtent <=
            0 || // สั้นจนไม่ต้องเลื่อน = ถือว่าอ่านจบแล้ว
        metrics.pixels >= metrics.maxScrollExtent - 20;
    if (!reachedBottom) return;

    // ScrollMetricsNotification ยิงระหว่าง layout ได้ — รอ frame วาดเสร็จก่อน setState
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => hasScrolledToBottom = true);
    });
  }

  bool _onScrollNotification(ScrollNotification notification) {
    _checkReachedBottom(notification.metrics);
    return false;
  }

  bool _onScrollMetricsNotification(ScrollMetricsNotification notification) {
    _checkReachedBottom(notification.metrics);
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<PolicyAcceptanceCubit, PolicyAcceptanceState>(
      listener: (context, state) {
        if (state is PolicyAcceptanceAccepted) {
          context.go(AppRoutes.verifyIdentity); // ต่อไป step 1 (กรอกเลขบัตร)
        } else if (state is PolicyAcceptanceFailure) {
          showAppSnackBar(
            context,
            message: state.message,
            type: AppSnackBarType.error,
          );
        }
      },
      builder: (context, state) {
        final isAccepting = state is PolicyAcceptanceAccepting;

        return LoadingOverlay(
          isLoading: isAccepting,
          child: Scaffold(
            appBar: AppBar(title: const Text('ข้อตกลงและนโยบาย')),
            body: _PolicyAcceptanceBody(
              state: state,
              isAccepting: isAccepting,
              hasScrolledToBottom: hasScrolledToBottom,
              onScrollNotification: _onScrollNotification,
              onScrollMetricsNotification: _onScrollMetricsNotification,
            ),
          ),
        );
      },
    );
  }
}

class _PolicyAcceptanceBody extends StatelessWidget {
  final PolicyAcceptanceState state;
  final bool isAccepting;
  final bool hasScrolledToBottom;
  final bool Function(ScrollNotification) onScrollNotification;
  final bool Function(ScrollMetricsNotification) onScrollMetricsNotification;

  const _PolicyAcceptanceBody({
    required this.state,
    required this.isAccepting,
    required this.hasScrolledToBottom,
    required this.onScrollNotification,
    required this.onScrollMetricsNotification,
  });

  @override
  Widget build(BuildContext context) {
    if (state is PolicyAcceptanceLoading) {
      return const PolicyAcceptanceSkeleton();
    }

    if (state is PolicyAcceptanceFailure) {
      final message = (state as PolicyAcceptanceFailure).message;
      return ErrorView(
        message: message,
        onRetry: () => context.read<PolicyAcceptanceCubit>().load(),
      );
    }

    final policy = switch (state) {
      PolicyAcceptanceLoaded(:final policy) => policy,
      PolicyAcceptanceAccepting(:final policy) => policy,
      _ => null,
    };
    if (policy == null) return const SizedBox.shrink();

    return Column(
      children: [
        Expanded(
          child: Container(
            margin: EdgeInsets.symmetric(horizontal: 18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadiusDirectional.circular(14),
            ),
            // ฟัง 2 ชั้น: ScrollNotification และ ScrollMetricsNotification
            child: NotificationListener<ScrollMetricsNotification>(
              onNotification: onScrollMetricsNotification,
              child: NotificationListener<ScrollNotification>(
                onNotification: onScrollNotification,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Text(
                          policy.title,
                          style: AppTextStyles.s18.copyWith(
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      HtmlWidget(policy.content),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.only(
              top: 12,
              left: 24,
              right: 24,
              bottom: 24,
            ),
            child: SizedBox(
              width: double.infinity,
              height: 52,
              child: FilledButton(
                onPressed: (!hasScrolledToBottom || isAccepting)
                    ? null
                    : () => context.read<PolicyAcceptanceCubit>().accept(),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: Colors.grey.shade300,
                  disabledForegroundColor: Colors.grey.shade600,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 14,
                  ),
                ),
                child: Text(
                  hasScrolledToBottom
                      ? 'ยอมรับข้อตกลงและนโยบาย'
                      : 'กรุณาเลื่อนอ่านให้จบ',
                  style: AppTextStyles.s16.copyWith(
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

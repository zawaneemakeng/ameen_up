import 'package:ameenx/core/di/injection.dart';
import 'package:ameenx/core/theme/app_colors.dart';
import 'package:ameenx/core/theme/app_text_styles.dart';
import 'package:ameenx/features/policy_update/bloc/policy_update_cubit.dart';
import 'package:ameenx/widget/app_snackbar.dart';
import 'package:ameenx/widget/error_view.dart';
import 'package:ameenx/widget/loading_overlay.dart';
import 'package:ameenx/widget/skeleton/policy_acceptance_skeleton.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';
import 'package:go_router/go_router.dart';

/// บังคับสมาชิกที่ login อยู่แล้วกดยอมรับข้อตกลงฉบับใหม่ก่อนเข้า Home — pop คืน true=ยอมรับแล้ว/false=ยังไม่ยอมรับ
class PolicyUpdatePage extends StatelessWidget {
  const PolicyUpdatePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<PolicyUpdateCubit>()..load(),
      child: const _PolicyUpdateView(),
    );
  }
}

class _PolicyUpdateView extends StatefulWidget {
  const _PolicyUpdateView();

  @override
  State<_PolicyUpdateView> createState() => _PolicyUpdateViewState();
}

class _PolicyUpdateViewState extends State<_PolicyUpdateView> {
  bool hasScrolledToBottom = false;

  /// ต้องเช็คทั้ง ScrollNotification และ ScrollMetricsNotification — เนื้อหาสั้นที่ไม่มีอะไรให้เลื่อนจะไม่เกิด event แรก
  void _checkReachedBottom(ScrollMetrics metrics) {
    if (hasScrolledToBottom) return;

    final reachedBottom =
        metrics.maxScrollExtent <=
            0 || // สั้นจนไม่ต้องเลื่อน = ถือว่าอ่านจบแล้ว
        metrics.pixels >= metrics.maxScrollExtent - 20;
    if (!reachedBottom) return;

    // ScrollMetricsNotification ยิงระหว่าง layout ได้ — ต้องรอ frame วาดเสร็จก่อน setState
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
    return BlocConsumer<PolicyUpdateCubit, PolicyUpdateState>(
      listener: (context, state) {
        if (state is PolicyUpdateAccepted) {
          context.pop(true);
        } else if (state is PolicyUpdateFailure && state.needsReauth) {
          // token ใช้ไม่ได้แล้ว — กดลองใหม่ตรงนี้ก็ไม่ช่วย ต้องกลับไปใส่ PIN ใหม่
          showAppSnackBar(
            context,
            message: state.message,
            type: AppSnackBarType.error,
          );
          context.pop(false);
        }
      },
      builder: (context, state) {
        final isAccepting = state is PolicyUpdateAccepting;

        return PopScope(
          // บังคับกดยอมรับ — ปัด/กดปุ่ม back ของระบบออกเองไม่ได้
          canPop: false,
          child: LoadingOverlay(
            isLoading: isAccepting,
            child: Scaffold(
              backgroundColor: AppColors.background,
              appBar: AppBar(
                backgroundColor: AppColors.background,
                elevation: 0,
                automaticallyImplyLeading: false, // ไม่มีปุ่มย้อนกลับ
                title: const Text('ข้อตกลงและนโยบายฉบับใหม่'),
              ),
              body: _PolicyUpdateBody(
                state: state,
                isAccepting: isAccepting,
                hasScrolledToBottom: hasScrolledToBottom,
                onScrollNotification: _onScrollNotification,
                onScrollMetricsNotification: _onScrollMetricsNotification,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _PolicyUpdateBody extends StatelessWidget {
  final PolicyUpdateState state;
  final bool isAccepting;
  final bool hasScrolledToBottom;
  final bool Function(ScrollNotification) onScrollNotification;
  final bool Function(ScrollMetricsNotification) onScrollMetricsNotification;

  const _PolicyUpdateBody({
    required this.state,
    required this.isAccepting,
    required this.hasScrolledToBottom,
    required this.onScrollNotification,
    required this.onScrollMetricsNotification,
  });

  @override
  Widget build(BuildContext context) {
    if (state is PolicyUpdateLoading) {
      return const PolicyAcceptanceSkeleton();
    }

    if (state is PolicyUpdateFailure) {
      return ErrorView(
        padding: const EdgeInsets.all(24),
        message: (state as PolicyUpdateFailure).message,
        onRetry: () => context.read<PolicyUpdateCubit>().load(),
      );
    }

    final status = switch (state) {
      PolicyUpdateLoaded(:final status) => status,
      PolicyUpdateAccepting(:final status) => status,
      _ => null,
    };
    if (status == null) return const SizedBox.shrink();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 4, 18, 12),
          child: Text(
            'สหกรณ์ได้ปรับปรุงข้อตกลงและนโยบายเป็นฉบับที่ ${status.currentVersion}\n'
            'กรุณาอ่านและกดยอมรับเพื่อใช้งานแอปพลิเคชันต่อ',
            textAlign: TextAlign.center,
            style: AppTextStyles.s12.copyWith(
              color: AppColors.textSecondary,
              height: 1.5,
            ),
          ),
        ),
        Expanded(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
            ),
            // 2 ชั้น: ผู้ใช้เลื่อนเอง + metrics พร้อมตอน layout (ดู _checkReachedBottom)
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
                          status.currentTitle,
                          style: AppTextStyles.s18.copyWith(
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      HtmlWidget(_asHtml(status.currentContent)),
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
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
            child: Column(
              children: [
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: FilledButton(
                    onPressed: (!hasScrolledToBottom || isAccepting)
                        ? null
                        : () => context.read<PolicyUpdateCubit>().accept(),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: Colors.grey.shade300,
                      disabledForegroundColor: Colors.grey.shade600,
                      elevation: 0,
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
                // ทางออกสำหรับคนที่ยังไม่อยากยอมรับ — SplashPage พากลับไปหน้าใส่ PIN
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    foregroundColor: Theme.of(context).colorScheme.primary,
                    minimumSize: const Size(0, 52),
                  ),
                  onPressed: isAccepting ? null : () => context.pop(false),
                  child: Text(
                    'ยังไม่ยอมรับตอนนี้',
                    style: AppTextStyles.s14.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// backend ไม่ส่ง content_format — เนื้อหา PLAIN_TEXT แปลง \n เป็น <br> เฉพาะตอนไม่มี tag HTML ปนมา
  String _asHtml(String content) {
    final looksLikeHtml = RegExp(r'<[a-zA-Z/][^>]*>').hasMatch(content);
    return looksLikeHtml ? content : content.replaceAll('\n', '<br>');
  }
}

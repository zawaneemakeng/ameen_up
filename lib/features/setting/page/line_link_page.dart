import 'dart:async';

import 'package:ameenx/core/di/injection.dart';
import 'package:ameenx/core/theme/app_colors.dart';
import 'package:ameenx/core/theme/app_text_styles.dart';
import 'package:ameenx/core/utils/thai_date_utils.dart';
import 'package:ameenx/data/models/line_link_models.dart';
import 'package:ameenx/features/setting/bloc/line_link_cubit.dart';
import 'package:ameenx/widget/app_refresh.dart';
import 'package:ameenx/widget/app_action_sheet.dart';
import 'package:ameenx/widget/app_snackbar.dart';
import 'package:ameenx/widget/error_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:url_launcher/url_launcher.dart';

/// ผูกบัญชี LINE OA เข้ากับสมาชิก

class LineLinkPage extends StatelessWidget {
  const LineLinkPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<LineLinkCubit>()..load(),
      child: const _LineLinkView(),
    );
  }
}

class _LineLinkView extends StatefulWidget {
  const _LineLinkView();

  @override
  State<_LineLinkView> createState() => _LineLinkViewState();
}

class _LineLinkViewState extends State<_LineLinkView>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      context.read<LineLinkCubit>().refreshSilently();
    }
  }

  Future<void> _openLine(BuildContext context, String url) async {
    final launched = await launchUrl(
      Uri.parse(url),
      mode: LaunchMode.externalApplication,
    );
    if (!launched && context.mounted) {
      showAppSnackBar(
        context,
        message: 'เปิดแอป LINE ไม่สำเร็จ กรุณาเปิด LINE เองแล้วส่งรหัสในแชท',
        type: AppSnackBarType.error,
      );
    }
  }

  /// ก๊อบข้อความทั้งท่อน ไม่ใช่รหัสเปล่า — ฝั่ง webhook ใช้คำว่า "ผูกบัญชี" เป็นตัวรู้ว่า
  /// ตั้งใจผูกบัญชี ถ้าส่งรหัสเปล่ามาแล้วรหัสหมดอายุ ผู้ใช้จะได้เมนูช่วยเหลือกลับไป
  /// แทนที่จะได้ข้อความบอกว่าให้ขอรหัสใหม่
  void _copyCode(BuildContext context, LineLinkCode code) {
    Clipboard.setData(ClipboardData(text: code.messageText));
    showAppSnackBar(
      context,
      message: 'คัดลอกรหัสแล้ว — ไปวางในแชทของสหกรณ์ใน LINE',
      type: AppSnackBarType.success,
    );
  }

  Future<void> _confirmUnlink(BuildContext context) async {
    final cubit = context.read<LineLinkCubit>();
    final confirmed = await showAppActionSheet(
      context,
      icon: Icons.link_off_rounded,
      title: 'ยกเลิกการเชื่อมต่อ LINE',
      message: 'สหกรณ์จะหยุดส่งการแจ้งเตือนไปที่ LINE ของคุณ ',
      confirmLabel: 'ยกเลิกการเชื่อมต่อ',
      cancelLabel: 'ไม่ใช่ตอนนี้',
      isDanger: true,
    );

    if (confirmed == true) await cubit.unlink();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        centerTitle: true,
        title: const Text('แจ้งเตือนผ่าน LINE'),
      ),
      body: BlocConsumer<LineLinkCubit, LineLinkState>(
        listenWhen: (previous, current) =>
            current is LineLinkLoaded && current.actionError != null,
        listener: (context, state) {
          showAppSnackBar(
            context,
            message: (state as LineLinkLoaded).actionError!,
            type: AppSnackBarType.error,
          );
        },
        builder: (context, state) {
          return switch (state) {
            LineLinkLoading() => const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            ),

            // server ยังไม่ได้ตั้งค่า LINE = กดลองใหม่ไปก็ไม่หาย ไม่ต้องโชว์ปุ่ม
            LineLinkFailure(:final message, :final retryable) =>
              retryable
                  ? AppRefresh(
                      onRefresh: () => context.read<LineLinkCubit>().load(),
                      child: AppRefreshFill(
                        child: ErrorView(
                          padding: const EdgeInsets.all(24),
                          message: message,
                          onRetry: () => context.read<LineLinkCubit>().load(),
                        ),
                      ),
                    )
                  : _UnavailableView(message: message),

            LineLinkLoaded() => AppRefresh(
              onRefresh: () => context.read<LineLinkCubit>().load(),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
                children: state.status.linked
                    ? _linkedChildren(context, state)
                    : _unlinkedChildren(context, state),
              ),
            ),
          };
        },
      ),
    );
  }

  List<Widget> _linkedChildren(BuildContext context, LineLinkLoaded state) {
    return [
      _StatusCard(
        icon: Icons.check_circle_outlined,
        accent: AppColors.primary,
        title: 'เชื่อมต่อ LINE แล้ว',
        detail: state.status.linkedAt == null
            ? 'สหกรณ์จะส่งการแจ้งเตือนไปที่ LINE ของคุณ'
            : 'เชื่อมต่อเมื่อ ${ThaiDateUtils.formatDateFull(state.status.linkedAt!)} ${ThaiDateUtils.formatTime(state.status.linkedAt!)} น.',
      ),
      const Gap(12),
      _LineAccountCard(status: state.status),
      const Gap(16),
      const _InfoNote(
        icon: Icons.lock_outline_rounded,
        text:
            'ข้อความใน LINE จะแจ้งเฉพาะว่ามีความเคลื่อนไหว '
            'ไม่มียอดเงินหรือเลขบัญชี — ข้อมูลการเงินดูได้ในแอปและต้องใส่ PIN ทุกครั้ง',
      ),
      const Gap(24),
      FilledButton.icon(
        style: FilledButton.styleFrom(
          backgroundColor: Colors.transparent,
          foregroundColor: Theme.of(context).colorScheme.primary,
          minimumSize: const Size(0, 52),
        ),
        onPressed: state.isBusy ? null : () => _confirmUnlink(context),
        icon: const Icon(Icons.link_off_rounded, color: AppColors.danger),
        label: Text(
          'ยกเลิกการเชื่อมต่อ',
          style: AppTextStyles.s14.copyWith(
            color: AppColors.danger,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    ];
  }

  List<Widget> _unlinkedChildren(BuildContext context, LineLinkLoaded state) {
    final code = state.code;

    return [
      const _StatusCard(
        icon: Icons.notifications_off_outlined,
        accent: AppColors.textSecondary,
        title: 'ยังไม่ได้เชื่อมต่อ',
        detail: 'เชื่อมต่อแล้วสหกรณ์จะแจ้งความเคลื่อนไหวไปที่ LINE ของคุณ',
      ),
      const Gap(20),

      Text(
        'ขั้นตอน',
        style: AppTextStyles.s12.copyWith(
          fontWeight: FontWeight.w600,
          color: AppColors.textSecondary,
        ),
      ),
      const Gap(8),
      const _StepsCard(),
      const Gap(20),

      if (code == null)
        _PrimaryButton(
          label: 'เริ่มเชื่อมต่อ LINE',
          icon: Icons.chat_bubble_outline_rounded,
          onPressed: state.isBusy
              ? null
              : () => context.read<LineLinkCubit>().createCode(),
          isBusy: state.isBusy,
        )
      else ...[
        _CodeCard(
          code: code.code,
          expiresAt: code.expiresAt,
          onCopy: () => _copyCode(context, code),
        ),
        const Gap(16),
        _PrimaryButton(
          label: 'เปิด LINE แล้วส่งรหัส',
          icon: Icons.open_in_new_rounded,
          onPressed: state.isBusy
              ? null
              : () => _openLine(context, code.deepLink),
          isBusy: state.isBusy,
        ),
        const Gap(4),
        Center(
          child: FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.transparent,
              foregroundColor: Theme.of(context).colorScheme.primary,
              minimumSize: const Size(0, 52),
            ),
            onPressed: state.isBusy
                ? null
                : () => context.read<LineLinkCubit>().createCode(),
            child: Text(
              'ขอรหัสใหม่',
              style: AppTextStyles.s12.copyWith(color: AppColors.textSecondary),
            ),
          ),
        ),
        const Gap(8),
        // สำรอง — บางเครื่องเปิด deep link ไม่ขึ้น
        _SecondaryButton(
          label: 'เปิดหน้าเพิ่มเพื่อนแทน',
          onPressed: state.isBusy
              ? null
              : () => _openLine(context, code.addFriendUrl),
        ),
      ],

      const Gap(20),
      const _InfoNote(
        icon: Icons.info_outline_rounded,
        text:
            'LINE จะพิมพ์ข้อความรอไว้ให้ในช่องแชท '
            'คุณต้องกดปุ่มส่งเองอีกครั้ง การเชื่อมต่อจึงจะสำเร็จ',
      ),
      if (code != null) ...[
        const Gap(12),
        const _InfoNote(
          icon: Icons.content_paste_rounded,
          text:
              'ถ้ายังไม่ได้เป็นเพื่อนกับสหกรณ์ ข้อความจะไม่ถูกเติมให้ '
              'ให้กดเพิ่มเพื่อนก่อน แล้วกลับมากด "คัดลอกรหัส" '
              'ไปวางในช่องแชทแล้วกดส่งเองได้เลย',
        ),
      ],
    ];
  }
}

class _StatusCard extends StatelessWidget {
  final IconData icon;
  final Color accent;
  final String title;
  final String detail;

  const _StatusCard({
    required this.icon,
    required this.accent,
    required this.title,
    required this.detail,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 26, color: accent),
          const Gap(12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.s14.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const Gap(4),
                Text(
                  detail,
                  style: AppTextStyles.s12.copyWith(
                    color: AppColors.textSecondary,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// บัญชี LINE ที่ผูกอยู่ — โชว์ชื่อเป็นหลัก userId ดิบผู้ใช้อ่านแล้วไม่รู้เรื่อง
/// ตัวปิดบังไว้ให้อ่านให้เจ้าหน้าที่ฟังตอนโทรมาถาม (ตั้งใจไม่โชว์รูปโปรไฟล์)
class _LineAccountCard extends StatelessWidget {
  final LineLinkStatus status;
  const _LineAccountCard({required this.status});

  @override
  Widget build(BuildContext context) {
    final name = status.lineDisplayName;
    final picture = status.linePictureUrl;
    final masked = status.lineUserIdMasked;

    // ไม่มีอะไรจะโชว์ ก็ไม่ต้องมีการ์ดเปล่าๆ
    if (name == null && masked == null) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: AppColors.background,
            // ⚠️ URL รูปของ LINE เปลี่ยนเมื่อผู้ใช้เปลี่ยนรูปโปรไฟล์ ของที่เก็บไว้จะโหลดไม่ขึ้น
            // ต้องมี child เป็น fallback เสมอ ไม่งั้นค้างเป็นวงกลมเปล่า
            foregroundImage: picture == null ? null : NetworkImage(picture),
            child: const Icon(
              Icons.account_circle_outlined,
              size: 24,
              color: AppColors.primary,
            ),
          ),
          const Gap(12),
          Expanded(
            child: Column(
              spacing: 4,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'บัญชี LINE ของคุณ',
                  style: AppTextStyles.s14.copyWith(
                    fontWeight: FontWeight.w400,
                    color: AppColors.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  name ?? '',
                  style: AppTextStyles.s14.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StepsCard extends StatelessWidget {
  const _StepsCard();

  @override
  Widget build(BuildContext context) {
    const steps = [
      'กดปุ่ม "เริ่มเชื่อมต่อ LINE" ด้านล่าง',
      'แอปจะพาไปที่แชทของสหกรณ์ใน LINE (ถ้ายังไม่ได้เป็นเพื่อนกัน ให้กดเพิ่มเพื่อนก่อน)',
      'LINE จะพิมพ์ข้อความรอไว้ให้แล้ว — กดปุ่มส่ง ➤ ได้เลย',
      'กลับมาที่แอป จะขึ้นว่าเชื่อมต่อแล้ว',
    ];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          for (var i = 0; i < steps.length; i++)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 22,
                    height: 22,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '${i + 1}',
                      style: AppTextStyles.s12.copyWith(
                        color: AppColors.textOnPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const Gap(12),
                  Expanded(
                    child: Text(
                      steps[i],
                      style: AppTextStyles.s13.copyWith(
                        color: AppColors.textPrimary,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// ให้ผู้ใช้เทียบกับที่เห็นในแชท และก๊อบไปวางเองได้ถ้าข้อความไม่ถูกเติมให้
class _CodeCard extends StatelessWidget {
  final String code;
  final DateTime expiresAt;
  final VoidCallback? onCopy;

  const _CodeCard({required this.code, required this.expiresAt, this.onCopy});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.35)),
      ),
      child: Column(
        children: [
          Text(
            'รหัสของคุณ',
            style: AppTextStyles.s12.copyWith(color: AppColors.textSecondary),
          ),
          const Gap(8),
          Text(
            '${code.substring(0, 5)} ${code.substring(5)}',
            style: AppTextStyles.s20.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
              letterSpacing: 3,
            ),
          ),

          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.transparent,
              foregroundColor: Theme.of(context).colorScheme.primary,
              minimumSize: const Size(0, 52),
            ),
            onPressed: onCopy,
            icon: const Icon(
              Icons.copy_rounded,
              size: 18,
              color: AppColors.primary,
            ),

            label: Text(
              'คัดลอกรหัส',
              style: AppTextStyles.s13.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          _ExpiryCountdown(expiresAt: expiresAt),
        ],
      ),
    );
  }
}

/// นับถอยหลังอายุรหัส — ไม่งั้นคนที่วางมือถือไว้แล้วกลับมากดส่งจะเจอ
/// "รหัสใช้ไม่ได้แล้ว" ใน LINE โดยไม่รู้ว่าทำไม
class _ExpiryCountdown extends StatefulWidget {
  final DateTime expiresAt;
  const _ExpiryCountdown({required this.expiresAt});

  @override
  State<_ExpiryCountdown> createState() => _ExpiryCountdownState();
}

class _ExpiryCountdownState extends State<_ExpiryCountdown> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final remaining = widget.expiresAt.difference(DateTime.now());

    if (remaining.isNegative) {
      return Text(
        'รหัสหมดอายุแล้ว — กดขอรหัสใหม่',
        style: AppTextStyles.s12.copyWith(
          color: AppColors.danger,
          fontWeight: FontWeight.w600,
        ),
      );
    }

    final mm = remaining.inMinutes.toString().padLeft(2, '0');
    final ss = (remaining.inSeconds % 60).toString().padLeft(2, '0');
    return Text(
      'ใช้ได้อีก $mm:$ss นาที',
      style: AppTextStyles.s12.copyWith(color: AppColors.textSecondary),
    );
  }
}

class _PrimaryButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback? onPressed;
  final bool isBusy;

  const _PrimaryButton({
    required this.label,
    required this.icon,
    required this.onPressed,
    this.isBusy = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: FilledButton.icon(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
          disabledBackgroundColor: AppColors.disabled,
          elevation: 0,
        ),
        icon: isBusy
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : Icon(icon, color: AppColors.textOnPrimary, size: 20),
        label: Text(
          label,
          style: AppTextStyles.s14.copyWith(
            color: AppColors.textOnPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _SecondaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;

  const _SecondaryButton({required this.label, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 52),
          foregroundColor: Theme.of(context).colorScheme.primary,
          backgroundColor: Colors.transparent,
          side: const BorderSide(color: AppColors.border),
        ),
        child: Text(
          label,
          style: AppTextStyles.s13.copyWith(color: AppColors.textSecondary),
        ),
      ),
    );
  }
}

class _InfoNote extends StatelessWidget {
  final IconData icon;
  final String text;

  const _InfoNote({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 22, color: AppColors.primary),
          const Gap(10),
          Expanded(
            child: Text(
              text,
              style: AppTextStyles.s12.copyWith(
                color: AppColors.textSecondary,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _UnavailableView extends StatelessWidget {
  final String message;
  const _UnavailableView({required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.info_outline_rounded,
              size: 40,
              color: AppColors.textSecondary,
            ),
            const Gap(12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppTextStyles.s14.copyWith(
                color: AppColors.textSecondary,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

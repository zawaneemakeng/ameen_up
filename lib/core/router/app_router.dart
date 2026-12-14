import 'package:ameenx/core/di/injection.dart';
import 'package:ameenx/core/network/session_expired_notifier.dart';
import 'package:ameenx/core/router/app_routes.dart';
import 'package:ameenx/features/policy_update/page/policy_update_page.dart';
import 'package:ameenx/core/storage/in_memory_session.dart';
import 'package:ameenx/data/models/loan_payment_models.dart';
import 'package:ameenx/data/models/share_payment_models.dart';
import 'package:ameenx/features/loan/page/loan_payment_receipt_page.dart';
import 'package:ameenx/features/share/page/share_payment_receipt_page.dart';
import 'package:ameenx/features/setting/page/line_link_page.dart';
import 'package:ameenx/features/setting/page/notification_setting_page.dart';
import 'package:ameenx/features/accounts/page/account_transaction_page.dart';
import 'package:ameenx/features/accounts/page/saving_account_page.dart';
import 'package:ameenx/features/contact_us/page/contact_us_page.dart';
import 'package:ameenx/features/forget_pin/forgot_pin_idcard_page.dart';
import 'package:ameenx/features/forget_pin/forgot_pin_member_id_page.dart';
import 'package:ameenx/features/forget_pin/forgot_pin_photo_page.dart';
import 'package:ameenx/features/forget_pin/forgot_pin_otp_page.dart';
import 'package:ameenx/features/home/widgets/recent_activity_all_page.dart';
import 'package:ameenx/features/loan/page/loan_caculater_page.dart';
import 'package:ameenx/features/loan/page/loan_contact_page.dart';
import 'package:ameenx/features/loan/page/loan_detail_page.dart';
import 'package:ameenx/features/news/page/news_detail_page.dart';
import 'package:ameenx/features/setting/page/change_pin_page.dart';
import 'package:ameenx/features/share/page/share_page.dart';
import 'package:ameenx/features/share/page/share_payment_page.dart';
import 'package:ameenx/features/share_dividend/page/share_dividend_page.dart';
import 'package:ameenx/features/share_dividend/page/share_dividend_history_page.dart';
import 'package:ameenx/features/sum/page/yearly_summary_page.dart';
import 'package:ameenx/features/home/page/more_services_page.dart';
import 'package:ameenx/features/loan/page/loan_promotion_page.dart';
import 'package:ameenx/features/welfare/page/welfare_history_page.dart';
import 'package:ameenx/features/verify_identity/bloc/set_pin_bloc/set_pin_bloc.dart';
import 'package:ameenx/features/verify_identity/pages/birth_phone_entry_page.dart';
import 'package:ameenx/features/verify_identity/pages/confirm_set_pin_page.dart';
import 'package:ameenx/features/verify_identity/pages/id_card_entry_page.dart';
import 'package:ameenx/features/verify_identity/pages/id_card_photo_page.dart';
import 'package:ameenx/features/verify_identity/pages/member_id_entry_page.dart';
import 'package:ameenx/features/verify_identity/pages/otp_entry_page.dart';
import 'package:ameenx/features/auth/pages/pin_entry_page.dart';
import 'package:ameenx/features/verify_identity/pages/policy_acceptance_page.dart';
import 'package:ameenx/features/verify_identity/pages/set_pin_page.dart';
import 'package:ameenx/features/splash/splash_page.dart';
import 'package:ameenx/features/setting/page/member_detail_page.dart';
import 'package:ameenx/features/noti/page/noti_page.dart';
import 'package:ameenx/features/welcome/intro.dart';
import 'package:ameenx/features/payment/page/payment_page.dart';
import 'package:ameenx/features/transfer/page/transfer_page.dart';
import 'package:ameenx/layout.dart';
import 'package:ameenx/widget/idle_timeout_guard.dart';
import 'package:ameenx/features/taawun/page/taawun_page.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

final appRouter = GoRouter(
  initialLocation: AppRoutes.splash,
  routes: [
    GoRoute(
      path: AppRoutes.policyAcceptance,
      builder: (context, state) => const PolicyAcceptancePage(),
    ),
    GoRoute(
      path: AppRoutes.policyUpdate,
      builder: (context, state) => const PolicyUpdatePage(),
    ),
    GoRoute(
      path: AppRoutes.notificationSetting,
      builder: (context, state) =>
          const IdleTimeoutGuard(child: NotificationSettingPage()),
    ),
    GoRoute(
      path: AppRoutes.loanPaymentReceipt,
      builder: (context, state) {
        // record: หน้านี้ต้องใช้ทั้งงวดที่จ่ายและเลขที่สัญญา ซึ่งอยู่คนละที่กัน
        final args = state.extra! as ({LoanPaymentItem item, String lcontId});
        return IdleTimeoutGuard(
          child: LoanPaymentReceiptPage(
            item: args.item,
            lcontId: args.lcontId,
            memberName: getIt<InMemorySession>().cachedGreetingName,
            memberNo: getIt<InMemorySession>().cachedMemberNo,
          ),
        );
      },
    ),
    GoRoute(
      path: AppRoutes.sharePaymentReceipt,
      builder: (context, state) => IdleTimeoutGuard(
        child: SharePaymentReceiptPage(
          item: state.extra! as SharePaymentItem,
          memberName: getIt<InMemorySession>().cachedGreetingName,
          memberNo: getIt<InMemorySession>().cachedMemberNo,
        ),
      ),
    ),
    GoRoute(
      path: AppRoutes.lineLink,
      builder: (context, state) =>
          const IdleTimeoutGuard(child: LineLinkPage()),
    ),
    GoRoute(
      path: AppRoutes.splash,
      builder: (context, state) {
        final idleLock = (state.extra as Map?)?['idleLock'] as bool? ?? false;
        return SplashPage(idleLock: idleLock);
      },
    ),
    GoRoute(
      path: AppRoutes.verifyIdentity,
      builder: (context, state) {
        final extra = state.extra as Map?;
        final wasKickedOut = extra?['wasKickedOut'] as bool? ?? false;
        final kickedOutReason =
            extra?['kickedOutReason'] as SessionExpiredReason?;
        return IdCardEntryPage(
          wasKickedOut: wasKickedOut,
          kickedOutReason: kickedOutReason,
        );
      },
    ),
    GoRoute(
      path: AppRoutes.memberIdEntry,
      builder: (context, state) =>
          const MemberIdEntryPage(), // ยังไม่มีไฟล์นี้ ต้องสร้าง (step 2)
    ),
    GoRoute(
      path: AppRoutes.birthPhoneEntry,
      builder: (context, state) => const BirthPhoneEntryPage(),
    ),
    GoRoute(
      path: AppRoutes.idCardPhoto,
      builder: (context, state) => const IdCardPhotoPage(),
    ),

    // ➕ ห่อ setPin + confirmPin ด้วย ShellRoute เดียวกัน ให้ SetPinBloc คงอยู่ตัวเดียวกันตลอด flow
    ShellRoute(
      builder: (context, state, child) =>
          BlocProvider(create: (_) => getIt<SetPinBloc>(), child: child),
      routes: [
        GoRoute(
          path: AppRoutes.setPin,
          builder: (context, state) {
            // provisionToken ต้องแนบมาผ่าน extra เท่านั้น (ห้ามฝังใน query/path เพราะเป็นความลับ)
            final provisionToken =
                (state.extra as Map)['provisionToken'] as String;
            return SetPinPage(provisionToken: provisionToken);
          },
        ),
        GoRoute(
          path: AppRoutes.confirmPin,
          builder: (context, state) {
            // provisionToken + pin แนบผ่าน extra เท่านั้นเช่นกัน (ความลับ ห้ามฝัง query/path)
            final extra = state.extra as Map;
            return ConfirmPinPage(
              provisionToken: extra['provisionToken'] as String,
              pin: extra['pin'] as String,
            );
          },
        ),
      ],
    ),
    GoRoute(
      path: '/news/:newsId',
      builder: (context, state) {
        final newsId = state.pathParameters['newsId']!;
        return IdleTimeoutGuard(child: NewsDetailPage(newsId: newsId));
      },
    ),
    GoRoute(
      // ← เพิ่มบล็อกนี้
      path: AppRoutes.shareDividend,
      builder: (context, state) =>
          const IdleTimeoutGuard(child: ShareDividendPage()),
    ),
    GoRoute(
      path: AppRoutes.otpEntry,
      builder: (context, state) => const OtpEntryPage(),
    ),
    GoRoute(
      path: AppRoutes.pinEntry,
      builder: (context, state) {
        // extra (ไม่บังคับ): {'cancellable': bool, 'title': String, 'subtitle': String}
        final extra = state.extra as Map?;
        return PinEntryPage(
          cancellable: extra?['cancellable'] as bool? ?? false,
          title: extra?['title'] as String?,
          subtitle: extra?['subtitle'] as String?,
        );
      },
    ),
    GoRoute(
      path: AppRoutes.home,
      builder: (context, state) => const IdleTimeoutGuard(child: Layout()),
    ),
    GoRoute(
      path: AppRoutes.welcome,
      builder: (context, state) {
        final extra = state.extra as Map?;
        final hasSession = extra?['hasSession'] as bool? ?? false;
        return Intro(hasSession: hasSession);
      },
    ),
    GoRoute(
      path: AppRoutes.memberDetail,
      builder: (context, state) =>
          const IdleTimeoutGuard(child: MemberDetailPage()),
    ),
    GoRoute(
      path: AppRoutes.savingAccount,
      builder: (context, state) =>
          const IdleTimeoutGuard(child: SavingAccountPage()),
    ),
    GoRoute(
      path: AppRoutes.sharePayment,
      builder: (context, state) => IdleTimeoutGuard(child: SharePaymentPage()),
    ),
    GoRoute(
      path: AppRoutes.accountTransaction,
      builder: (context, state) {
        final extra = state.extra as Map?;
        final accountNo = extra?['accountNo'] as String? ?? '';
        return IdleTimeoutGuard(
          child: AccountTransactionPage(accountNo: accountNo),
        );
      },
    ),
    GoRoute(
      path: AppRoutes.transfer,
      builder: (context, state) =>
          const IdleTimeoutGuard(child: TransferPage()),
    ),
    GoRoute(
      path: AppRoutes.payment,
      builder: (context, state) => const IdleTimeoutGuard(child: PaymentPage()),
    ),
    GoRoute(
      path: AppRoutes.loanContact,
      builder: (context, state) =>
          const IdleTimeoutGuard(child: LoanContactPage()),
    ),
    GoRoute(
      path: AppRoutes.contactUs,
      builder: (context, state) =>
          const IdleTimeoutGuard(child: ContactUsPage()),
    ),
    GoRoute(
      path: AppRoutes.welfare,
      builder: (context, state) =>
          const IdleTimeoutGuard(child: WelfareHistoryPage()),
    ),
    GoRoute(
      // ⚠️ แยกเป็น route ของตัวเอง — ShareDividendHistoryPage สร้าง ShareDividendCubit ของตัวเอง ไม่แชร์กับ ShareDividendPage
      path: AppRoutes.shareDividendHistory,
      builder: (context, state) =>
          const IdleTimeoutGuard(child: ShareDividendHistoryPage()),
    ),
    GoRoute(
      path: AppRoutes.loanCaculater,
      builder: (context, state) =>
          const IdleTimeoutGuard(child: LoanCalculaterPage()),
    ),
    GoRoute(
      path: AppRoutes.loanPromotion,
      builder: (context, state) =>
          const IdleTimeoutGuard(child: LoanPromotionPage()),
    ),
    GoRoute(
      path: AppRoutes.taawun,
      builder: (context, state) => const IdleTimeoutGuard(child: TaawunPage()),
    ),
    GoRoute(
      path: AppRoutes.moreServices,
      builder: (context, state) =>
          const IdleTimeoutGuard(child: MoreServicesPage()),
    ),
    GoRoute(
      // ⚠️ รับ lcontId ผ่าน extra ไม่ใช่ path parameter — บางเลขที่สัญญามี "/" ปน ใช้ path param จะทำ path แตก
      path: AppRoutes.loanDetail,
      builder: (context, state) => IdleTimeoutGuard(
        child: LoanDetailPage(lcontId: state.extra as String),
      ),
    ),
    GoRoute(
      path: AppRoutes.memberShare,
      builder: (context, state) => const IdleTimeoutGuard(child: SharePage()),
    ),
    GoRoute(
      path: AppRoutes.yearlySummary,
      builder: (context, state) =>
          const IdleTimeoutGuard(child: YearlySummaryPage()),
    ),
    GoRoute(
      path: AppRoutes.noti,
      builder: (context, state) => const IdleTimeoutGuard(child: NotiPage()),
    ),
    GoRoute(
      path: AppRoutes.recentActivityAll,
      builder: (context, state) =>
          const IdleTimeoutGuard(child: RecentActivityAllPage()),
    ),
    GoRoute(
      path: AppRoutes.forgotPinIdCard,
      builder: (context, state) => const ForgotPinIdCardPage(),
    ),
    GoRoute(
      path: AppRoutes.forgotPinMemberId,
      builder: (context, state) => const ForgotPinMemberIdPage(),
    ),
    GoRoute(
      path: AppRoutes.forgotPinPhoto,
      builder: (context, state) => const ForgotPinPhotoPage(),
    ),
    GoRoute(
      path: AppRoutes.forgotPinOtp,
      builder: (context, state) => const ForgotPinOtpPage(),
    ),
    GoRoute(
      path: AppRoutes.changePin,
      builder: (context, state) =>
          const IdleTimeoutGuard(child: ChangePinPage()),
    ),
  ],
);

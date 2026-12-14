class ApiEndpoints {
  ApiEndpoints._();
  static const String termsOfServiceCurrent = '/terms-of-service/current';
  static const String termsOfServiceAcceptPresignup =
      '/terms-of-service/accept-presignup';
  static const String termsOfServiceStatus =
      '/terms-of-service/status'; // ใช้ตอน login เช็คเงื่อนไขใหม่ (ทำต่อทีหลัง)
  static const String termsOfServiceAccept =
      '/terms-of-service/accept'; // ใช้ตอน login เช็คเงื่อนไขใหม่ (ทำต่อทีหลัง)
  static const String verifyIdCard = '/auth/verify-id-card'; // step 1
  static const String verifyMemberId = '/auth/verify-member-id'; // step 2
  static const String verifyBirthPhone = '/auth/verify-birth-phone'; // step 3
  static const String verifyIdCardPhoto =
      '/auth/verify-id-card-photo'; // step 4
  static const String requestOtp = '/auth/request-otp'; // step 5a (สั่งส่ง SMS)
  static const String verifyOtp = '/auth/verify-otp'; // step 5b
  static const String setPin = '/auth/set-pin'; // step 6 (เดิม ไม่เปลี่ยน)

  static const String refresh = '/auth/refresh';
  static const String stepUp = '/auth/step-up';
  static const String changePin = '/auth/change-pin';
  static const String logout = '/auth/logout';

  static const memberBasic = '/member/me';
  static const memberDetail = '/member/me/detail';
  static const memberPhoto = '/member/photo';
  static const memberPhotoUpload = '/member/photo/upload';
  static const accountsMe = '/accounts/me';
  static const sharesHistory = '/shares/history';
  static const sharesDividend = '/shares/dividend';
  /// ปันผลทุกปีในครั้งเดียว — แทนการยิง sharesDividend ทีละปี
  static const sharesDividends = '/shares/dividends';
  static const sharesMe = '/shares/me';
  static const homeRecentActivity = '/home/recent-activity';
  static const homeYearlySummary = '/home/yearly-summary';
  static const homeOverview = '/home/overview';
  static const accountsHistory = '/accounts/history';
  /// รายการเดินบัญชีตามช่วงเดือน (สูงสุด 12 เดือน) — ใช้แสดงบนจอ
  static const accountsStatement = '/accounts/statement';
  /// statement ชุดเดียวกันแต่คืนเป็น PDF (base64)
  static const accountsStatementPdf = '/accounts/statement/pdf';
  static const loansMe = '/loans/me';
  static const loansHistory = '/loans/history';
  static const loansDetail = '/loans/detail';
  // "แนะนำสินเชื่อ" — public ไม่ต้อง auth/step-up (ใช้ตอนสมาชิกยังไม่มีสัญญาสินเชื่อ)
  static const taawunPromotionsList = '/taawun-promotions/list';
  static const loanPromotionsList = '/loan-promotions/list';
  static const welfareHistory = '/welfare/history';

  static const String newsList = '/news/list';
  static String newsDetail(String newsId) => '/news/$newsId';

  static const String forgotPinVerifyIdCard = '/auth/forgot-pin/verify-id-card';
  static const String forgotPinVerifyMemberId =
      '/auth/forgot-pin/verify-member-id';
  static const String forgotPinVerifyPhoto = '/auth/forgot-pin/verify-photo';
  // step D/E ของ flow ลืม PIN — เพิ่ม OTP เข้ามา (2026-08-28) เดิม step C ออก provision_token ให้เลย
  static const String forgotPinRequestOtp = '/auth/forgot-pin/request-otp';
  static const String forgotPinVerifyOtp = '/auth/forgot-pin/verify-otp';
  static const String emergencyAlertsActive = '/emergency-alerts/active';
  static const String homeBackgroundsList = '/home-backgrounds/list';
  static const String branchesList = '/branches';

  // กล่องแจ้งเตือนของสมาชิก (ต้อง access_token ทุกเส้น)
  static const String notificationsList = '/notifications/list';
  static const String notificationsRead = '/notifications/read';
  static const String notificationsReadAll = '/notifications/read-all';

  // สวิตช์เปิด/ปิดแจ้งเตือนรายสมาชิก — เก็บที่ server ไม่ใช่ในเครื่อง ต้องให้ server รู้ด้วยว่าจะยิง push หรือไม่
  static const String notificationSettingsGet = '/notification-settings/get';
  static const String notificationSettingsUpdate =
      '/notification-settings/update';

  // ลงทะเบียน FCM token ของเครื่องนี้ — ต้อง auth เรียกซ้ำได้เสมอ (backend upsert ด้วย fcm_token)
  static const String deviceTokenRegister = '/device-tokens/register';

  // ผูกบัญชี LINE OA กับสมาชิก — create-code ออกรหัส, status เช็คผลหลังกลับจาก LINE
  static const String lineLinkCreateCode = '/line-link/create-code';
  static const String lineLinkStatus = '/line-link/status';
  static const String lineLinkUnlink = '/line-link/unlink';

  /// ยื่นตั๋วที่ได้จากปุ่ม "ลงทะเบียน" ในริชเมนู LINE (มาถึงแอปทาง deep link)
  static const String lineLinkClaim = '/line-link/claim';

  // สวัสดิการแนะนำ — public เหมือน loan promotions
  static const String welfarePromotionsList = '/welfare-promotions/list';
}

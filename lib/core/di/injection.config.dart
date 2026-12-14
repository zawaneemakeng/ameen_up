// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:ameenx/core/auth/local_auth_service.dart' as _i359;
import 'package:ameenx/core/bloc/bootstrap/bootstrap_bloc.dart' as _i562;
import 'package:ameenx/core/bloc/connectivity_cubit/connectivity_cubit.dart'
    as _i373;
import 'package:ameenx/core/crypto/crypto_service.dart' as _i454;
import 'package:ameenx/core/deeplink/deep_link_service.dart' as _i645;
import 'package:ameenx/core/di/register_module.dart' as _i985;
import 'package:ameenx/core/network/auth_interceptor.dart' as _i687;
import 'package:ameenx/core/network/dio_client.dart' as _i156;
import 'package:ameenx/core/network/public_dio_client.dart' as _i680;
import 'package:ameenx/core/network/server_unreachable_interceptor.dart'
    as _i343;
import 'package:ameenx/core/network/server_unreachable_notifier.dart' as _i851;
import 'package:ameenx/core/network/session_expired_notifier.dart' as _i779;
import 'package:ameenx/core/notifications/push_notification_service.dart'
    as _i456;
import 'package:ameenx/core/storage/biometric_pin_cache.dart' as _i57;
import 'package:ameenx/core/storage/device_id_service.dart' as _i925;
import 'package:ameenx/core/storage/in_memory_session.dart' as _i155;
import 'package:ameenx/core/storage/secure_token_storage.dart' as _i524;
import 'package:ameenx/data/repositories/auth_repository_impl.dart' as _i528;
import 'package:ameenx/data/repositories/branch_repository_impl.dart' as _i191;
import 'package:ameenx/data/repositories/emergency_alert_repository_impl.dart'
    as _i676;
import 'package:ameenx/data/repositories/home_background_repository_impl.dart'
    as _i471;
import 'package:ameenx/data/repositories/line_link_repository_impl.dart'
    as _i74;
import 'package:ameenx/data/repositories/loan_contact_repository_impl.dart'
    as _i98;
import 'package:ameenx/data/repositories/loan_detail_repository_impl.dart'
    as _i291;
import 'package:ameenx/data/repositories/loan_payment_repository_impl.dart'
    as _i397;
import 'package:ameenx/data/repositories/loan_promotion_repository_impl.dart'
    as _i261;
import 'package:ameenx/data/repositories/member_photo_repository_impl.dart'
    as _i253;
import 'package:ameenx/data/repositories/member_repository_impl.dart' as _i220;
import 'package:ameenx/data/repositories/member_share_repository_impl.dart'
    as _i875;
import 'package:ameenx/data/repositories/news_repository_impl.dart' as _i802;
import 'package:ameenx/data/repositories/nobook_transaction_repository_impl.dart'
    as _i393;
import 'package:ameenx/data/repositories/notification_repository_impl.dart'
    as _i695;
import 'package:ameenx/data/repositories/notification_setting_repository_impl.dart'
    as _i384;
import 'package:ameenx/data/repositories/overview_repository_impl.dart'
    as _i683;
import 'package:ameenx/data/repositories/policy_update_repository_impl.dart'
    as _i657;
import 'package:ameenx/data/repositories/recent_activity_repository_impl.dart'
    as _i1041;
import 'package:ameenx/data/repositories/saving_account_repository_impl.dart'
    as _i998;
import 'package:ameenx/data/repositories/share_dividend_repository_impl.dart'
    as _i417;
import 'package:ameenx/data/repositories/share_payment_repository_impl.dart'
    as _i360;
import 'package:ameenx/data/repositories/taawun_promotion_repository_impl.dart'
    as _i1051;
import 'package:ameenx/data/repositories/welfare_promotion_repository_impl.dart'
    as _i563;
import 'package:ameenx/data/repositories/welfare_repository_impl.dart' as _i173;
import 'package:ameenx/data/repositories/yearly_summary_repository_impl.dart'
    as _i201;
import 'package:ameenx/data/services/auth_service.dart' as _i327;
import 'package:ameenx/data/services/branch_service.dart' as _i864;
import 'package:ameenx/data/services/device_token_service.dart' as _i164;
import 'package:ameenx/data/services/emergency_alert_service.dart' as _i638;
import 'package:ameenx/data/services/forgot_pin_service.dart' as _i350;
import 'package:ameenx/data/services/home_background_service.dart' as _i269;
import 'package:ameenx/data/services/identity_verification_service.dart'
    as _i1007;
import 'package:ameenx/data/services/line_link_service.dart' as _i412;
import 'package:ameenx/data/services/loan_contact_service.dart' as _i411;
import 'package:ameenx/data/services/loan_detail_service.dart' as _i542;
import 'package:ameenx/data/services/loan_payment_service.dart' as _i252;
import 'package:ameenx/data/services/loan_promotion_service.dart' as _i494;
import 'package:ameenx/data/services/member_photo_service.dart' as _i125;
import 'package:ameenx/data/services/member_service.dart' as _i551;
import 'package:ameenx/data/services/member_share_service.dart' as _i21;
import 'package:ameenx/data/services/news_service.dart' as _i953;
import 'package:ameenx/data/services/nobook_transaction_service.dart' as _i278;
import 'package:ameenx/data/services/notification_service.dart' as _i934;
import 'package:ameenx/data/services/notification_setting_service.dart'
    as _i446;
import 'package:ameenx/data/services/overview_service.dart' as _i890;
import 'package:ameenx/data/services/recent_activity_service.dart' as _i904;
import 'package:ameenx/data/services/saving_account_service.dart' as _i569;
import 'package:ameenx/data/services/share_dividend_service.dart' as _i316;
import 'package:ameenx/data/services/share_payment_service.dart' as _i945;
import 'package:ameenx/data/services/taawun_promotion_service.dart' as _i72;
import 'package:ameenx/data/services/terms_of_service_service.dart' as _i319;
import 'package:ameenx/data/services/welfare_promotion_service.dart' as _i282;
import 'package:ameenx/data/services/welfare_service.dart' as _i233;
import 'package:ameenx/data/services/yearly_summary_service.dart' as _i273;
import 'package:ameenx/features/accounts/bloc/nobook_transaction_cubit.dart'
    as _i91;
import 'package:ameenx/features/accounts/bloc/saving_account_cubit.dart'
    as _i487;
import 'package:ameenx/features/accounts/bloc/statement_cubit/statement_cubit.dart'
    as _i280;
import 'package:ameenx/features/accounts/domain/repo/nobook_transaction_repository.dart'
    as _i295;
import 'package:ameenx/features/accounts/domain/repo/saving_account_repository.dart'
    as _i583;
import 'package:ameenx/features/contact_us/cubit/branch_cubit.dart' as _i531;
import 'package:ameenx/features/contact_us/domain/repo/branch_repo.dart'
    as _i580;
import 'package:ameenx/features/emergency_alert/cubit/emergency_alert_cubit.dart'
    as _i565;
import 'package:ameenx/features/emergency_alert/domain/repo/emergency_alert_repo.dart'
    as _i532;
import 'package:ameenx/features/forget_pin/bloc/forgot_pin_idcard_bloc/forgot_pin_idcard_bloc.dart'
    as _i947;
import 'package:ameenx/features/forget_pin/bloc/forgot_pin_member_id_bloc/forgot_pin_member_id_bloc.dart'
    as _i928;
import 'package:ameenx/features/forget_pin/bloc/forgot_pin_otp_bloc/forgot_pin_otp_bloc.dart'
    as _i854;
import 'package:ameenx/features/forget_pin/bloc/forgot_pin_photo_bloc/forgot_pin_photo_bloc.dart'
    as _i1044;
import 'package:ameenx/features/home/cubit/overview_cubit/overview_cubit.dart'
    as _i509;
import 'package:ameenx/features/home/cubit/recent_activity_cubit/recent_activity_cubit.dart'
    as _i427;
import 'package:ameenx/features/home/domain/repository/overview_repository.dart'
    as _i301;
import 'package:ameenx/features/home/domain/repository/recent_activity_repository.dart'
    as _i207;
import 'package:ameenx/features/loan/bloc/loan_contact_cubit.dart' as _i639;
import 'package:ameenx/features/loan/bloc/loan_detail_cubit.dart' as _i92;
import 'package:ameenx/features/loan/bloc/loan_payment_cubit.dart' as _i1052;
import 'package:ameenx/features/loan/bloc/loan_promotion_cubit.dart' as _i106;
import 'package:ameenx/features/loan/domain/repo/loan_contact_repository.dart'
    as _i501;
import 'package:ameenx/features/loan/domain/repo/loan_detail_repository.dart'
    as _i536;
import 'package:ameenx/features/loan/domain/repo/loan_payment_repository.dart'
    as _i171;
import 'package:ameenx/features/loan/domain/repo/loan_promotion_repository.dart'
    as _i100;
import 'package:ameenx/features/member/cubit/profile_photo_cubit/profile_photo_cubit.dart'
    as _i115;
import 'package:ameenx/features/member/domain/repositories/member_photo_repository.dart'
    as _i737;
import 'package:ameenx/features/member/domain/repositories/member_repository.dart'
    as _i556;
import 'package:ameenx/features/member/domain/repositories/member_share_repository.dart'
    as _i835;
import 'package:ameenx/features/news/cubit/news_cubit/news_cubit.dart' as _i995;
import 'package:ameenx/features/news/cubit/news_detail_cubit/news_detail_cubit.dart'
    as _i315;
import 'package:ameenx/features/news/domain/repo/news_repo.dart' as _i612;
import 'package:ameenx/features/noti/bloc/notification_cubit.dart' as _i936;
import 'package:ameenx/features/noti/domain/repo/notification_repository.dart'
    as _i935;
import 'package:ameenx/features/policy_update/bloc/policy_update_cubit.dart'
    as _i759;
import 'package:ameenx/features/policy_update/domain/repo/policy_update_repository.dart'
    as _i337;
import 'package:ameenx/features/setting/bloc/change_pin_bloc.dart' as _i958;
import 'package:ameenx/features/setting/bloc/line_link_cubit.dart' as _i625;
import 'package:ameenx/features/setting/bloc/notification_setting_cubit.dart'
    as _i23;
import 'package:ameenx/features/setting/domain/repo/line_link_repository.dart'
    as _i963;
import 'package:ameenx/features/setting/domain/repo/notification_setting_repository.dart'
    as _i35;
import 'package:ameenx/features/share/cubit/member_detail_cubit/member_detail_cubit.dart'
    as _i803;
import 'package:ameenx/features/share/cubit/member_share_cubit/member_share_cubit.dart'
    as _i186;
import 'package:ameenx/features/share/cubit/share_payment_cubit/share_payment_cubit.dart'
    as _i697;
import 'package:ameenx/features/share/domain/repositories/share_payment_repository.dart'
    as _i588;
import 'package:ameenx/features/share_dividend/cubit/share_dividend_cubit.dart'
    as _i942;
import 'package:ameenx/features/share_dividend/domain/repo/share_dividend_repository.dart'
    as _i99;
import 'package:ameenx/features/sum/cubit/yearly_summary_cubit.dart' as _i165;
import 'package:ameenx/features/sum/domain/repo/yearly_summary_repository.dart'
    as _i738;
import 'package:ameenx/features/taawun/bloc/taawun_promotion_cubit.dart'
    as _i465;
import 'package:ameenx/features/taawun/domain/repo/taawun_promotion_repository.dart'
    as _i211;
import 'package:ameenx/features/verify_identity/bloc/birth_phone_entry_bloc/birth_phone_entry_bloc.dart'
    as _i276;
import 'package:ameenx/features/verify_identity/bloc/id_card_entry_bloc/id_card_entry_bloc.dart'
    as _i767;
import 'package:ameenx/features/verify_identity/bloc/id_card_photo_bloc/id_card_photo_bloc.dart'
    as _i144;
import 'package:ameenx/features/verify_identity/bloc/member_id_entry_bloc/member_id_entry_bloc.dart'
    as _i805;
import 'package:ameenx/features/verify_identity/bloc/otp_entry_bloc/otp_entry_bloc.dart'
    as _i378;
import 'package:ameenx/features/verify_identity/bloc/policy_acceptance_cubit/policy_acceptance_cubit.dart'
    as _i105;
import 'package:ameenx/features/verify_identity/bloc/set_pin_bloc/set_pin_bloc.dart'
    as _i190;
import 'package:ameenx/features/verify_identity/bloc/step_up_bloc/step_up_bloc.dart'
    as _i361;
import 'package:ameenx/features/verify_identity/domain/repositories/auth_repository.dart'
    as _i757;
import 'package:ameenx/features/welcome/cubit/home_background_cubit/home_background_cubit.dart'
    as _i157;
import 'package:ameenx/features/welcome/cubit/member_basic_cubit/member_cubit.dart'
    as _i443;
import 'package:ameenx/features/welcome/domain/repo/home_background_repo.dart'
    as _i574;
import 'package:ameenx/features/welfare/bloc/welfare_cubit.dart' as _i681;
import 'package:ameenx/features/welfare/bloc/welfare_promotion_cubit.dart'
    as _i974;
import 'package:ameenx/features/welfare/domain/repo/welfare_promotion_repository.dart'
    as _i970;
import 'package:ameenx/features/welfare/domain/repo/welfare_repository.dart'
    as _i665;
import 'package:connectivity_plus/connectivity_plus.dart' as _i895;
import 'package:flutter_secure_storage/flutter_secure_storage.dart' as _i558;
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  _i174.GetIt init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    final registerModule = _$RegisterModule();
    gh.singleton<_i645.DeepLinkService>(() => _i645.DeepLinkService());
    gh.singleton<_i343.ServerUnreachableNotifier>(
      () => _i343.ServerUnreachableNotifier(),
    );
    gh.singleton<_i779.SessionExpiredNotifier>(
      () => _i779.SessionExpiredNotifier(),
    );
    gh.lazySingleton<_i359.LocalAuthService>(() => _i359.LocalAuthService());
    gh.lazySingleton<_i454.CryptoService>(() => _i454.CryptoService());
    gh.lazySingleton<_i558.FlutterSecureStorage>(
      () => registerModule.secureStorage,
    );
    gh.lazySingleton<_i895.Connectivity>(() => registerModule.connectivity);
    gh.lazySingleton<_i155.InMemorySession>(() => _i155.InMemorySession());
    gh.factory<_i687.AuthInterceptor>(
      () => _i687.AuthInterceptor(
        gh<_i155.InMemorySession>(),
        gh<_i779.SessionExpiredNotifier>(),
      ),
    );
    gh.lazySingleton<_i57.BiometricPinCache>(
      () => _i57.BiometricPinCache(gh<_i558.FlutterSecureStorage>()),
    );
    gh.lazySingleton<_i925.DeviceIdService>(
      () => _i925.DeviceIdService(gh<_i558.FlutterSecureStorage>()),
    );
    gh.lazySingleton<_i524.SecureTokenStorage>(
      () => _i524.SecureTokenStorage(gh<_i558.FlutterSecureStorage>()),
    );
    gh.factory<_i851.ServerUnreachableInterceptor>(
      () => _i851.ServerUnreachableInterceptor(
        gh<_i343.ServerUnreachableNotifier>(),
      ),
    );
    gh.lazySingleton<_i373.ConnectivityCubit>(
      () => _i373.ConnectivityCubit(gh<_i895.Connectivity>()),
    );
    gh.lazySingleton<_i680.PublicDioClient>(
      () => _i680.PublicDioClient.create(
        gh<_i851.ServerUnreachableInterceptor>(),
      ),
    );
    gh.lazySingleton<_i156.DioClient>(
      () => _i156.DioClient.create(
        gh<_i687.AuthInterceptor>(),
        gh<_i851.ServerUnreachableInterceptor>(),
      ),
    );
    gh.factory<_i864.BranchService>(
      () => _i864.BranchService(
        gh<_i680.PublicDioClient>(),
        gh<_i454.CryptoService>(),
      ),
    );
    gh.factory<_i638.EmergencyAlertService>(
      () => _i638.EmergencyAlertService(
        gh<_i680.PublicDioClient>(),
        gh<_i454.CryptoService>(),
      ),
    );
    gh.factory<_i350.ForgotPinService>(
      () => _i350.ForgotPinService(
        gh<_i680.PublicDioClient>(),
        gh<_i454.CryptoService>(),
      ),
    );
    gh.factory<_i269.HomeBackgroundService>(
      () => _i269.HomeBackgroundService(
        gh<_i680.PublicDioClient>(),
        gh<_i454.CryptoService>(),
      ),
    );
    gh.factory<_i1007.IdentityVerificationService>(
      () => _i1007.IdentityVerificationService(
        gh<_i680.PublicDioClient>(),
        gh<_i454.CryptoService>(),
      ),
    );
    gh.factory<_i494.LoanPromotionService>(
      () => _i494.LoanPromotionService(
        gh<_i680.PublicDioClient>(),
        gh<_i454.CryptoService>(),
      ),
    );
    gh.factory<_i72.TaawunPromotionService>(
      () => _i72.TaawunPromotionService(
        gh<_i680.PublicDioClient>(),
        gh<_i454.CryptoService>(),
      ),
    );
    gh.factory<_i282.WelfarePromotionService>(
      () => _i282.WelfarePromotionService(
        gh<_i680.PublicDioClient>(),
        gh<_i454.CryptoService>(),
      ),
    );
    gh.lazySingleton<_i100.LoanPromotionRepository>(
      () => _i261.LoanPromotionRepositoryImpl(gh<_i494.LoanPromotionService>()),
    );
    gh.lazySingleton<_i574.HomeBackgroundRepository>(
      () =>
          _i471.HomeBackgroundRepositoryImpl(gh<_i269.HomeBackgroundService>()),
    );
    gh.factory<_i106.LoanPromotionCubit>(
      () => _i106.LoanPromotionCubit(gh<_i100.LoanPromotionRepository>()),
    );
    gh.factory<_i157.HomeBackgroundCubit>(
      () => _i157.HomeBackgroundCubit(
        gh<_i574.HomeBackgroundRepository>(),
        gh<_i155.InMemorySession>(),
      ),
    );
    gh.lazySingleton<_i970.WelfarePromotionRepository>(
      () => _i563.WelfarePromotionRepositoryImpl(
        gh<_i282.WelfarePromotionService>(),
      ),
    );
    gh.factory<_i974.WelfarePromotionCubit>(
      () => _i974.WelfarePromotionCubit(gh<_i970.WelfarePromotionRepository>()),
    );
    gh.lazySingleton<_i580.BranchRepository>(
      () => _i191.BranchRepositoryImpl(gh<_i864.BranchService>()),
    );
    gh.factory<_i327.AuthService>(
      () => _i327.AuthService(
        gh<_i680.PublicDioClient>(),
        gh<_i156.DioClient>(),
        gh<_i454.CryptoService>(),
      ),
    );
    gh.factory<_i319.TermsOfServiceService>(
      () => _i319.TermsOfServiceService(
        gh<_i680.PublicDioClient>(),
        gh<_i156.DioClient>(),
        gh<_i454.CryptoService>(),
      ),
    );
    gh.lazySingleton<_i757.AuthRepository>(
      () => _i528.AuthRepositoryImpl(
        gh<_i327.AuthService>(),
        gh<_i1007.IdentityVerificationService>(),
        gh<_i524.SecureTokenStorage>(),
        gh<_i925.DeviceIdService>(),
        gh<_i155.InMemorySession>(),
        gh<_i319.TermsOfServiceService>(),
        gh<_i350.ForgotPinService>(),
        gh<_i57.BiometricPinCache>(),
      ),
    );
    gh.factory<_i164.DeviceTokenService>(
      () => _i164.DeviceTokenService(
        gh<_i156.DioClient>(),
        gh<_i454.CryptoService>(),
      ),
    );
    gh.factory<_i412.LineLinkService>(
      () => _i412.LineLinkService(
        gh<_i156.DioClient>(),
        gh<_i454.CryptoService>(),
      ),
    );
    gh.factory<_i125.MemberPhotoService>(
      () => _i125.MemberPhotoService(
        gh<_i156.DioClient>(),
        gh<_i454.CryptoService>(),
      ),
    );
    gh.factory<_i953.NewsService>(
      () => _i953.NewsService(gh<_i156.DioClient>(), gh<_i454.CryptoService>()),
    );
    gh.factory<_i934.NotificationService>(
      () => _i934.NotificationService(
        gh<_i156.DioClient>(),
        gh<_i454.CryptoService>(),
      ),
    );
    gh.factory<_i446.NotificationSettingService>(
      () => _i446.NotificationSettingService(
        gh<_i156.DioClient>(),
        gh<_i454.CryptoService>(),
      ),
    );
    gh.factory<_i531.BranchCubit>(
      () => _i531.BranchCubit(gh<_i580.BranchRepository>()),
    );
    gh.lazySingleton<_i612.NewsRepository>(
      () => _i802.NewsRepositoryImpl(gh<_i953.NewsService>()),
    );
    gh.factory<_i411.LoanContactService>(
      () => _i411.LoanContactService(
        gh<_i156.DioClient>(),
        gh<_i454.CryptoService>(),
        gh<_i155.InMemorySession>(),
      ),
    );
    gh.factory<_i542.LoanDetailService>(
      () => _i542.LoanDetailService(
        gh<_i156.DioClient>(),
        gh<_i454.CryptoService>(),
        gh<_i155.InMemorySession>(),
      ),
    );
    gh.factory<_i252.LoanPaymentService>(
      () => _i252.LoanPaymentService(
        gh<_i156.DioClient>(),
        gh<_i454.CryptoService>(),
        gh<_i155.InMemorySession>(),
      ),
    );
    gh.factory<_i551.MemberService>(
      () => _i551.MemberService(
        gh<_i156.DioClient>(),
        gh<_i454.CryptoService>(),
        gh<_i155.InMemorySession>(),
      ),
    );
    gh.factory<_i21.MemberShareService>(
      () => _i21.MemberShareService(
        gh<_i156.DioClient>(),
        gh<_i454.CryptoService>(),
        gh<_i155.InMemorySession>(),
      ),
    );
    gh.factory<_i278.AccountTransactionService>(
      () => _i278.AccountTransactionService(
        gh<_i156.DioClient>(),
        gh<_i454.CryptoService>(),
        gh<_i155.InMemorySession>(),
      ),
    );
    gh.factory<_i890.OverviewService>(
      () => _i890.OverviewService(
        gh<_i156.DioClient>(),
        gh<_i454.CryptoService>(),
        gh<_i155.InMemorySession>(),
      ),
    );
    gh.factory<_i904.RecentActivityService>(
      () => _i904.RecentActivityService(
        gh<_i156.DioClient>(),
        gh<_i454.CryptoService>(),
        gh<_i155.InMemorySession>(),
      ),
    );
    gh.factory<_i569.SavingAccountService>(
      () => _i569.SavingAccountService(
        gh<_i156.DioClient>(),
        gh<_i454.CryptoService>(),
        gh<_i155.InMemorySession>(),
      ),
    );
    gh.factory<_i316.ShareDividendService>(
      () => _i316.ShareDividendService(
        gh<_i156.DioClient>(),
        gh<_i454.CryptoService>(),
        gh<_i155.InMemorySession>(),
      ),
    );
    gh.factory<_i945.SharePaymentService>(
      () => _i945.SharePaymentService(
        gh<_i156.DioClient>(),
        gh<_i454.CryptoService>(),
        gh<_i155.InMemorySession>(),
      ),
    );
    gh.factory<_i233.WelfareService>(
      () => _i233.WelfareService(
        gh<_i156.DioClient>(),
        gh<_i454.CryptoService>(),
        gh<_i155.InMemorySession>(),
      ),
    );
    gh.factory<_i273.YearlySummaryService>(
      () => _i273.YearlySummaryService(
        gh<_i156.DioClient>(),
        gh<_i454.CryptoService>(),
        gh<_i155.InMemorySession>(),
      ),
    );
    gh.factory<_i947.ForgotPinIdCardBloc>(
      () => _i947.ForgotPinIdCardBloc(gh<_i757.AuthRepository>()),
    );
    gh.factory<_i928.ForgotPinMemberIdBloc>(
      () => _i928.ForgotPinMemberIdBloc(gh<_i757.AuthRepository>()),
    );
    gh.factory<_i854.ForgotPinOtpBloc>(
      () => _i854.ForgotPinOtpBloc(gh<_i757.AuthRepository>()),
    );
    gh.factory<_i1044.ForgotPinPhotoBloc>(
      () => _i1044.ForgotPinPhotoBloc(gh<_i757.AuthRepository>()),
    );
    gh.factory<_i958.ChangePinBloc>(
      () => _i958.ChangePinBloc(gh<_i757.AuthRepository>()),
    );
    gh.factory<_i276.BirthPhoneEntryBloc>(
      () => _i276.BirthPhoneEntryBloc(gh<_i757.AuthRepository>()),
    );
    gh.factory<_i767.IdCardEntryBloc>(
      () => _i767.IdCardEntryBloc(gh<_i757.AuthRepository>()),
    );
    gh.factory<_i144.IdCardPhotoBloc>(
      () => _i144.IdCardPhotoBloc(gh<_i757.AuthRepository>()),
    );
    gh.factory<_i805.MemberIdEntryBloc>(
      () => _i805.MemberIdEntryBloc(gh<_i757.AuthRepository>()),
    );
    gh.factory<_i378.OtpEntryBloc>(
      () => _i378.OtpEntryBloc(gh<_i757.AuthRepository>()),
    );
    gh.factory<_i105.PolicyAcceptanceCubit>(
      () => _i105.PolicyAcceptanceCubit(gh<_i757.AuthRepository>()),
    );
    gh.factory<_i361.StepUpBloc>(
      () => _i361.StepUpBloc(gh<_i757.AuthRepository>()),
    );
    gh.lazySingleton<_i532.EmergencyAlertRepository>(
      () =>
          _i676.EmergencyAlertRepositoryImpl(gh<_i638.EmergencyAlertService>()),
    );
    gh.lazySingleton<_i211.TaawunPromotionRepository>(
      () => _i1051.TaawunPromotionRepositoryImpl(
        gh<_i72.TaawunPromotionService>(),
      ),
    );
    gh.lazySingleton<_i963.LineLinkRepository>(
      () => _i74.LineLinkRepositoryImpl(gh<_i412.LineLinkService>()),
    );
    gh.lazySingleton<_i35.NotificationSettingRepository>(
      () => _i384.NotificationSettingRepositoryImpl(
        gh<_i446.NotificationSettingService>(),
      ),
    );
    gh.lazySingleton<_i536.LoanDetailRepository>(
      () => _i291.LoanDetailRepositoryImpl(gh<_i542.LoanDetailService>()),
    );
    gh.lazySingleton<_i501.LoanContactRepository>(
      () => _i98.LoanContactRepositoryImpl(gh<_i411.LoanContactService>()),
    );
    gh.lazySingleton<_i935.NotificationRepository>(
      () => _i695.NotificationRepositoryImpl(gh<_i934.NotificationService>()),
    );
    gh.lazySingleton<_i99.ShareDividendRepository>(
      () => _i417.ShareDividendRepositoryImpl(gh<_i316.ShareDividendService>()),
    );
    gh.lazySingleton<_i556.MemberRepository>(
      () => _i220.MemberRepositoryImpl(gh<_i551.MemberService>()),
    );
    gh.lazySingleton<_i737.MemberPhotoRepository>(
      () => _i253.MemberPhotoRepositoryImpl(gh<_i125.MemberPhotoService>()),
    );
    gh.factory<_i995.NewsListCubit>(
      () => _i995.NewsListCubit(gh<_i612.NewsRepository>()),
    );
    gh.factory<_i315.NewsDetailCubit>(
      () => _i315.NewsDetailCubit(gh<_i612.NewsRepository>()),
    );
    gh.factory<_i465.TaawunPromotionCubit>(
      () => _i465.TaawunPromotionCubit(gh<_i211.TaawunPromotionRepository>()),
    );
    gh.factory<_i565.EmergencyAlertCubit>(
      () => _i565.EmergencyAlertCubit(gh<_i532.EmergencyAlertRepository>()),
    );
    gh.lazySingleton<_i301.OverviewRepository>(
      () => _i683.OverviewRepositoryImpl(gh<_i890.OverviewService>()),
    );
    gh.lazySingleton<_i337.PolicyUpdateRepository>(
      () => _i657.PolicyUpdateRepositoryImpl(gh<_i319.TermsOfServiceService>()),
    );
    gh.factory<_i115.ProfilePhotoCubit>(
      () => _i115.ProfilePhotoCubit(gh<_i737.MemberPhotoRepository>()),
    );
    gh.lazySingleton<_i207.RecentActivityRepository>(
      () => _i1041.RecentActivityRepositoryImpl(
        gh<_i904.RecentActivityService>(),
      ),
    );
    gh.lazySingleton<_i456.PushNotificationService>(
      () => _i456.PushNotificationService(
        gh<_i164.DeviceTokenService>(),
        gh<_i155.InMemorySession>(),
      ),
    );
    gh.lazySingleton<_i295.AccountTransactionRepository>(
      () => _i393.AccountTransactionRepositoryImpl(
        gh<_i278.AccountTransactionService>(),
      ),
    );
    gh.factory<_i936.NotificationCubit>(
      () => _i936.NotificationCubit(
        gh<_i935.NotificationRepository>(),
        gh<_i456.PushNotificationService>(),
      ),
    );
    gh.factory<_i562.BootstrapBloc>(
      () => _i562.BootstrapBloc(
        gh<_i757.AuthRepository>(),
        gh<_i456.PushNotificationService>(),
      ),
    );
    gh.factory<_i190.SetPinBloc>(
      () => _i190.SetPinBloc(
        gh<_i757.AuthRepository>(),
        gh<_i456.PushNotificationService>(),
      ),
    );
    gh.lazySingleton<_i835.MemberShareRepository>(
      () => _i875.MemberShareRepositoryImpl(gh<_i21.MemberShareService>()),
    );
    gh.lazySingleton<_i738.YearlySummaryRepository>(
      () => _i201.YearlySummaryRepositoryImpl(gh<_i273.YearlySummaryService>()),
    );
    gh.factory<_i639.LoanContactCubit>(
      () => _i639.LoanContactCubit(gh<_i501.LoanContactRepository>()),
    );
    gh.factory<_i625.LineLinkCubit>(
      () => _i625.LineLinkCubit(gh<_i963.LineLinkRepository>()),
    );
    gh.factory<_i23.NotificationSettingCubit>(
      () => _i23.NotificationSettingCubit(
        gh<_i35.NotificationSettingRepository>(),
      ),
    );
    gh.lazySingleton<_i588.SharePaymentRepository>(
      () => _i360.SharePaymentRepositoryImpl(gh<_i945.SharePaymentService>()),
    );
    gh.factory<_i186.MemberShareCubit>(
      () => _i186.MemberShareCubit(gh<_i835.MemberShareRepository>()),
    );
    gh.lazySingleton<_i171.LoanPaymentRepository>(
      () => _i397.LoanPaymentRepositoryImpl(gh<_i252.LoanPaymentService>()),
    );
    gh.factory<_i942.ShareDividendCubit>(
      () => _i942.ShareDividendCubit(gh<_i99.ShareDividendRepository>()),
    );
    gh.factory<_i803.MemberDetailCubit>(
      () => _i803.MemberDetailCubit(gh<_i556.MemberRepository>()),
    );
    gh.factory<_i443.MemberBasicCubit>(
      () => _i443.MemberBasicCubit(gh<_i556.MemberRepository>()),
    );
    gh.lazySingleton<_i583.SavingAccountRepository>(
      () => _i998.SavingAccountRepositoryImpl(gh<_i569.SavingAccountService>()),
    );
    gh.factory<_i509.OverviewCubit>(
      () => _i509.OverviewCubit(gh<_i301.OverviewRepository>()),
    );
    gh.lazySingleton<_i665.WelfareRepository>(
      () => _i173.WelfareRepositoryImpl(gh<_i233.WelfareService>()),
    );
    gh.factory<_i92.LoanDetailCubit>(
      () => _i92.LoanDetailCubit(gh<_i536.LoanDetailRepository>()),
    );
    gh.factory<_i427.RecentActivityCubit>(
      () => _i427.RecentActivityCubit(gh<_i207.RecentActivityRepository>()),
    );
    gh.factory<_i165.YearlySummaryCubit>(
      () => _i165.YearlySummaryCubit(gh<_i738.YearlySummaryRepository>()),
    );
    gh.factory<_i487.SavingAccountCubit>(
      () => _i487.SavingAccountCubit(gh<_i583.SavingAccountRepository>()),
    );
    gh.factory<_i681.WelfareCubit>(
      () => _i681.WelfareCubit(gh<_i665.WelfareRepository>()),
    );
    gh.factory<_i91.AccountTransactionCubit>(
      () => _i91.AccountTransactionCubit(
        gh<_i295.AccountTransactionRepository>(),
      ),
    );
    gh.factory<_i280.StatementCubit>(
      () => _i280.StatementCubit(gh<_i295.AccountTransactionRepository>()),
    );
    gh.factory<_i759.PolicyUpdateCubit>(
      () => _i759.PolicyUpdateCubit(gh<_i337.PolicyUpdateRepository>()),
    );
    gh.factory<_i697.SharePaymentCubit>(
      () => _i697.SharePaymentCubit(gh<_i588.SharePaymentRepository>()),
    );
    gh.factory<_i1052.LoanPaymentCubit>(
      () => _i1052.LoanPaymentCubit(gh<_i171.LoanPaymentRepository>()),
    );
    return this;
  }
}

class _$RegisterModule extends _i985.RegisterModule {}

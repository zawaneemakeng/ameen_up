import 'package:ameenx/core/enum/session_status.dart';
import 'package:ameenx/core/env/api_environment.dart';
import 'package:ameenx/core/env/env.dart';
import 'package:ameenx/data/models/terms_of_service_models.dart';
import 'package:ameenx/data/services/forgot_pin_service.dart';
import 'package:ameenx/data/services/identity_verification_service.dart';
import 'package:ameenx/data/services/terms_of_service_service.dart';
import 'package:injectable/injectable.dart';

import '../../core/error/auth_exceptions.dart';
import '../../core/storage/biometric_pin_cache.dart';
import '../../core/storage/device_id_service.dart';
import '../../core/storage/in_memory_session.dart';
import '../../core/storage/secure_token_storage.dart';
import '../../features/verify_identity/domain/repositories/auth_repository.dart';
import '../services/auth_service.dart';

@LazySingleton(as: AuthRepository)
class AuthRepositoryImpl implements AuthRepository {
  final AuthService _service;
  final IdentityVerificationService _identityService;
  final SecureTokenStorage _tokenStorage;
  final DeviceIdService _deviceIdService;
  final InMemorySession _session;
  final TermsOfServiceService _termsOfServiceService;
  final ForgotPinService _forgotPinService;
  final BiometricPinCache _biometricPinCache;

  AuthRepositoryImpl(
    this._service,
    this._identityService, // ✅ เพิ่มใหม่ (แยกจาก AuthService เดิม)
    this._tokenStorage,
    this._deviceIdService,
    this._session,
    this._termsOfServiceService,
    this._forgotPinService, // ✅ เพิ่มใหม่
    this._biometricPinCache,
  );

  String _requireForgotPinToken(String stepName) {
    final token = _session.forgotPinChainToken;
    if (token == null || token.isEmpty) {
      throw StateError('ต้องผ่าน step ก่อนหน้ามาก่อนถึงจะเรียก $stepName ได้');
    }
    return token;
  }

  @override
  Future<void> forgotPinVerifyIdCard(String idCard) async {
    final result = await _forgotPinService.verifyIdCard(idCard);
    _session.setForgotPinChainToken(result.forgotPinIdCardToken);
  }

  @override
  Future<TermsOfServiceCurrentResponse> getCurrentPolicy() =>
      _termsOfServiceService.getCurrent();

  @override
  Future<void> acceptPolicyPresignup(String version) async {
    final result = await _termsOfServiceService.acceptPresignup(version);
    // ตั้งต้น chain token ตัวแรก — step 1 (verifyIdCard) จะดึงไปใช้ต่อ
    _session.setIdentityChainToken(result.policyAcceptToken);
  }

  /// helper กลาง: ดึง identityChainToken ปัจจุบัน โยน StateError ถ้าเรียกข้าม step
  String _requireChainToken(String stepName) {
    final token = _session.identityChainToken;
    if (token == null || token.isEmpty) {
      throw StateError('ต้องผ่าน step ก่อนหน้ามาก่อนถึงจะเรียก $stepName ได้');
    }
    return token;
  }

  /// บัญชีทดสอบอยู่แค่ฝั่ง staging (DB co_ameen_nkh_stg) เลขบัตรจริงอยู่ฝั่ง
  /// production (DB co_ameen_nkh) — พอรู้เลขบัตรที่ step 1 ถึงจะรู้ว่าต้องคุยกับ
  /// เครื่องไหน ตรงนี้จึงสลับปลายทางให้ก่อนยิง verify-id-card
  ///
  /// ถ้าเครื่องเปลี่ยนจริง ต้องยอมรับข้อตกลงใหม่บนเครื่องปลายทางด้วย เพราะ
  /// policy_accept_token ที่ได้มาตอนกดยอมรับ ถูกเซ็นด้วย JWT_SECRET_KEY ของ
  /// อีกเครื่อง เอามาใช้ต่อไม่ได้ (จะเด้ง chain token ไม่ถูกต้อง)
  @override
  Future<void> prepareApiEnvironmentForIdCard(String idCard) async {
    final wantStaging = Env.isDemoIdCard(idCard);
    if (wantStaging == Env.isStagingApi) return;

    await setUseStagingApi(wantStaging);

    final policy = await getCurrentPolicy();
    await acceptPolicyPresignup(policy.version);
  }

  // AuthRepositoryImpl — ต้องมี chain token (policy_accept_token) มาก่อนแล้วเท่านั้น
  @override
  Future<void> verifyIdCard(String idCard) async {
    final policyAcceptToken = _requireChainToken(
      'verifyIdCard',
    ); // ✅ เปลี่ยนจากไม่เช็คอะไรเลย
    final result = await _identityService.verifyIdCard(
      idCard,
      policyAcceptToken,
    );
    _session.setIdentityChainToken(result.idCardVerifyToken);
  }

  @override
  Future<void> verifyMemberId(String memId) async {
    final token = _requireChainToken('verifyMemberId');
    final result = await _identityService.verifyMemberId(
      memId: memId,
      idCardVerifyToken: token,
    );
    _session.setIdentityChainToken(result.memberVerifyToken);
  }

  @override
  Future<bool> verifyBirthPhone({
    required String birthDate,
    required String mobileTel,
  }) async {
    final token = _requireChainToken('verifyBirthPhone');
    final result = await _identityService.verifyBirthPhone(
      birthDate: birthDate,
      mobileTel: mobileTel,
      memberVerifyToken: token,
    );

    // บัญชี demo: server ออก photo_verify_token มาให้เลย เก็บเป็น chain token
    // แทน identity_verify_token ได้ทันที (step ถัดไปคือ OTP ที่ต้องใช้ token ตัวนี้)
    final photoToken = result.photoVerifyToken;
    if (photoToken != null) {
      _session.setIdentityChainToken(photoToken);
      return true;
    }

    _session.setIdentityChainToken(result.identityVerifyToken);
    return false;
  }

  @override
  Future<bool> verifyIdCardPhoto({
    required String ocrIdCard,
    required String imageBase64,
  }) async {
    final token = _requireChainToken('verifyIdCardPhoto');
    final result = await _identityService.verifyIdCardPhoto(
      ocrIdCard: ocrIdCard,
      imageBase64: imageBase64,
      identityVerifyToken: token,
    );

    if (result.matched) {
      // ✅ ผ่านแล้วเท่านั้นถึง advance ไป token ใหม่ (เดินหน้าเข้า step 5)
      _session.setIdentityChainToken(result.photoVerifyToken);
    }
    // ไม่ matched -> ไม่แตะ token เดิม (เก็บไว้ retry ถ่ายใหม่ได้จนกว่าจะหมดอายุ 10 นาที)

    return result.matched;
  }

  @override
  Future<({String phoneMasked, int expiresIn})> requestOtp() async {
    final token = _requireChainToken('requestOtp');

    final result = await _identityService.requestOtp(photoVerifyToken: token);
    _session.setOtpRef(result.otpRef);

    return (phoneMasked: result.phoneMasked, expiresIn: result.expiresIn);
  }

  @override
  Future<({String provisionToken, bool isNewUser})> verifyOtp(
    String otp,
  ) async {
    final token = _requireChainToken('verifyOtp');
    final deviceId = await _deviceIdService.getOrCreate();

    final result = await _identityService.verifyOtp(
      otp: otp,
      deviceId: deviceId,
      photoVerifyToken: token,
      otpRef: _session.otpRef,
    );

    _session.setProvisionToken(result.provisionToken);
    _session
        .clearIdentityChain(); // ใช้ครบ chain แล้ว ทิ้งได้เลย (สำเร็จจบ step5)

    return (provisionToken: result.provisionToken, isNewUser: result.isNewUser);
  }

  @override
  Future<void> setPin({
    required String pin,
    required String provisionToken,
  }) async {
    final tokens = await _identityService.setPin(
      pin: pin,
      provisionToken: provisionToken,
    );

    // 🔴 จุดนี้ backend เพิ่ง revoke เครื่องเก่าทั้งหมด + ออก token คู่ใหม่ให้เครื่องนี้แล้ว
    await _tokenStorage.saveRefreshToken(tokens.refreshToken);
    _session.setAccessToken(tokens.accessToken);
    _session.provisionToken = null; // ใช้แล้วทิ้ง กันเอาไปใช้ซ้ำ
  }

  @override
  Future<SessionStatus> bootstrapSession() async {
    final refreshToken = await _tokenStorage.getRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) {
      return SessionStatus.noSession;
    }

    try {
      final result = await _service.refresh(refreshToken);
      _session.setAccessToken(result.accessToken);
      return SessionStatus.valid;
    } on RefreshTokenRevokedException {
      await clearSession();
      return SessionStatus.revokedOrExpired;
    } on RefreshTokenExpiredException {
      await clearSession();
      return SessionStatus.revokedOrExpired;
    } on RefreshTokenInvalidException {
      await clearSession();
      return SessionStatus.revokedOrExpired;
    } on NetworkException {
      // ตั้งใจไม่ clearSession() — refresh_token อาจยัง valid แค่ต่อ backend ไม่ได้ชั่วคราว
      return SessionStatus.networkError;
    } on ServerMaintenanceException {
      return SessionStatus.maintenance;
    } on ServerErrorException {
      return SessionStatus.serverError;
    } on AppException {
      // error อื่นๆ ที่ไม่คาดคิด (parse error ฯลฯ) — ไม่ clear เหมือนกัน และนับเป็น
      // "ระบบขัดข้อง" ไม่ใช่ "เน็ตมีปัญหา" จะได้ไม่ส่งผู้ใช้ไปนั่งแก้ wifi เปล่าๆ
      return SessionStatus.serverError;
    }
  }

  @override
  Future<void> stepUp(String pin) async {
    try {
      final result = await _service.stepUp(pin);
      _session.setStepUpToken(result.stepUpToken);
    } on AccessTokenInvalidException catch (original) {
      // access_token หมดอายุไม่ใช่ session พัง — refresh เงียบๆ แล้ว retry step-up
      final refreshToken = await _tokenStorage.getRefreshToken();
      if (refreshToken == null || refreshToken.isEmpty) {
        rethrow;
      }

      try {
        final refreshed = await _service.refresh(refreshToken);
        _session.setAccessToken(refreshed.accessToken);
      } on RefreshTokenRevokedException {
        throw original; // refresh_token พังจริง (revoke) -> ต้องยืนยันตัวตนใหม่
      } on RefreshTokenExpiredException {
        throw original; // refresh_token พังจริง (หมดอายุ) -> ต้องยืนยันตัวตนใหม่
      } on RefreshTokenInvalidException {
        throw original; // refresh_token พังจริง (ไม่ถูกต้อง) -> ต้องยืนยันตัวตนใหม่
      }
      // error อื่น (เช่น NetworkException) ไม่ throw original ปล่อย exception ของ refresh แทน

      // refresh สำเร็จ -> retry step-up อีกครั้งด้วย accessToken ใหม่
      final result = await _service.stepUp(pin);
      _session.setStepUpToken(result.stepUpToken);
    }
  }

  @override
  Future<void> changePin({
    required String oldPin,
    required String newPin,
  }) async {
    final result = await _service.changePin(oldPin: oldPin, newPin: newPin);
    // เพิ่งพิสูจน์ตัวตนด้วย oldPin ไปหมาดๆ -> ใช้ step_up_token ใหม่ที่ backend ออกมาให้เลย
    _session.setStepUpToken(result.stepUpToken);
  }

  @override
  Future<void> logout() async {
    try {
      await _service.logout();
    } catch (_) {
      // เมิน error ทุกแบบ — กด "ออกจากระบบ" ต้องออกได้เสมอแม้เน็ตหลุด
    }

    await clearSession();
  }

  @override
  Future<void> clearSession() async {
    await _tokenStorage.clear();
    // biometric ผูกกับคนที่เพิ่งออกไป ไม่ใช่กับเครื่อง — ปล่อยค้างไว้ไม่ได้
    await _biometricPinCache.clearForSessionEnd();
    _session.clear();
  }

  @override
  bool get hasValidStepUp => _session.hasStepUpToken;
  @override
  Future<void> forgotPinVerifyMemberId(String memId) async {
    final token = _requireForgotPinToken('forgotPinVerifyMemberId');
    final result = await _forgotPinService.verifyMemberId(
      memId: memId,
      forgotPinIdCardToken: token,
    );
    _session.setForgotPinChainToken(result.forgotPinMemberToken);
  }

  @override
  Future<bool> forgotPinVerifyPhoto({
    required String ocrIdCard,
    required String imageBase64,
  }) async {
    final token = _requireForgotPinToken('forgotPinVerifyPhoto');
    final deviceId = await _deviceIdService.getOrCreate();

    final result = await _forgotPinService.verifyPhoto(
      ocrIdCard: ocrIdCard,
      imageBase64: imageBase64,
      deviceId: deviceId,
      forgotPinMemberToken: token,
    );

    if (result.matched) {
      // ⚠️ เดิมตรงนี้ได้ provisionToken มาเลย (ข้าม OTP) ตั้งแต่เพิ่ม OTP เข้า flow (2026-08-28)
      // เก็บ forgot_pin_photo_token ต่อ chain ไปขอ OTP ที่ step D แทน
      _session.setForgotPinChainToken(result.forgotPinPhotoToken);
    }
    // ไม่ matched -> ไม่แตะ forgotPinChainToken เลย (เก็บไว้ retry ถ่ายใหม่ได้)

    return result.matched;
  }

  @override
  Future<({String phoneMasked, int expiresIn})> forgotPinRequestOtp() async {
    final token = _requireForgotPinToken('forgotPinRequestOtp');

    final result = await _forgotPinService.requestOtp(
      forgotPinPhotoToken: token,
    );
    _session.setOtpRef(result.otpRef);

    return (phoneMasked: result.phoneMasked, expiresIn: result.expiresIn);
  }

  @override
  Future<String> forgotPinVerifyOtp(String otp) async {
    final token = _requireForgotPinToken('forgotPinVerifyOtp');
    final deviceId = await _deviceIdService.getOrCreate();

    final result = await _forgotPinService.verifyOtp(
      otp: otp,
      deviceId: deviceId,
      forgotPinPhotoToken: token,
      otpRef: _session.otpRef,
    );

    // สำเร็จ -> เก็บ provisionToken ไว้ให้ SetPinPage ใช้ต่อ (เหมือน signup flow เป๊ะ)
    _session.setProvisionToken(result.provisionToken);
    _session.clearForgotPinChain(); // ใช้ครบ chain แล้ว ทิ้งได้เลย

    return result.provisionToken;
  }
}

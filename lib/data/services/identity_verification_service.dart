import 'package:ameenx/core/error/dio_error_helper.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import '../../core/constants/api_endpoints.dart';
import '../../core/crypto/crypto_service.dart';
import '../../core/crypto/encrypted_envelope.dart';
import '../../core/error/auth_exceptions.dart';
import '../../core/network/public_dio_client.dart';
import '../models/set_pin_models.dart';
import '../models/verify_identity_models.dart';

@injectable
class IdentityVerificationService {
  final PublicDioClient _publicDio;
  final CryptoService _crypto;

  IdentityVerificationService(this._publicDio, this._crypto);

  // ---------------- step 1: เช็ค id_card เดี่ยว ----------------
  Future<VerifyIdCardResponseData> verifyIdCard(
    String idCard,
    String policyAcceptToken,
  ) async {
    final request = VerifyIdCardRequest(idCard: idCard);
    final encrypted = await _crypto.encryptRequest(request.toJson());

    try {
      final response = await _publicDio.dio.post(
        ApiEndpoints.verifyIdCard,
        data: encrypted.payload.toJson(),
        options: Options(
          headers: {'Authorization': 'Bearer $policyAcceptToken'},
        ),
      );
      final envelope = EncryptedResponse.fromJson(response.data);
      final decrypted = _crypto.decryptResponse(envelope, encrypted.aesKey);
      return VerifyIdCardResponseData.fromJson(decrypted);
    } on DioException catch (e) {
      throw _mapChainStepError(e);
    }
  }

  // ---------------- step 2: เช็ค mem_id ร่วมกับ id_card ----------------
  /// [idCardVerifyToken] มาจาก step 1 แนบเป็น Bearer เฉพาะ request นี้เท่านั้น
  Future<VerifyMemberIdResponseData> verifyMemberId({
    required String memId,
    required String idCardVerifyToken,
  }) async {
    final request = VerifyMemberIdRequest(memId: memId);
    final encrypted = await _crypto.encryptRequest(request.toJson());

    try {
      final response = await _publicDio.dio.post(
        ApiEndpoints.verifyMemberId,
        data: encrypted.payload.toJson(),
        options: Options(
          headers: {'Authorization': 'Bearer $idCardVerifyToken'},
        ),
      );
      final envelope = EncryptedResponse.fromJson(response.data);
      final decrypted = _crypto.decryptResponse(envelope, encrypted.aesKey);
      return VerifyMemberIdResponseData.fromJson(decrypted);
    } on DioException catch (e) {
      throw _mapChainStepError(e);
    }
  }

  // ---------------- step 3: เช็ค birth_date+mobile_tel ร่วมกับ id_card+mem_id ----------------
  /// [memberVerifyToken] มาจาก step 2
  Future<VerifyBirthPhoneResponseData> verifyBirthPhone({
    required String birthDate,
    required String mobileTel,
    required String memberVerifyToken,
  }) async {
    final request = VerifyBirthPhoneRequest(
      birthDate: birthDate,
      mobileTel: mobileTel,
    );
    final encrypted = await _crypto.encryptRequest(request.toJson());

    try {
      final response = await _publicDio.dio.post(
        ApiEndpoints.verifyBirthPhone,
        data: encrypted.payload.toJson(),
        options: Options(
          headers: {'Authorization': 'Bearer $memberVerifyToken'},
        ),
      );
      final envelope = EncryptedResponse.fromJson(response.data);
      final decrypted = _crypto.decryptResponse(envelope, encrypted.aesKey);
      return VerifyBirthPhoneResponseData.fromJson(decrypted);
    } on DioException catch (e) {
      throw _mapVerifyBirthPhoneError(e);
    }
  }

  // ---------------- step 4: ถ่ายรูปบัตร + OCR ----------------
  /// [identityVerifyToken] มาจาก step 3
  /// ⚠️ payload เป็นรูป base64 อาจใหญ่ ระวัง timeout ของ Dio
  Future<VerifyIdCardPhotoResponseData> verifyIdCardPhoto({
    required String ocrIdCard,
    required String imageBase64,
    required String identityVerifyToken,
  }) async {
    final request = VerifyIdCardPhotoRequest(
      ocrIdCard: ocrIdCard,
      imageBase64: imageBase64,
    );
    final encrypted = await _crypto.encryptRequest(request.toJson());

    try {
      final response = await _publicDio.dio.post(
        ApiEndpoints.verifyIdCardPhoto,
        data: encrypted.payload.toJson(),
        options: Options(
          headers: {'Authorization': 'Bearer $identityVerifyToken'},
        ),
      );
      final envelope = EncryptedResponse.fromJson(response.data);
      final decrypted = _crypto.decryptResponse(envelope, encrypted.aesKey);
      return VerifyIdCardPhotoResponseData.fromJson(decrypted);
    } on DioException catch (e) {
      throw _mapChainStepError(e);
    }
  }

  // ---------------- step 5: OTP (mock) ----------------
  /// [photoVerifyToken] มาจาก step 4
  // ---------------- step 5a: สั่ง SMS gateway ส่ง OTP ----------------
  /// เรียกซ้ำได้ = ขอรหัสใหม่ (backend บันทึกทุกครั้งลง app_otp_logs)
  ///
  /// ไม่มี field อะไรใน request body — เบอร์ปลายทาง backend ดึงจาก photoVerifyToken เอง
  /// ที่ต้องเข้ารหัสส่งไปเพราะ envelope ต้องพา AES key ไปให้ backend เข้ารหัส response กลับ
  Future<RequestOtpResponseData> requestOtp({
    required String photoVerifyToken,
  }) async {
    final encrypted = await _crypto.encryptRequest(const <String, dynamic>{});

    try {
      final response = await _publicDio.dio.post(
        ApiEndpoints.requestOtp,
        data: encrypted.payload.toJson(),
        options: Options(
          headers: {'Authorization': 'Bearer $photoVerifyToken'},
        ),
      );
      final envelope = EncryptedResponse.fromJson(response.data);
      final decrypted = _crypto.decryptResponse(envelope, encrypted.aesKey);
      return RequestOtpResponseData.fromJson(decrypted);
    } on DioException catch (e) {
      throw _mapRequestOtpError(e);
    }
  }

  Future<VerifyOtpResponseData> verifyOtp({
    required String otp,
    required String deviceId,
    required String photoVerifyToken,
    String? otpRef,
  }) async {
    final request = VerifyOtpRequest(
      otp: otp,
      deviceId: deviceId,
      otpRef: otpRef,
    );
    final encrypted = await _crypto.encryptRequest(request.toJson());

    try {
      final response = await _publicDio.dio.post(
        ApiEndpoints.verifyOtp,
        data: encrypted.payload.toJson(),
        options: Options(
          headers: {'Authorization': 'Bearer $photoVerifyToken'},
        ),
      );
      final envelope = EncryptedResponse.fromJson(response.data);
      final decrypted = _crypto.decryptResponse(envelope, encrypted.aesKey);
      return VerifyOtpResponseData.fromJson(decrypted);
    } on DioException catch (e) {
      throw _mapVerifyOtpError(e);
    }
  }

  // ---------------- step 6: ตั้ง PIN ----------------
  Future<TokenResponseData> setPin({
    required String pin,
    required String provisionToken,
  }) async {
    final request = SetPinRequest(pin: pin);
    final encrypted = await _crypto.encryptRequest(request.toJson());

    try {
      final response = await _publicDio.dio.post(
        ApiEndpoints.setPin,
        data: encrypted.payload.toJson(),
        options: Options(headers: {'Authorization': 'Bearer $provisionToken'}),
      );
      final envelope = EncryptedResponse.fromJson(response.data);
      final decrypted = _crypto.decryptResponse(envelope, encrypted.aesKey);
      return TokenResponseData.fromJson(decrypted);
    } on DioException catch (e) {
      throw _mapSetPinError(e);
    }
  }

  // ---------------- error mapping ----------------

  /// ใช้ร่วมกันสำหรับ step 1-4: 401 = ข้อมูลไม่ตรง, 429 = rate limit
  AppException _mapChainStepError(DioException e) {
    final status = e.response?.statusCode;
    if (status == 401) return const MemberNotFoundException();
    if (status == 422) {
      final detail = e.response?.data?['detail']?.toString();
      return UnknownAppException(message: detail ?? 'ข้อมูลไม่ถูกต้อง');
    }
    if (status == 429) return e.rateLimited;
    if (e.isConnectionError) return const NetworkException();
    return e.commonFailure;
  }

  AppException _mapVerifyOtpError(DioException e) {
    final status = e.response?.statusCode;
    if (status == 401) return const InvalidOtpException();
    // 410 = OTP หมดอายุ/ถูกใช้ไปแล้ว -> ต้องกดขอรหัสใหม่ ไม่ใช่ให้กรอกซ้ำ
    if (status == 410) return const OtpExpiredException();
    if (status == 429) return e.rateLimited;
    if (e.isConnectionError) return const NetworkException();
    return e.commonFailure;
  }

  AppException _mapRequestOtpError(DioException e) {
    final status = e.response?.statusCode;
    // 401 ตรงนี้คือ photo_verify_token หมดอายุ (ไม่ใช่ OTP ผิด) -> ต้องเริ่ม flow ใหม่
    if (status == 401) return const ChainTokenInvalidException();
    if (status == 502) return const OtpSendFailedException();
    if (status == 429) return e.rateLimited;
    if (e.isConnectionError) return const NetworkException();
    return e.commonFailure;
  }

  AppException _mapVerifyBirthPhoneError(DioException e) {
    final status = e.response?.statusCode;
    final detail = e.response?.data?['detail']?.toString() ?? '';
    if (status == 401) {
      // ⚠️ เรียงลำดับตาม detail ที่ backend ส่งมา (ดู verify_birth_and_phone)
      // "ไม่มีเบอร์ในระบบ" ต้องเช็คก่อน เพราะข้อความมีคำว่า "เบอร์โทรศัพท์" ด้วย
      if (detail.contains('ติดต่อเจ้าหน้าที่')) {
        return const PhoneNotRegisteredException();
      }
      if (detail.contains('วันเกิด')) return const BirthDateMismatchException();
      if (detail.contains('เบอร์โทรศัพท์')) {
        return const PhoneMismatchException();
      }
      return const MemberNotFoundException();
    }
    if (status == 429) return e.rateLimited;
    if (e.isConnectionError) return const NetworkException();
    return e.commonFailure;
  }

  AppException _mapSetPinError(DioException e) {
    final status = e.response?.statusCode;
    if (status == 401) return const ProvisionTokenInvalidException();
    if (status == 422) {
      final detail = e.response?.data?['detail']?.toString();
      return PinPolicyException(detail ?? 'PIN ไม่ผ่านเงื่อนไขที่กำหนด');
    }
    if (status == 429) return e.rateLimited;
    if (e.isConnectionError) return const NetworkException();
    return e.commonFailure;
  }
}

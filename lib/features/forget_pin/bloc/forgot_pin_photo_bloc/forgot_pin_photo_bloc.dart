import 'dart:convert';
import 'dart:io';

import 'package:ameenx/core/error/auth_exceptions.dart';
import 'package:ameenx/features/verify_identity/domain/repositories/auth_repository.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

part 'forgot_pin_photo_event.dart';
part 'forgot_pin_photo_state.dart';

@injectable
class ForgotPinPhotoBloc
    extends Bloc<ForgotPinPhotoEvent, ForgotPinPhotoState> {
  final AuthRepository _authRepository;

  ForgotPinPhotoBloc(this._authRepository) : super(const ForgotPinPhotoIdle()) {
    on<ForgotPinPhotoAndOcrReady>(_onPhotoAndOcrReady);
    on<ForgotPinPhotoRetakeRequested>(
      (event, emit) => emit(const ForgotPinPhotoIdle()),
    );
  }

  Future<void> _onPhotoAndOcrReady(
    ForgotPinPhotoAndOcrReady event,
    Emitter<ForgotPinPhotoState> emit,
  ) async {
    if (event.ocrIdCard.isEmpty) {
      emit(ForgotPinPhotoOcrEmpty());
      return;
    }

    emit(const ForgotPinPhotoSubmitting());
    try {
      final imageBytes = await File(event.imagePath).readAsBytes();
      final imageBase64 = base64Encode(imageBytes);

      final matched = await _authRepository.forgotPinVerifyPhoto(
        ocrIdCard: event.ocrIdCard,
        imageBase64: imageBase64,
      );

      emit(ForgotPinPhotoResult(matched));
    } on StateError {
      emit(
        ForgotPinPhotoFailure(
          'กรุณาเริ่มต้นใหม่อีกครั้ง',
          mustRestartFlow: true,
        ),
      );
    } on AppException catch (e) {
      emit(ForgotPinPhotoFailure(e.message));
    } catch (_) {
      emit(ForgotPinPhotoFailure('ขออภัย ไม่สามารถใช้งานได้ในขณะนี้'));
    }
  }
}

import 'dart:convert';
import 'dart:io';

import 'package:ameenx/core/error/auth_exceptions.dart';
import 'package:ameenx/features/verify_identity/domain/repositories/auth_repository.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

part 'id_card_photo_event.dart';
part 'id_card_photo_state.dart';

@injectable
class IdCardPhotoBloc extends Bloc<IdCardPhotoEvent, IdCardPhotoState> {
  final AuthRepository _authRepository;

  IdCardPhotoBloc(this._authRepository) : super(const IdCardPhotoIdle()) {
    on<PhotoAndOcrReady>(_onPhotoAndOcrReady);
    on<PhotoRetakeRequested>((event, emit) => emit(const IdCardPhotoIdle()));
  }

  Future<void> _onPhotoAndOcrReady(
    PhotoAndOcrReady event,
    Emitter<IdCardPhotoState> emit,
  ) async {
    // เช็คก่อนยิง API เลย ถ้า OCR อ่านไม่ออก รู้อยู่แล้วว่า mismatch แน่ๆ
    if (event.ocrIdCard.isEmpty) {
      emit(IdCardPhotoOcrEmpty());
      return;
    }

    emit(const IdCardPhotoSubmitting());
    try {
      final imageBytes = await File(event.imagePath).readAsBytes();
      final imageBase64 = base64Encode(imageBytes);

      final matched = await _authRepository.verifyIdCardPhoto(
        ocrIdCard: event.ocrIdCard,
        imageBase64: imageBase64,
      );

      emit(IdCardPhotoResult(ocrIdCard: event.ocrIdCard, matched: matched));
    } on StateError {
      emit(
        IdCardPhotoFailure('กรุณาเริ่มต้นใหม่อีกครั้ง', mustRestartFlow: true),
      );
    } on AppException catch (e) {
      emit(IdCardPhotoFailure(e.message));
    } catch (_) {
      emit(IdCardPhotoFailure('ขออภัย ไม่สามารถใช้งานได้ในขณะนี้'));
    }
  }
}

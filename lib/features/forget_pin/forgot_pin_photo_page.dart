import 'dart:developer' as developer;
import 'dart:io';
import 'dart:ui';

import 'package:ameenx/core/di/injection.dart';
import 'package:ameenx/core/helper/forgot_pin_flow_back_guard.dart';
import 'package:ameenx/core/helper/session_expired_helper.dart';
import 'package:ameenx/core/router/app_routes.dart';
import 'package:ameenx/features/forget_pin/bloc/forgot_pin_photo_bloc/forgot_pin_photo_bloc.dart';
import 'package:ameenx/widget/app_snackbar.dart';
import 'package:ameenx/widget/splash_loading_view.dart';
import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image/image.dart' as img;

class ForgotPinPhotoPage extends StatelessWidget {
  const ForgotPinPhotoPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<ForgotPinPhotoBloc>(),
      child: const _IdCardPhotoView(),
    );
  }
}

class _IdCardPhotoView extends StatefulWidget {
  const _IdCardPhotoView();

  @override
  State<_IdCardPhotoView> createState() => _IdCardPhotoViewState();
}

class _IdCardPhotoViewState extends State<_IdCardPhotoView>
    with SingleTickerProviderStateMixin {
  CameraController? _cameraController;
  late AnimationController _pulseAnimationController;
  final ValueNotifier<bool> _isFlashOn = ValueNotifier(false);
  final TextRecognizer _textRecognizer = TextRecognizer(
    script: TextRecognitionScript.latin,
  );

  bool _isInitialized = false;
  bool _isCapturing = false;
  bool _isDisposed = false;
  String _instruction = 'วางบัตรประชาชนให้อยู่ในกรอบ';

  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    _pulseAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
    _initializeCamera();
  }

  Future<void> _stopCamera() async {
    final controller = _cameraController;
    if (controller == null) return;

    // ตัดการอ้างอิงจาก UI ก่อนแล้วค่อย dispose เบื้องหลัง ป้องกัน CameraPreview build จาก controller ที่ปิดไปแล้ว
    _cameraController = null;
    if (mounted) setState(() => _isInitialized = false);

    try {
      await controller.dispose();
    } catch (_) {
      // ignore — เผื่อ controller อยู่ใน state แปลกๆ ตอนปิด ไม่ให้ crash
    }
  }

  Future<void> _initializeCamera() async {
    if (_isDisposed) return;
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) return;

      final backCamera = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );

      _cameraController = CameraController(
        backCamera,
        ResolutionPreset.high,
        enableAudio: false,
        imageFormatGroup: Platform.isAndroid
            ? ImageFormatGroup.jpeg
            : ImageFormatGroup.bgra8888,
      );
      await _cameraController!.initialize();

      if (mounted && !_isDisposed) setState(() => _isInitialized = true);
    } catch (e) {
      developer.log('เปิดกล้องไม่ได้: $e', name: 'IdCardPhotoPage');
    }
  }

  Future<void> _toggleFlash() async {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return;
    }
    final newMode = _cameraController!.value.flashMode == FlashMode.off
        ? FlashMode.torch
        : FlashMode.off;
    await _cameraController!.setFlashMode(newMode);
    _isFlashOn.value = newMode == FlashMode.torch;
  }

  Future<void> _captureAndProcess() async {
    if (_cameraController == null ||
        !_cameraController!.value.isInitialized ||
        _isCapturing) {
      return;
    }

    setState(() {
      _isCapturing = true;
      _instruction = 'กำลังถ่ายภาพ...';
    });

    try {
      final photo = await _cameraController!.takePicture();
      final croppedPath = await _cropImage(
        photo.path,
        topPx: 250,
        bottomPx: 400,
        leftPx: 30,
        rightPx: 30,
      );
      setState(() => _instruction = 'กำลังอ่านเลขบัตร...');

      final inputImage = InputImage.fromFilePath(croppedPath);
      final result = await _textRecognizer.processImage(inputImage);

      developer.log('OCR raw text:\n${result.text}', name: 'IdCardPhotoPage');
      final ocrIdCard = _extractIdCardNumber(result.text);
      developer.log(
        ocrIdCard.isEmpty
            ? 'OCR: อ่านเลขบัตรไม่ออก (ไม่เจอ pattern 1-4-5-2-1 หลัก)'
            : 'OCR: เจอเลขบัตร -> $ocrIdCard',
        name: 'IdCardPhotoPage',
      );

      if (!mounted) return;
      context.read<ForgotPinPhotoBloc>().add(
        ForgotPinPhotoAndOcrReady(imagePath: photo.path, ocrIdCard: ocrIdCard),
      );
    } catch (e) {
      developer.log('ถ่ายภาพ/OCR ล้มเหลว: $e', name: 'IdCardPhotoPage');
      if (mounted) {
        setState(() {
          _instruction = 'เกิดข้อผิดพลาด กรุณาลองใหม่อีกครั้ง';
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isCapturing = false;
          _instruction = 'วางบัตรประชาชนให้อยู่ในกรอบ';
        });
      }
    }
  }

  /// หาเลขบัตร 13 หลักจาก OCR text ตามโครงสร้าง 1-4-5-2-1 หลัก คั่นด้วย "-"/" "/ไม่มีเลยก็ได้
  String _extractIdCardNumber(String text) {
    final thaiIdPattern = RegExp(
      r'(\d)[\s-]{0,2}(\d{4})[\s-]{0,2}(\d{5})[\s-]{0,2}(\d{2})[\s-]{0,2}(\d)',
    );

    final match = thaiIdPattern.firstMatch(text);
    if (match != null) {
      // รวม 5 กลุ่มเข้าด้วยกันเป็นเลข 13 หลักเดียว (ตัด space/ขีดที่คั่นอยู่ทิ้ง)
      final combined = match.groups([1, 2, 3, 4, 5]).join();
      if (combined.length == 13) return combined;
    }

    // fallback: เผื่อ OCR อ่านเลขติดกันเป็นก้อนเดียวไม่มีตัวคั่นเลย (13 หลักรวด)
    final digitsOnly = text.replaceAll(RegExp(r'\D'), ' ');
    final groups = digitsOnly.split(' ').where((s) => s.isNotEmpty);
    for (final g in groups) {
      if (g.length >= 13) return g.substring(0, 13);
    }

    return '';
  }

  @override
  void dispose() {
    _isDisposed = true;
    // คงแนวตั้งไว้เหมือนเดิม — เดิมตรงนี้ปลดล็อกกลับเป็น 4 ทิศ ทำให้พอออกจาก
    // หน้ากล้องแล้วทั้งแอปหมุนแนวนอนได้
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    _pulseAnimationController.dispose();
    _cameraController?.dispose();
    _isFlashOn.dispose();
    _textRecognizer.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ForgetPinFlowBackGuard(
      onBeforeRestart: _stopCamera,
      child: Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          // ⚠️ ต้องเป็น BackButton (= maybePop) เหมือนหน้า step อื่น ห้ามใช้ Navigator.pop
          // เพราะ pop ตรงๆ จะข้าม ForgetPinFlowBackGuard: ไม่ถาม ไม่ปิดกล้อง และไม่ล้าง
          // token คั่น step -> เด้งกลับไปค้างอยู่หน้ากรอกเลขสมาชิกที่กดถัดไปไม่ได้แล้ว
          // เพราะ chain ถูกใช้ไปแล้ว (เคสเดียวกับที่ id_card_photo_page.dart เตือนไว้)
          leading: const BackButton(color: Colors.white),
          title: const Text(
            'ถ่ายรูปบัตรประชาชน',
            style: TextStyle(color: Colors.white),
          ),
          centerTitle: true,
          actions: [
            ValueListenableBuilder<bool>(
              valueListenable: _isFlashOn,
              builder: (context, isFlashOn, _) => IconButton(
                icon: Icon(
                  isFlashOn ? Icons.flash_on : Icons.flash_off,
                  color: Colors.white,
                ),
                onPressed: _toggleFlash,
              ),
            ),
          ],
        ),
        body: BlocConsumer<ForgotPinPhotoBloc, ForgotPinPhotoState>(
          // ในส่วน listener ของ ForgotPinPhotoPage (โครงกล้อง+OCR เหมือน IdCardPhotoPage เดิมทุกอย่าง)
          listener: (context, state) {
            if (state is ForgotPinPhotoResult) {
              if (state.matched) {
                // ⚠️ เปลี่ยนจากเดิม (2026-08-28): เดิมข้าม OTP ไปหน้าตั้ง PIN เลย
                // ตอนนี้ต้องยืนยัน OTP ก่อน — provision_token ออกที่ step E เท่านั้น
                context.push(AppRoutes.forgotPinOtp);
              } else {
                showAppSnackBar(
                  context,
                  message: 'เลขบัตรในรูปไม่ตรงกับที่กรอกไว้ กรุณาถ่ายใหม่',
                  type: AppSnackBarType.error,
                );
                context.read<ForgotPinPhotoBloc>().add(
                  const ForgotPinPhotoRetakeRequested(),
                );
              }
            } else if (state is ForgotPinPhotoOcrEmpty) {
              showAppSnackBar(
                context,
                message:
                    'ไม่สามารถอ่านเลขบัตรจากรูปได้ กรุณาถ่ายใหม่ให้ชัดเจนขึ้น',
                type: AppSnackBarType.error,
              );
            } else if (state is ForgotPinPhotoFailure) {
              if (state.mustRestartFlow) {
                showSessionExpiredDialog(context, state.message);
              } else {
                showAppSnackBar(
                  context,
                  message: state.message,
                  type: AppSnackBarType.error,
                );
              }
            }
          },
          builder: (context, state) {
            final isBusy = state is ForgotPinPhotoSubmitting || _isCapturing;
            return Stack(
              children: [
                if (_isInitialized &&
                    _cameraController != null &&
                    _cameraController!.value.isInitialized)
                  Positioned.fill(
                    child: FittedBox(
                      fit: BoxFit.cover,
                      child: SizedBox(
                        width:
                            _cameraController!.value.previewSize?.height ?? 1,
                        height:
                            _cameraController!.value.previewSize?.width ?? 1,
                        child: CameraPreview(_cameraController!),
                      ),
                    ),
                  )
                else
                  const Positioned.fill(
                    child: ColoredBox(
                      color: Color(0xFF1A1A1A),
                      child: Center(child: LoadingView()),
                    ),
                  ),

                const Positioned.fill(
                  child: CustomPaint(painter: _IdCardOverlayPainter()),
                ),

                Column(
                  children: [
                    const Spacer(flex: 5),
                    Container(
                      width: 350,
                      height: 220,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.8),
                          width: 3,
                        ),
                      ),
                    ),
                    const Spacer(flex: 2),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 18,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0x33FFFFFF),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Text(
                              isBusy ? 'กำลังประมวลผล...' : _instruction,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),
                    GestureDetector(
                      onTap: isBusy ? null : _captureAndProcess,
                      child: Container(
                        width: 76,
                        height: 76,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 4),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(4),
                          child: Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isBusy ? Colors.grey : Colors.white,
                            ),
                            child: isBusy
                                ? const Padding(
                                    padding: EdgeInsets.all(20),
                                    child: LoadingView(),
                                  )
                                : const Icon(
                                    Icons.camera_alt,
                                    size: 32,
                                    color: Colors.black,
                                  ),
                          ),
                        ),
                      ),
                    ),
                    const Spacer(flex: 2),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _IdCardOverlayPainter extends CustomPainter {
  const _IdCardOverlayPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.black.withValues(alpha: 0.7);
    final path = Path()..addRect(Rect.fromLTWH(0, 0, size.width, size.height));

    const cardWidth = 350.0;
    const cardHeight = 220.0;
    final left = (size.width - cardWidth) / 2;
    final top = (size.height - cardHeight) / 2.6;

    final holePath = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(left, top, cardWidth, cardHeight),
          const Radius.circular(16),
        ),
      );

    canvas.drawPath(
      Path.combine(PathOperation.difference, path, holePath),
      paint,
    );
  }

  @override
  bool shouldRepaint(_IdCardOverlayPainter oldDelegate) => false;
}

Future<String> _cropImage(
  String imagePath, {
  int topPx = 0,
  int bottomPx = 0,
  int leftPx = 0,
  int rightPx = 0,
}) async {
  final bytes = await File(imagePath).readAsBytes();
  return compute(
    _cropImageBytes,
    _CropParams(bytes, imagePath, topPx, bottomPx, leftPx, rightPx),
  );
}

class _CropParams {
  final Uint8List bytes;
  final String path;
  final int topPx;
  final int bottomPx;
  final int leftPx;
  final int rightPx;
  _CropParams(
    this.bytes,
    this.path,
    this.topPx,
    this.bottomPx,
    this.leftPx,
    this.rightPx,
  );
}

String _cropImageBytes(_CropParams params) {
  final original = img.decodeImage(params.bytes);
  if (original == null) return params.path;

  // กันเผื่อค่าที่กำหนดมาเกินขนาดรูปจริง
  final top = params.topPx.clamp(0, original.height);
  final bottom = params.bottomPx.clamp(0, original.height - top);
  final newHeight = original.height - top - bottom;

  final left = params.leftPx.clamp(0, original.width);
  final right = params.rightPx.clamp(0, original.width - left);
  final newWidth = original.width - left - right;

  if (newHeight <= 0 || newWidth <= 0) {
    return params.path; // ค่าที่ตั้งมากเกินไป ไม่ครอป
  }

  final cropped = img.copyCrop(
    original,
    x: left,
    y: top,
    width: newWidth,
    height: newHeight,
  );

  final croppedBytes = img.encodeJpg(cropped, quality: 90);
  File(params.path).writeAsBytesSync(croppedBytes);
  return params.path;
}

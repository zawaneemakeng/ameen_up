import 'dart:convert';
import 'dart:io';

import 'package:ameenx/widget/loading_overlay.dart';
import 'package:ameenx/core/di/injection.dart';
import 'package:ameenx/core/helper/session_expired_helper.dart';
import 'package:ameenx/core/router/app_routes.dart';
import 'package:ameenx/core/helper/identity_flow_back_guard.dart';
import 'package:ameenx/core/theme/app_colors.dart';
import 'package:ameenx/features/verify_identity/bloc/id_card_photo_bloc/id_card_photo_bloc.dart';
import 'package:ameenx/widget/app_action_sheet.dart';
import 'package:ameenx/widget/app_snackbar.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'dart:developer' as developer;
import 'dart:ui';

import 'package:camera/camera.dart';
import 'package:flutter/services.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image/image.dart' as img;

class IdCardPhotoPage extends StatelessWidget {
  const IdCardPhotoPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<IdCardPhotoBloc>(),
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

    // ตัดการอ้างอิงจาก UI ก่อน แล้วค่อย dispose เบื้องหลัง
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

      // ✅ ครอปตัดขอบบน-ล่างออกนิดนึง ก่อนเอาไปอ่าน OCR และส่งไปบันทึก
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
      context.read<IdCardPhotoBloc>().add(
        PhotoAndOcrReady(imagePath: photo.path, ocrIdCard: ocrIdCard),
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

  /// หาเลขบัตร 13 หลักจาก OCR — match ตามโครงสร้าง 1-4-5-2-1 แบบ flexible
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

  /// เลขบัตรที่ OCR อ่านได้ไม่ตรงกับที่กรอกไว้
  ///
  /// ใช้ bottom sheet ตัวกลาง showAppActionSheet ตัวเดียวกับหน้าอื่นทั้งแอป —
  /// ของเดิมประกอบ sheet เองในหน้านี้ แล้วหลุดจาก sheet ใบอื่นหลายจุด: มีขีดลาก
  /// หลอกๆ ทั้งที่ enableDrag: false, มุมโค้ง 10 (ใบอื่น 18), หัวข้อ 22 bold
  /// และใช้ Colors.red ดิบๆ ไม่ผ่าน AppColors
  ///
  /// เลขที่อ่านได้ส่งไปเป็น detail — ต้องให้ผู้ใช้เห็นว่าระบบอ่านเป็นอะไร
  /// ไม่ใช่บอกแค่ว่าไม่ตรง
  void _showResultBottomSheet(BuildContext context, IdCardPhotoResult state) {
    showAppActionSheet(
      context,
      icon: Icons.cancel_outlined,
      title: 'เลขบัตรไม่ตรงกัน',
      message: 'เลขบัตรในรูปไม่ตรงกับที่กรอกไว้\nกรุณาถ่ายใหม่ให้ชัดเจนขึ้น',
      detail: 'เลขที่อ่านได้: ${state.ocrIdCard}',
      confirmLabel: 'สแกนใหม่',
      isDanger: true,
      // ปิดเองไม่ได้ ต้องกดสแกนใหม่เท่านั้น ไม่งั้นค้างอยู่หน้ากล้องที่หยุดรอผล
      dismissible: false,
    ).then((_) {
      if (!context.mounted) return;
      context.read<IdCardPhotoBloc>().add(const PhotoRetakeRequested());
    });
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

  // ───────── DEBUG ONLY — ปิดไว้ ─────────
  // ปุ่ม "[DEBUG] ข้ามถ่ายรูป" + dialog ของมัน: พิมพ์เลขบัตรเองแล้วส่งรูปปลอม
  // 1x1 px แทนรูปจากกล้อง ใช้ทดสอบบน emulator ที่กล้องใช้ไม่ได้
  //
  // อยากใช้: เปิดคอมเมนต์บล็อกนี้ + บล็อกปุ่มใน build() (ค้นหา "DEBUG ONLY")
  // + import 3 ตัวบนสุดที่ mark ไว้ว่าใช้เฉพาะโค้ดชุดนี้
  //   /// DEBUG ONLY — พิมพ์เลขบัตรเองแล้วส่งรูปปลอม 1x1 px แทนรูปจากกล้อง
  Future<void> _showDebugSkipDialog(BuildContext context) async {
    final controller = TextEditingController();
    final bloc = context.read<IdCardPhotoBloc>();

    // bottom sheet ทรงเดียวกับ idle_timeout_guard / connection_error_dialog
    final idCard = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.35),
      elevation: 0,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            16,
            10,
            16,
            32 + MediaQuery.of(sheetContext).viewInsets.bottom,
          ),
          child: Material(
            color: Colors.white,
            elevation: 8,
            shadowColor: Colors.black.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(18),
            clipBehavior: Clip.antiAlias,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    '[DEBUG] ข้ามถ่ายรูป',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 18,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: controller,
                    keyboardType: TextInputType.number,
                    maxLength: 13,
                    decoration: const InputDecoration(
                      labelText: 'เลขบัตร 13 หลัก',
                      helperText:
                          'ต้องตรงกับเลขที่กรอกไว้ตอน step 1 เป๊ะๆ ถึงจะผ่าน',
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton(
                          style: FilledButton.styleFrom(
                            minimumSize: const Size(0, 52),
                            backgroundColor: AppColors.divider,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                          onPressed: () => Navigator.of(sheetContext).pop(),
                          child: const Text(
                            'ยกเลิก',
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton(
                          style: FilledButton.styleFrom(
                            minimumSize: const Size(0, 52),
                            backgroundColor: AppColors.primary.withValues(
                              alpha: 0.1,
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                          onPressed: () => Navigator.of(
                            sheetContext,
                          ).pop(controller.text.trim()),
                          child: const Text(
                            'ยืนยัน',
                            style: TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );

    if (idCard == null || idCard.length != 13) return;

    // สร้างไฟล์รูปปลอม (PNG 1x1) ใน temp dir ให้ bloc อ่านแล้ว base64 ส่งเหมือนรูปจริง
    const dummyPngBase64 =
        'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=';
    final tempFile = File(
      '${Directory.systemTemp.path}/dev_dummy_id_card_photo.png',
    );
    await tempFile.writeAsBytes(base64Decode(dummyPngBase64));

    bloc.add(PhotoAndOcrReady(imagePath: tempFile.path, ocrIdCard: idCard));
  }

  @override
  Widget build(BuildContext context) {
    return IdentityFlowBackGuard(
      onBeforeRestart: _stopCamera,
      child: Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          // ⚠️ ต้องเป็น BackButton (= maybePop) เหมือนหน้า step อื่น ห้ามใช้ Navigator.pop
          // เพราะ pop ตรงๆ จะข้าม IdentityFlowBackGuard: ไม่ถาม ไม่ปิดกล้อง
          // และไม่ล้าง token คั่น step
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
        body: BlocConsumer<IdCardPhotoBloc, IdCardPhotoState>(
          listener: (context, state) async {
            if (state is IdCardPhotoResult) {
              if (state.matched) {
                // ✅ ข้อมูลตรงกัน -> ไปหน้าถัดไปทันที ไม่ต้องกดยืนยัน
                await _stopCamera();
                if (context.mounted) {
                  context.push(AppRoutes.otpEntry);
                }
              } else {
                // ❌ ไม่ตรงกัน -> โชว์ bottom sheet ให้เลือกสแกนใหม่
                _showResultBottomSheet(context, state);
              }
            } else if (state is IdCardPhotoOcrEmpty) {
              showAppSnackBar(
                context,
                message:
                    'ไม่สามารถอ่านเลขบัตรจากรูปได้ กรุณาถ่ายใหม่ให้ชัดเจนขึ้น',
                type: AppSnackBarType.error,
              );
            } else if (state is IdCardPhotoFailure) {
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
            final isBusy = state is IdCardPhotoSubmitting || _isCapturing;
            return LoadingOverlay(
              isLoading: isBusy,
              child: Stack(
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
                        child: Center(
                          child: CircularProgressIndicator(color: Colors.white),
                        ),
                      ),
                    ),

                  const Positioned.fill(
                    child: CustomPaint(painter: _IdCardOverlayPainter()),
                  ),

                  Column(
                    children: [
                      const Spacer(flex: 5),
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
                              // ไม่มี spinner ในปุ่ม — ระหว่างอัปโหลด/OCR มี LoadingOverlay คลุมอยู่แล้ว
                              child: const Icon(
                                Icons.camera_alt,
                                size: 32,
                                color: Colors.black,
                              ),
                            ),
                          ),
                        ),
                      ),
                      // ───────── DEBUG ONLY — ปิดไว้ ─────────
                      // เปิดคอมเมนต์บล็อกนี้ + method _showDebugSkipDialog ด้านบน
                      // if (kDebugMode) ...[
                      //   const SizedBox(height: 12),
                      //   TextButton(
                      //     onPressed: isBusy
                      //         ? null
                      //         : () => _showDebugSkipDialog(context),
                      //     style: TextButton.styleFrom(
                      //       foregroundColor: Colors.orangeAccent,
                      //     ),
                      //     child: const Text('[DEBUG] ข้ามถ่ายรูป'),
                      //   ),
                      // ],
                      const Spacer(flex: 2),
                    ],
                  ),
                ],
              ),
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
    final top = (size.height - cardHeight) / 3.1;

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

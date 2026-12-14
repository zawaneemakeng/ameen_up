import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:ameenx/core/theme/app_colors.dart';
import 'package:ameenx/core/theme/app_text_styles.dart';
import 'package:ameenx/widget/app_snackbar.dart';
import 'package:ameenx/widget/menu_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:gal/gal.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:path_provider/path_provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';

/// หน้าแสดง QR เต็มหน้า — เนื้อหาจริงอยู่ใน [QrDetailView] ที่แยกออกมาเพื่อเอาไปฝังที่อื่นได้
class QrDetailPage extends StatelessWidget {
  final String title;
  final String subtitle;
  final String data;

  /// ชื่อเจ้าของบัญชี (member.fullName) — โชว์ใต้ QR
  final String holderName;

  const QrDetailPage({
    super.key,
    required this.title,
    required this.subtitle,
    required this.data,
    required this.holderName,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: const Text('QR Code ของฉัน'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            children: [
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    child: QrDetailView(
                      title: title,
                      subtitle: subtitle,
                      data: data,
                      holderName: holderName,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// เนื้อหา QR จริง — ไม่มี Scaffold/AppBar ของตัวเอง ผู้เรียกต้องจัด layout ห่อเอง
class QrDetailView extends StatefulWidget {
  final String title;
  final String subtitle;
  final String data;

  /// ชื่อเจ้าของบัญชี (member.fullName) — โชว์ใต้ QR
  final String holderName;

  const QrDetailView({
    super.key,
    required this.title,
    required this.subtitle,
    required this.data,
    required this.holderName,
  });

  @override
  State<QrDetailView> createState() => _QrDetailViewState();
}

class _QrDetailViewState extends State<QrDetailView> {
  final GlobalKey _captureKey = GlobalKey();

  Future<Uint8List?> _captureAsPng() async {
    try {
      final boundary =
          _captureKey.currentContext?.findRenderObject()
              as RenderRepaintBoundary?;
      if (boundary == null) return null;
      final image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      return byteData?.buffer.asUint8List();
    } catch (_) {
      return null;
    }
  }

  // ใช้ package gal แทน SaverGallery แบบเดียวกับ _saveToGallery ใน BookAccountPage
  Future<void> _onSave() async {
    try {
      final hasAccess = await Gal.hasAccess(toAlbum: true);
      if (!hasAccess) {
        await Gal.requestAccess(toAlbum: true);
      }

      final bytes = await _captureAsPng();
      if (bytes == null) return;

      await Gal.putImageBytes(
        bytes,
        name: 'qr_${DateTime.now().millisecondsSinceEpoch}',
        album: 'AmeenX',
      );

      if (mounted) {
        showAppSnackBar(
          context,
          message: 'บันทึก QR สำเร็จ',
          type: AppSnackBarType.success,
        );
      }
    } catch (e) {
      if (mounted) {
        showAppSnackBar(
          context,
          message: 'เกิดข้อผิดพลาดขณะบันทึกรูปภาพ',
          type: AppSnackBarType.error,
        );
      }
    }
  }

  Future<void> _onShare() async {
    try {
      final bytes = await _captureAsPng();
      if (bytes == null) return;

      final dir = await getTemporaryDirectory();
      final file = File(
        '${dir.path}/qr_${DateTime.now().millisecondsSinceEpoch}.png',
      );
      await file.writeAsBytes(bytes);

      await SharePlus.instance.share(ShareParams(files: [XFile(file.path)]));
    } catch (e) {
      if (mounted) {
        showAppSnackBar(
          context,
          message: 'เกิดข้อผิดพลาดขณะแชร์รูปภาพ',
          type: AppSnackBarType.error,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        RepaintBoundary(
          key: _captureKey,
          child: Container(
            padding: const EdgeInsets.all(28),
            decoration: const BoxDecoration(color: Colors.white),
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                color: Colors.white,
                // ไม่มี borderRadius/boxShadow เพื่อให้รูปที่ save/share ออกมาเป็นสี่เหลี่ยมตรงๆ
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    widget.title,
                    style: AppTextStyles.s18.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.subtitle,
                    style: AppTextStyles.s12.copyWith(
                      color: AppColors.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  QrImageView(
                    data: widget.data,
                    version: QrVersions.auto,
                    size: 240,
                    backgroundColor: Colors.white,
                  ),
                  const SizedBox(height: 16),
                  // ชื่อเจ้าของบัญชี ไม่ใช่ title ซ้ำกับหัวการ์ด — คนที่รับรูป QR ไปจะได้รู้ว่าเป็นของใคร
                  Text(
                    widget.holderName,
                    style: AppTextStyles.s14.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                      letterSpacing: 1.1,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 26),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            MenuButton(
              icon: HugeIcons.strokeRoundedDownload01,
              label: 'บันทึก',
              onTap: _onSave,
            ),
            MenuButton(
              icon: HugeIcons.strokeRoundedShare01,
              label: 'แชร์',
              onTap: _onShare,
            ),
          ],
        ),
      ],
    );
  }
}

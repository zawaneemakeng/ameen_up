import 'dart:convert';
import 'dart:typed_data';

import 'package:ameenx/core/theme/app_colors.dart';
import 'package:ameenx/core/utils/image_compressor.dart';
import 'package:ameenx/features/member/cubit/profile_photo_cubit/profile_photo_cubit.dart';
import 'package:ameenx/widget/app_snackbar.dart';
import 'package:ameenx/widget/splash_loading_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:image_picker/image_picker.dart';

class AvatarPicker extends StatelessWidget {
  const AvatarPicker({super.key});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _showPhotoSourceSheet(context),
      child: BlocBuilder<ProfilePhotoCubit, ProfilePhotoState>(
        builder: (context, state) {
          final photoBase64 = switch (state) {
            ProfilePhotoLoaded(:final photoBase64) => photoBase64,
            ProfilePhotoUploading(:final currentPhotoBase64) =>
              currentPhotoBase64,
            ProfilePhotoFailure(:final currentPhotoBase64) =>
              currentPhotoBase64,
            _ => null,
          };
          final isBusy =
              state is ProfilePhotoUploading || state is ProfilePhotoLoading;

          return SizedBox(
            width: 64,
            height: 64,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: photoBase64 == null
                        ? AppColors.primary.withValues(alpha: 0.08)
                        : null,
                    border: photoBase64 == null
                        ? Border.all(
                            color: AppColors.primary.withValues(alpha: 0.30),
                          )
                        : null,
                    image: photoBase64 == null
                        ? null
                        : DecorationImage(
                            image: MemoryImage(base64Decode(photoBase64)),
                            fit: BoxFit.cover,
                          ),
                  ),
                  child: photoBase64 == null
                      ? const Icon(
                          Icons.person_outline,
                          color: AppColors.primary,
                          size: 28,
                        )
                      : null,
                ),
                if (isBusy)
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.black.withValues(alpha: 0.35),
                      ),
                      child: const Center(
                        child: SizedBox(
                          width: 20,
                          height: 20,
                          child: LoadingView(),
                        ),
                      ),
                    ),
                  ),
                Positioned(
                  right: -2,
                  bottom: -2,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.primary,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: const Icon(
                      Icons.camera_alt_outlined,
                      size: 12,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

void _showPhotoSourceSheet(BuildContext context) {
  final cubit = context.read<ProfilePhotoCubit>();

  showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (sheetContext) {
      return SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('ถ่ายรูป'),
              onTap: () {
                Navigator.pop(sheetContext);
                _pickAndUpload(context, cubit, ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('เลือกจากคลังภาพ'),
              onTap: () {
                Navigator.pop(sheetContext);
                _pickAndUpload(context, cubit, ImageSource.gallery);
              },
            ),
            const Gap(8),
          ],
        ),
      );
    },
  );
}

/// เลือกรูป -> บีบอัด -> อัปโหลด (ไม่ block UI หลัก)
Future<void> _pickAndUpload(
  BuildContext context,
  ProfilePhotoCubit cubit,
  ImageSource source,
) async {
  final picker = ImagePicker();
  XFile? file;
  try {
    // picker ย่อขนาดภาพให้ตั้งแต่ต้นทาง (maxWidth/maxHeight/imageQuality)
    file = await picker.pickImage(
      source: source,
      maxWidth: 1600,
      maxHeight: 1600,
      imageQuality: 85,
    );
  } catch (_) {
    if (context.mounted) {
      showAppSnackBar(
        context,
        message: 'ไม่สามารถเปิดกล้อง/คลังภาพได้',
        type: AppSnackBarType.error,
      );
    }
    return;
  }

  if (file == null) return; // ผู้ใช้กดยกเลิก

  Uint8List compressed;
  try {
    compressed = await compressProfileImage(file.path);
  } catch (_) {
    if (context.mounted) {
      showAppSnackBar(
        context,
        message: 'ประมวลผลรูปภาพไม่สำเร็จ กรุณาลองใหม่อีกครั้ง',
        type: AppSnackBarType.error,
      );
    }
    return;
  }

  final success = await cubit.upload(base64Encode(compressed));
  if (!context.mounted) return;

  if (success) {
    showAppSnackBar(
      context,
      message: 'อัปเดตรูปโปรไฟล์แล้ว',
      type: AppSnackBarType.success,
    );
  } else {
    final state = cubit.state;
    final message = state is ProfilePhotoFailure
        ? state.message
        : 'อัปโหลดรูปไม่สำเร็จ กรุณาลองใหม่อีกครั้ง';
    showAppSnackBar(context, message: message, type: AppSnackBarType.error);
  }
}

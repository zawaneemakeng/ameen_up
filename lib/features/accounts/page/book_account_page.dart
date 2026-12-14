import 'dart:io';
import 'dart:ui';

import 'package:ameenx/core/theme/app_colors.dart';
import 'package:ameenx/core/theme/app_text_styles.dart';
import 'package:ameenx/core/utils/account_no_format.dart';
import 'package:ameenx/data/models/saving_account_models.dart';
import 'package:ameenx/widget/app_gradient.dart';
import 'package:ameenx/widget/app_snackbar.dart';
import 'package:ameenx/widget/menu_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:gal/gal.dart';
import 'package:gap/gap.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:share_plus/share_plus.dart';

class BookAccountPage extends StatelessWidget {
  final SavingAccountItem accountData;
  BookAccountPage({super.key, required this.accountData});

  final GlobalKey _captureKey = GlobalKey();

  Future<void> _saveToGallery(BuildContext context) async {
    try {
      final hasAccess = await Gal.hasAccess(toAlbum: true);
      if (!hasAccess) {
        await Gal.requestAccess(toAlbum: true);
      }

      final boundary =
          _captureKey.currentContext?.findRenderObject()
              as RenderRepaintBoundary?;
      if (boundary == null) return;

      final image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ImageByteFormat.png);
      if (byteData == null) return;

      final bytes = byteData.buffer.asUint8List();
      await Gal.putImageBytes(
        bytes,
        name: 'book_${accountData.accountNo}',
        album: 'AmeenX',
      );

      if (context.mounted) {
        showAppSnackBar(
          context,
          message: 'บันทึกรูปภาพสำเร็จ',
          type: AppSnackBarType.success,
        );
      }
    } catch (e) {
      if (context.mounted) {
        showAppSnackBar(
          context,
          message: 'เกิดข้อผิดพลาดขณะบันทึกรูปภาพ',
          type: AppSnackBarType.error,
        );
      }
    }
  }

  Future<void> _shareImage(BuildContext context) async {
    try {
      final boundary =
          _captureKey.currentContext?.findRenderObject()
              as RenderRepaintBoundary?;
      if (boundary == null) return;
      final image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ImageByteFormat.png);
      if (byteData == null) return;
      final bytes = byteData.buffer.asUint8List();
      final tempDir = await Directory.systemTemp.createTemp();
      final file = File('${tempDir.path}/book_${accountData.accountNo}.png');
      await file.writeAsBytes(bytes);
      await SharePlus.instance.share(ShareParams(files: [XFile(file.path)]));
    } catch (e) {
      if (context.mounted) {
        _showSnackBar(context, e.toString(), isError: true);
      }
    }
  }

  void _showSnackBar(
    BuildContext context,
    String message, {
    required bool isError,
  }) {
    showAppSnackBar(
      context,
      message: isError ? 'ผิดพลาด' : 'สําเร็จ',
      type: isError ? AppSnackBarType.error : AppSnackBarType.success,
    );
  }

  @override
  Widget build(BuildContext context) {
    // ⚠️ ตัด BlocProvider<BookImageBloc>/BlocBuilder ออก ใช้ accountData แสดงผลตรงๆ ได้เลย ไม่ต้องรอ fetch
    return Scaffold(
      appBar: AppBar(
        title: const Text('สมุดบัญชี'),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 24),
              child: Column(
                children: [
                  RepaintBoundary(
                    key: _captureKey,
                    child: Container(
                      width: double.infinity,
                      color: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 36,
                      ),
                      child: Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          // boxShadow: boxShadow(),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Stack(
                              children: [
                                ClipRRect(
                                  borderRadius: const BorderRadius.only(
                                    topLeft: Radius.circular(18),
                                    topRight: Radius.circular(18),
                                  ),
                                  child: Container(
                                    height:
                                        MediaQuery.of(context).size.height / 4,
                                    decoration: BoxDecoration(
                                      border: Border.all(
                                        color: Colors.white.withValues(
                                          alpha: 0.25,
                                        ),
                                      ),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Expanded(
                                          child: Container(
                                            width: double.infinity,
                                            decoration: BoxDecoration(
                                              borderRadius:
                                                  const BorderRadius.only(
                                                    topLeft: Radius.circular(
                                                      20,
                                                    ),
                                                    topRight: Radius.circular(
                                                      20,
                                                    ),
                                                  ),
                                              gradient: AppGradient.third,
                                            ),
                                            alignment: Alignment.bottomLeft,
                                            child: Column(
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Container(
                                                  width: double.infinity,
                                                  margin: const EdgeInsets.only(
                                                    left: 70,
                                                  ),
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        horizontal: 20,
                                                        vertical: 10,
                                                      ),
                                                  decoration: const BoxDecoration(
                                                    color: AppColors.background,
                                                    borderRadius:
                                                        BorderRadius.only(
                                                          bottomLeft:
                                                              Radius.circular(
                                                                50,
                                                              ),
                                                          topRight:
                                                              Radius.circular(
                                                                20,
                                                              ),
                                                        ),
                                                  ),
                                                  child: Align(
                                                    alignment:
                                                        Alignment.centerRight,
                                                    child: Text(
                                                      'สหกรณ์ออมทรัพย์ อัล-อะมีน จำกัด',
                                                      style: AppTextStyles.s14
                                                          .copyWith(
                                                            fontWeight:
                                                                FontWeight.w600,
                                                            color: AppColors
                                                                .textPrimary,
                                                          ),
                                                    ),
                                                  ),
                                                ),
                                                Padding(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        horizontal: 12,
                                                        vertical: 12,
                                                      ),
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    mainAxisAlignment:
                                                        MainAxisAlignment.end,
                                                    children: [
                                                      Text(
                                                        // ใช้ accTypeDesc ถ้ามี ไม่งั้น fallback เป็น accType ดิบ
                                                        'บัญชี${accountData.accTypeDesc ?? accountData.accType}',
                                                        style: AppTextStyles.s18
                                                            .copyWith(
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w600,
                                                              color: AppColors
                                                                  .white,
                                                            ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 2,
                              ),
                              child: Row(
                                children: List.generate(
                                  50,
                                  (index) => Expanded(
                                    child: Container(
                                      height: 1,
                                      margin: const EdgeInsets.symmetric(
                                        horizontal: 0.5,
                                      ),
                                      color: index.isEven
                                          ? AppColors.textSecondary.withValues(
                                              alpha: 0.5,
                                            )
                                          : Colors.transparent,
                                    ),
                                  ),
                                ),
                              ),
                            ),

                            Container(
                              padding: const EdgeInsets.only(top: 6),
                              decoration: BoxDecoration(
                                image: const DecorationImage(
                                  image: AssetImage('assets/image/book_bg.png'),
                                  repeat: ImageRepeat.repeat,
                                ),
                              ),
                              child: Column(
                                children: [
                                  _InfoRow(
                                    label: 'ชื่อบัญชี',
                                    subLabel: 'Account Name',
                                    value: accountData.accountName ?? '-',
                                  ),
                                  const Divider(
                                    height: 1,
                                    indent: 20,
                                    endIndent: 20,
                                  ),
                                  _InfoRow(
                                    label: 'เลขที่บัญชี',
                                    subLabel: 'Account No.',
                                    value: AccountNoFormat.format(
                                      accountData.accountNo,
                                    ),
                                  ),
                                  const Divider(
                                    height: 1,
                                    indent: 20,
                                    endIndent: 20,
                                  ),
                                  // ⚠️ ยัง mock (SavingAccountItem.branch) รอ backend ส่งสาขาจริงมา
                                  _InfoRow(
                                    label: 'สาขา',
                                    subLabel: 'Branch',
                                    value: accountData.branch,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Gap(50),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      MenuButton(
                        icon: HugeIcons.strokeRoundedDownload01,
                        label: 'บันทึก',
                        onTap: () => _saveToGallery(context),
                      ),
                      MenuButton(
                        icon: HugeIcons.strokeRoundedShare01,
                        label: 'แชร์',
                        onTap: () => _shareImage(context),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String subLabel;
  final String value;

  const _InfoRow({
    required this.label,
    required this.subLabel,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AppTextStyles.s14.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
                maxLines: 2,
                softWrap: true,
                overflow: TextOverflow.visible,
              ),
              const Gap(2),
              Text(
                subLabel,
                style: AppTextStyles.s12.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          Gap(10),
          Flexible(
            child: Text(
              value,
              style: AppTextStyles.s14.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w500,
              ),
              maxLines: 2,
              textAlign: TextAlign.end,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';

/// วัดตำแหน่งจริงของ NumericKeypad เพื่อดัน snackbar ให้ลอยเหนือ keypad — หน้าที่เรียกต้องผูก `key: keypadKey` ไว้กับ NumericKeypad ไม่งั้นคืน 0
double snackBarBottomMargin(BuildContext context, GlobalKey keypadKey) {
  final renderBox = keypadKey.currentContext?.findRenderObject() as RenderBox?;
  if (renderBox == null || !renderBox.attached) return 0;

  final keypadTopY = renderBox.localToGlobal(Offset.zero).dy;
  final screenHeight = MediaQuery.of(context).size.height;
  const gapAboveKeypad = -22.0;
  return (screenHeight - keypadTopY) + gapAboveKeypad;
}

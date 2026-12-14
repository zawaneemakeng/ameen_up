// lib/features/auth/presentation/widgets/numeric_keypad.dart
import 'package:ameenx/core/theme/app_colors.dart';
import 'package:ameenx/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class NumericKeypad extends StatelessWidget {
  final ValueChanged<String> onDigit;
  final VoidCallback onBackspace;
  final bool enabled;

  /// ไอคอนช่องซ้ายล่าง (ปกติว่างเปล่า) ใส่มาพร้อม [onBiometricTap] เพื่อโชว์ปุ่ม biometric
  final IconData? biometricIcon;
  final VoidCallback? onBiometricTap;

  const NumericKeypad({
    super.key,
    required this.onDigit,
    required this.onBackspace,
    this.enabled = true,
    this.biometricIcon,
    this.onBiometricTap,
  });

  static const _keys = [
    '1',
    '2',
    '3',
    '4',
    '5',
    '6',
    '7',
    '8',
    '9',
    '',
    '0',
    'back',
  ];

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 6,
      crossAxisSpacing: 6,
      childAspectRatio: 1.6,
      children: _keys.map((key) {
        if (key.isEmpty) {
          if (biometricIcon != null && onBiometricTap != null) {
            return _KeypadButton(
              enabled: enabled,
              onTap: onBiometricTap!,
              child: Icon(biometricIcon, size: 26, color: AppColors.primary),
            );
          }
          return const SizedBox.shrink();
        }
        if (key == 'back') {
          return _KeypadButton(
            enabled: enabled,
            onTap: onBackspace,
            child: const Icon(Icons.backspace_outlined),
          );
        }
        return _KeypadButton(
          enabled: enabled,
          onTap: () => onDigit(key),
          child: Text(
            key,
            style: AppTextStyles.s22.copyWith(fontWeight: FontWeight.w600),
          ),
        );
      }).toList(),
    );
  }
}

class _KeypadButton extends StatelessWidget {
  final Widget child;
  final VoidCallback onTap;
  final bool enabled;

  const _KeypadButton({
    required this.child,
    required this.onTap,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(50),
        onTap: enabled
            ? () {
                HapticFeedback.lightImpact();
                onTap();
              }
            : null,
        child: Center(child: child),
      ),
    );
  }
}

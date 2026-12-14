import 'package:flutter/material.dart';

class CustomButton extends StatelessWidget {
  final Widget title;
  final VoidCallback? nextPage;

  const CustomButton({super.key, required this.title, this.nextPage});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: FilledButton(
          onPressed: nextPage,
          style: FilledButton.styleFrom(
            disabledBackgroundColor: Colors.grey[200],
          ),
          child: title,
        ),
      ),
    );
  }
}

class CustomButtonNoSafeArea extends StatelessWidget {
  final String title;
  final VoidCallback nextPage;

  const CustomButtonNoSafeArea({
    super.key,
    required this.title,
    required this.nextPage,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: FilledButton(
        onPressed: nextPage,
        child: Text(
          title, // ใช้ title ที่รับมาเป็นข้อความในปุ่ม
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}

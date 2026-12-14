import 'package:flutter/material.dart';
import 'package:skeletonizer/skeletonizer.dart';

class NewsSkeleton extends StatelessWidget {
  const NewsSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Skeletonizer(
      enabled: true,
      effect: const ShimmerEffect(
        baseColor: Color(0xFFfcfcfc),
        highlightColor: Color(0xFFF8F8F8),
      ),
      child: Padding(
        padding: const EdgeInsets.only(left: 16, right: 16, top: 8),
        child: Bone(
          width: double.infinity,
          height: 120,
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import 'logo_loading_indicator.dart';

class LoadingOverlay extends StatelessWidget {
  const LoadingOverlay({
    super.key,
    required this.isLoading,
    required this.child,
    this.barrierColor = const Color(0xE6FFFFFF),
    this.indicatorSize = 72,
    this.logoAsset = 'assets/logo/logo_tran.png',
  });

  final bool isLoading;
  final Widget child;
  final Color barrierColor;
  final double indicatorSize;
  final String logoAsset;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        IgnorePointer(
          ignoring: !isLoading,
          child: AnimatedOpacity(
            opacity: isLoading ? 1 : 0,
            duration: const Duration(milliseconds: 200),
            child: Container(
              color: barrierColor,
              width: double.infinity,
              height: double.infinity,
              alignment: Alignment.center,
              child: DecoratedBox(
                decoration: BoxDecoration(shape: BoxShape.circle),
                child: LogoLoadingIndicator(
                  size: indicatorSize,
                  logoAsset: logoAsset,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

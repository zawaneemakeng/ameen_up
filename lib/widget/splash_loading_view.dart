import 'package:ameenx/widget/logo_loading_indicator.dart';
import 'package:flutter/material.dart';

class SplashLoadingView extends StatelessWidget {
  const SplashLoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: LogoLoadingIndicator(
          size: 72,
          logoAsset: 'assets/logo/logo_tran.png',
        ),
      ),
    );
  }
}

class LoadingView extends StatelessWidget {
  const LoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: LogoLoadingIndicator(
        size: 72,
        logoAsset: 'assets/logo/logo_tran.png',
      ),
    );
  }
}

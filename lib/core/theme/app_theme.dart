import 'package:ameenx/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppTheme {
  static ThemeData lightTheme() {
    final baseTextTheme = GoogleFonts.ibmPlexSansThaiLoopedTextTheme();
    return ThemeData(
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          textStyle: AppTextStyles.s16.copyWith(fontWeight: FontWeight.w500),
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.textOnPrimary,
          minimumSize: const Size.fromHeight(52),
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(10)),
          ),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStatePropertyAll(Colors.white),
        trackColor: WidgetStateProperty.resolveWith((states) {
          return states.contains(WidgetState.selected)
              ? AppColors.primary
              : Colors.grey.shade400;
        }),
        trackOutlineColor: WidgetStatePropertyAll(Colors.transparent),
      ),
      useMaterial3: true,
      textSelectionTheme: const TextSelectionThemeData(
        cursorColor: AppColors.border,
      ),
      tabBarTheme: TabBarThemeData(
        dividerColor: Colors.transparent,
        indicatorSize: TabBarIndicatorSize.tab,
        labelColor: AppColors.textPrimary,
        unselectedLabelColor: AppColors.textSecondary,

        labelStyle: GoogleFonts.ibmPlexSansThaiLooped(
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),

        unselectedLabelStyle: GoogleFonts.ibmPlexSansThaiLooped(
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),

        indicator: const UnderlineTabIndicator(
          borderSide: BorderSide(width: 2, color: AppColors.primary),
          insets: EdgeInsets.fromLTRB(28, 0, 28, 6),
        ),
      ),

      scaffoldBackgroundColor: AppColors.background,
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      splashColor: Colors.transparent,

      textTheme: baseTextTheme.copyWith(
        bodySmall: baseTextTheme.bodySmall?.copyWith(
          color: AppColors.textSecondary,
        ),
        bodyMedium: baseTextTheme.bodyMedium?.copyWith(
          color: AppColors.textPrimary,
        ),
        bodyLarge: baseTextTheme.bodyLarge?.copyWith(
          fontFamily: GoogleFonts.ibmPlexSansThaiLooped().fontFamily,
          color: AppColors.textField,
        ),
        titleMedium: baseTextTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
        titleLarge: baseTextTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.bold,
          color: AppColors.textPrimary,
        ),
      ),

      appBarTheme: AppBarTheme(
        systemOverlayStyle: SystemUiOverlayStyle.dark.copyWith(
          statusBarColor: Colors.transparent,
        ),
        centerTitle: true,
        scrolledUnderElevation: 0,
        backgroundColor: AppColors.background,
        elevation: 0,
        titleTextStyle: GoogleFonts.ibmPlexSansThaiLooped(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
        toolbarHeight: 60,
      ),
      inputDecorationTheme: InputDecorationTheme(
        labelStyle: GoogleFonts.ibmPlexSansThaiLooped(
          color: AppColors.textSecondary,
          fontSize: AppTextStyles.s18.fontSize,
        ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderSide: BorderSide(color: AppColors.border),
          borderRadius: BorderRadius.circular(16),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(color: AppColors.border),
          borderRadius: BorderRadius.circular(16),
        ),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(color: AppColors.border),
          borderRadius: BorderRadius.circular(16),
        ),
        errorBorder: OutlineInputBorder(
          borderSide: BorderSide(color: AppColors.error, width: 0.5),
          borderRadius: BorderRadius.circular(16),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderSide: BorderSide(color: AppColors.error, width: 0.5),
          borderRadius: BorderRadius.circular(16),
        ),
        hintStyle: GoogleFonts.ibmPlexSansThaiLooped(
          color: AppColors.textSecondary,
        ),
        errorStyle: GoogleFonts.ibmPlexSansThaiLooped(color: AppColors.error),
      ),
    );
  }
}

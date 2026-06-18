import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../helpers/font_weight_helper.dart';
import 'app_colors.dart';

class InterTextStyle extends TextStyle {
  const InterTextStyle({
    super.fontSize,
    super.fontWeight,
    super.fontStyle,
    super.color,
    super.letterSpacing,
    super.height,
    super.decoration,
  }) : super(fontFamily: 'Inter');
}

class AppTextStyles {
  const AppTextStyles._();

  static const String fontFamily = 'Inter';

  // ==========================================
  // Modern Reusable Typography System (Semantic) - Scaled up by +2sp
  // ==========================================

  // Display Styles (e.g. hero stats, dashboard totals)
  static TextStyle displayLarge(Color color) => TextStyle(
        fontFamily: fontFamily,
        fontSize: 34.sp,
        fontWeight: FontWeightHelper.bold,
        color: color,
      );

  static TextStyle displayMedium(Color color) => TextStyle(
        fontFamily: fontFamily,
        fontSize: 30.sp,
        fontWeight: FontWeightHelper.bold,
        color: color,
      );

  static TextStyle displaySmall(Color color) => TextStyle(
        fontFamily: fontFamily,
        fontSize: 26.sp,
        fontWeight: FontWeightHelper.bold,
        color: color,
      );

  // Headline Styles (e.g. page headers)
  static TextStyle headlineLarge(Color color) => TextStyle(
        fontFamily: fontFamily,
        fontSize: 24.sp,
        fontWeight: FontWeightHelper.bold,
        color: color,
      );

  static TextStyle headlineMedium(Color color) => TextStyle(
        fontFamily: fontFamily,
        fontSize: 22.sp,
        fontWeight: FontWeightHelper.bold,
        color: color,
      );

  static TextStyle headlineSmall(Color color) => TextStyle(
        fontFamily: fontFamily,
        fontSize: 20.sp,
        fontWeight: FontWeightHelper.bold,
        color: color,
      );

  // Title Styles (e.g. widget titles, card headers)
  static TextStyle titleLarge(Color color) => TextStyle(
        fontFamily: fontFamily,
        fontSize: 18.sp,
        fontWeight: FontWeightHelper.bold,
        color: color,
      );

  static TextStyle titleMedium(Color color) => TextStyle(
        fontFamily: fontFamily,
        fontSize: 17.sp,
        fontWeight: FontWeightHelper.bold,
        color: color,
      );

  static TextStyle titleSmall(Color color) => TextStyle(
        fontFamily: fontFamily,
        fontSize: 16.sp,
        fontWeight: FontWeightHelper.semiBold,
        color: color,
      );

  // Body Styles (e.g. details, text items)
  static TextStyle bodyLarge(Color color) => TextStyle(
        fontFamily: fontFamily,
        fontSize: 18.sp,
        fontWeight: FontWeightHelper.regular,
        color: color,
      );

  static TextStyle bodyMedium(Color color) => TextStyle(
        fontFamily: fontFamily,
        fontSize: 15.sp,
        fontWeight: FontWeightHelper.regular,
        color: color,
      );

  static TextStyle bodySmall(Color color) => TextStyle(
        fontFamily: fontFamily,
        fontSize: 14.sp,
        fontWeight: FontWeightHelper.regular,
        color: color,
      );

  // Label & Caption Styles (e.g. small detail counters, form input labels)
  static TextStyle labelLarge(Color color) => TextStyle(
        fontFamily: fontFamily,
        fontSize: 15.sp,
        fontWeight: FontWeightHelper.bold,
        color: color,
      );

  static TextStyle labelMedium(Color color) => TextStyle(
        fontFamily: fontFamily,
        fontSize: 13.sp,
        fontWeight: FontWeightHelper.bold,
        color: color,
      );

  static TextStyle labelSmall(Color color) => TextStyle(
        fontFamily: fontFamily,
        fontSize: 12.sp,
        fontWeight: FontWeightHelper.regular,
        color: color,
      );

  // Centralized TextTheme Builder for Dynamic Themes
  static TextTheme buildTextTheme(bool isDark) {
    final primaryColor = isDark ? AppColors.slate50 : AppColors.slate900;
    final secondaryColor = isDark ? AppColors.slate400 : AppColors.slate500;
    final mutedColor = isDark ? AppColors.slate500 : AppColors.slate400;

    return TextTheme(
      displayLarge: displayLarge(primaryColor),
      displayMedium: displayMedium(primaryColor),
      displaySmall: displaySmall(primaryColor),
      headlineLarge: headlineLarge(primaryColor),
      headlineMedium: headlineMedium(primaryColor),
      headlineSmall: headlineSmall(primaryColor),
      titleLarge: titleLarge(primaryColor),
      titleMedium: titleMedium(primaryColor),
      titleSmall: titleSmall(primaryColor),
      bodyLarge: bodyLarge(primaryColor),
      bodyMedium: bodyMedium(secondaryColor),
      bodySmall: bodySmall(mutedColor),
      labelLarge: labelLarge(primaryColor),
      labelMedium: labelMedium(secondaryColor),
      labelSmall: labelSmall(mutedColor),
    );
  }

  // ==========================================
  // Legacy Backward Compatibility TextStyles (Scaled up by +2sp)
  // ==========================================

  static TextStyle font16BlackBold = InterTextStyle(
    fontSize: 18.sp,
    color: AppColors.black,
    fontWeight: FontWeightHelper.bold,
  );
  static TextStyle font024BlackBold = InterTextStyle(
    fontSize: 26.sp,
    color: AppColors.black,
    fontWeight: FontWeightHelper.bold,
  );
  static TextStyle font16BlackRegular = InterTextStyle(
    fontSize: 18.sp,
    color: AppColors.black,
    fontWeight: FontWeightHelper.regular,
  );
  static TextStyle font20BlackRegular = InterTextStyle(
    fontSize: 22.sp,
    color: AppColors.black,
    fontWeight: FontWeightHelper.regular,
  );
  static TextStyle font25BlackRegular = InterTextStyle(
    fontSize: 27.sp,
    color: AppColors.black,
    fontWeight: FontWeightHelper.regular,
  );
  static TextStyle font14BlackRegular = InterTextStyle(
    fontSize: 16.sp,
    color: AppColors.black,
    fontWeight: FontWeightHelper.regular,
  );
  static TextStyle font16WhiteRegular = InterTextStyle(
    fontSize: 18.sp,
    color: AppColors.primary,
    fontWeight: FontWeightHelper.regular,
  );
  static TextStyle font16WhiteBold = InterTextStyle(
    fontSize: 18.sp,
    color: AppColors.primary,
    fontWeight: FontWeightHelper.bold,
  );
  static TextStyle font16GreyBold = InterTextStyle(
    fontSize: 18.sp,
    color: AppColors.grey,
    fontWeight: FontWeightHelper.bold,
  );
  static TextStyle font16GreyRegular = InterTextStyle(
    fontSize: 18.sp,
    color: AppColors.grey,
    fontWeight: FontWeightHelper.regular,
  );
  static TextStyle font14GreyRegular = InterTextStyle(
    fontSize: 16.sp,
    color: AppColors.grey,
    fontWeight: FontWeightHelper.regular,
  );
  static TextStyle font12GreyRegular = InterTextStyle(
    fontSize: 14.sp,
    color: AppColors.grey,
    fontWeight: FontWeightHelper.regular,
  );
}
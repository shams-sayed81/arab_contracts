import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'app_text_styles.dart';

class AppTheme {
  const AppTheme._();

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      primaryColor: AppColors.blue600,
      scaffoldBackgroundColor: AppColors.slate50,
      cardColor: Colors.white,
      dividerColor: AppColors.slate200,
      fontFamily: 'Inter',
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.slate50,
        elevation: 0,
        iconTheme: IconThemeData(color: AppColors.slate900),
        centerTitle: true,
      ),
      colorScheme: const ColorScheme.light(
        primary: AppColors.blue600,
        secondary: AppColors.blue700,
        surface: Colors.white,
        error: AppColors.error,
      ),
      textTheme: AppTextStyles.buildTextTheme(false),
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      primaryColor: AppColors.blue600,
      scaffoldBackgroundColor: AppColors.slate900,
      cardColor: AppColors.slate800,
      dividerColor: AppColors.slate700,
      fontFamily: 'Inter',
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.slate900,
        elevation: 0,
        iconTheme: IconThemeData(color: AppColors.slate50),
        centerTitle: true,
      ),
      colorScheme: const ColorScheme.dark(
        primary: AppColors.blue600,
        secondary: AppColors.blue100,
        surface: AppColors.slate800,
        error: AppColors.error,
      ),
      textTheme: AppTextStyles.buildTextTheme(true),
    );
  }
}

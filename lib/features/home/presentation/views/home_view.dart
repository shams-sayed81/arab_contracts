import 'package:arab_contracts/core/helpers/app_constants.dart';
import 'package:arab_contracts/core/helpers/shared_pref_helper.dart';
import 'package:arab_contracts/core/theme/app_colors.dart';
import 'package:arab_contracts/core/theme/app_text_styles.dart';
import 'package:arab_contracts/core/theme/theme_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeCubit = context.watch<ThemeCubit>();
    final isDark = themeCubit.isDark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Arab Contracts'),
        actions: [
          IconButton(
            icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
            onPressed: () => themeCubit.toggleTheme(),
          ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.slate800 : AppColors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: isDark
                          ? AppColors.pureBlack.withValues(alpha: 0.3)
                          : AppColors.pureGrey.withValues(alpha: 0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    const Icon(
                      Icons.check_circle_outline,
                      color: AppColors.success,
                      size: 64,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'مرحباً بك في العقود العربية',
                      style: AppTextStyles.headlineMedium(
                        isDark ? AppColors.slate50 : AppColors.slate900,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'تم الانتهاء من شاشات الترحيب بنجاح. سنقوم بتطوير لوحة التحكم في الخطوة القادمة.',
                      style: AppTextStyles.bodyMedium(
                        isDark ? AppColors.slate400 : AppColors.slate600,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 40),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.blue600,
                  foregroundColor: AppColors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 14,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () async {
                  await SharedPrefHelper.setData(
                    AppConstants.onboardingDone,
                    false,
                  );
                  if (context.mounted) {
                    context.go('/');
                  }
                },
                icon: const Icon(Icons.refresh),
                label: Text(
                  'إعادة ضبط شاشات الترحيب (للتجربة)',
                  style: AppTextStyles.labelLarge(AppColors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

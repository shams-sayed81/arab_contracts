import 'package:arab_contracts/core/theme/app_colors.dart';
import 'package:arab_contracts/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AuthCardWrapper extends StatelessWidget {
  final String title;
  final String subtitle;
  final String? headerSubtitle;
  final Widget child;

  const AuthCardWrapper({
    super.key,
    required this.title,
    required this.subtitle,
    this.headerSubtitle,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppColors.brandPurple,
                AppColors.brandIndigo,
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: SafeArea(
            bottom: false,
            child: LayoutBuilder(
              builder: (context, constraints) {
                // Responsive layout container
                final bool isWide = constraints.maxWidth > 500;
                return Center(
                  child: SizedBox(
                    width: isWide ? 460.w : double.infinity,
                    child: Column(
                      children: [
                        // Upper Branding Section
                        Padding(
                          padding: EdgeInsets.symmetric(vertical: 20.h),
                          child: Column(
                            children: [
                              Text(
                                'ArabContracts',
                                style: AppTextStyles.displayLarge(AppColors.white).copyWith(
                                  letterSpacing: 1.0,
                                ),
                              ),
                              if (headerSubtitle != null) ...[
                                SizedBox(height: 6.h),
                                Text(
                                  headerSubtitle!,
                                  style: AppTextStyles.labelMedium(AppColors.white.withValues(alpha: 0.7)),
                                ),
                              ],
                            ],
                          ),
                        ),
                        // Scrollable Bottom Sheet Card
                        Expanded(
                          child: Container(
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: isDark ? AppColors.slate900 : AppColors.white,
                              borderRadius: BorderRadius.only(
                                topLeft: Radius.circular(30.r),
                                topRight: Radius.circular(30.r),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.black.withValues(alpha: 0.26),
                                  blurRadius: 15,
                                  offset: const Offset(0, -5),
                                ),
                              ],
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.only(
                                topLeft: Radius.circular(30.r),
                                topRight: Radius.circular(30.r),
                              ),
                              child: SingleChildScrollView(
                                padding: EdgeInsets.only(
                                  left: 24.r,
                                  right: 24.r,
                                  top: 24.r,
                                  bottom: 24.r + MediaQuery.of(context).padding.bottom,
                                ),
                                physics: const BouncingScrollPhysics(),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Title & Emoji
                                    Text(
                                      title,
                                      style: AppTextStyles.headlineLarge(
                                        isDark ? AppColors.slate50 : AppColors.slate900,
                                      ).copyWith(fontSize: 22.sp),
                                    ),
                                    SizedBox(height: 6.h),
                                    // Subtitle
                                    Text(
                                      subtitle,
                                      style: AppTextStyles.bodyMedium(
                                        isDark ? AppColors.slate400 : AppColors.slate500,
                                      ).copyWith(fontSize: 13.sp),
                                    ),
                                    SizedBox(height: 24.h),
                                    child,
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

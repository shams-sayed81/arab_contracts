import 'package:arab_contracts/core/helpers/spacing.dart';
import 'package:arab_contracts/core/theme/app_colors.dart';
import 'package:arab_contracts/core/theme/app_text_styles.dart';
import 'package:arab_contracts/features/wizard/presentation/cubit/wizard_cubit.dart';
import 'package:arab_contracts/features/wizard/presentation/cubit/wizard_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class StepChooseCountry extends StatelessWidget {
  const StepChooseCountry({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final List<Map<String, String>> countries = [
      {'code': 'EG', 'name': 'مصر', 'currency': 'ج.م EGP', 'flag': '🇪🇬'},
      {'code': 'SA', 'name': 'المملكة العربية السعودية', 'currency': 'ر.س SAR', 'flag': '🇸🇦'},
      {'code': 'AE', 'name': 'الإمارات العربية المتحدة', 'currency': 'د.إ AED', 'flag': '🇦🇪'},
      {'code': 'KW', 'name': 'الكويت', 'currency': 'د.ك KWD', 'flag': '🇰🇼'},
      {'code': 'QA', 'name': 'قطر', 'currency': 'ر.ق QAR', 'flag': '🇶🇦'},
    ];

    return BlocBuilder<WizardCubit, WizardState>(
      builder: (context, state) {
        final cubit = context.read<WizardCubit>();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'اختر الدولة',
              style: AppTextStyles.headlineSmall(
                isDark ? AppColors.slate50 : AppColors.slate900,
              ),
            ),
            vGap(6),
            Text(
              'حدد الدولة التي سيتم تطبيق بنود العقد وقوانينها فيها',
              style: AppTextStyles.bodyMedium(
                isDark ? AppColors.slate400 : AppColors.slate600,
              ),
            ),
            vGap(24),
            Expanded(
              child: GridView.builder(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 14.w,
                  mainAxisSpacing: 14.h,
                  childAspectRatio: 1.15,
                ),
                itemCount: countries.length,
                itemBuilder: (context, index) {
                  final country = countries[index];
                  final isSelected = state.selectedCountry == country['code'];

                  return InkWell(
                    onTap: () => cubit.selectCountry(country['code']!),
                    borderRadius: BorderRadius.circular(16.r),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: EdgeInsets.all(16.r),
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.slate800 : AppColors.white,
                        borderRadius: BorderRadius.circular(16.r),
                        border: Border.all(
                          color: isSelected
                              ? AppColors.brandPurple
                              : (isDark ? AppColors.slate700 : AppColors.slate200),
                          width: isSelected ? 2.5 : 1,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: isSelected
                                ? AppColors.brandPurple.withValues(alpha: 0.15)
                                : AppColors.pureBlack.withValues(alpha: isDark ? 0.2 : 0.03),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Stack(
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                country['flag']!,
                                style: AppTextStyles.displayLarge(isDark ? AppColors.slate50 : AppColors.slate900),
                              ),
                              vGap(8),
                              Text(
                                country['name']!,
                                style: AppTextStyles.labelSmall(
                                  isDark ? AppColors.slate50 : AppColors.slate900,
                                ).copyWith(fontWeight: FontWeight.bold),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              vGap(2),
                              Text(
                                country['currency']!,
                                style: AppTextStyles.bodySmall(
                                  isDark ? AppColors.slate400 : AppColors.slate500,
                                ),
                              ),
                            ],
                          ),
                          if (isSelected)
                            const Positioned(
                              top: 0,
                              left: 0,
                              child: Icon(
                                Icons.check_circle,
                                color: AppColors.brandPurple,
                                size: 22,
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            
            // Bottom Button
            SizedBox(
              width: double.infinity,
              height: 54.h,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.brandPurple,
                  foregroundColor: AppColors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  elevation: 0,
                ),
                onPressed: state.selectedCountry.isEmpty ? null : () => cubit.nextStep(),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'المتابعة',
                      style: AppTextStyles.titleSmall(AppColors.white).copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    hGap(8),
                    const Icon(Icons.arrow_forward),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

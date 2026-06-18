import 'package:arab_contracts/core/helpers/spacing.dart';
import 'package:arab_contracts/core/theme/app_colors.dart';
import 'package:arab_contracts/core/theme/app_text_styles.dart';
import 'package:arab_contracts/features/wizard/presentation/cubit/wizard_cubit.dart';
import 'package:arab_contracts/features/wizard/presentation/cubit/wizard_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class StepChooseType extends StatelessWidget {
  const StepChooseType({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final List<Map<String, dynamic>> contractTypes = [
      {
        'id': 'rent',
        'title': 'عقد إيجار سكني',
        'desc': 'عقد إيجار للوحدات السكنية (شقق، فلل، منازل)',
        'icon': Icons.home_outlined,
        'color': AppColors.teal,
        'badge': 'تجريبي مجاني',
      },
      {
        'id': 'services',
        'title': 'عقد خدمات عام',
        'desc': 'عقد لتقديم خدمات عامة بين طرفين وتحديد الالتزامات والمدفوعات',
        'icon': Icons.work_outline,
        'color': AppColors.brown,
        'badge': 'تجريبي مجاني',
      },
    ];

    return BlocBuilder<WizardCubit, WizardState>(
      builder: (context, state) {
        final cubit = context.read<WizardCubit>();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'اختر نوع العقد',
              style: AppTextStyles.headlineSmall(
                isDark ? AppColors.slate50 : AppColors.slate900,
              ),
            ),
            vGap(6),
            Text(
              'اختر العقد المناسب لاحتياجك لبدء إدخال البيانات المطلوبة',
              style: AppTextStyles.bodyMedium(
                isDark ? AppColors.slate400 : AppColors.slate600,
              ),
            ),
            vGap(24),
            Expanded(
              child: ListView.separated(
                itemCount: contractTypes.length,
                separatorBuilder: (_, __) => vGap(16),
                itemBuilder: (context, index) {
                  final type = contractTypes[index];
                  final isSelected = state.selectedContractType == type['id'];

                  return InkWell(
                    onTap: () => cubit.selectContractType(type['id']!),
                    borderRadius: BorderRadius.circular(16.r),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: EdgeInsets.all(20.r),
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
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: EdgeInsets.all(12.r),
                            decoration: BoxDecoration(
                              color: (type['color'] as Color).withValues(alpha: 0.1),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              type['icon'] as IconData,
                              color: type['color'] as Color,
                              size: 28.r,
                            ),
                          ),
                          hGap(16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      type['title']!,
                                      style: AppTextStyles.titleMedium(
                                        isDark ? AppColors.slate50 : AppColors.slate900,
                                      ),
                                    ),
                                    Container(
                                      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                                      decoration: BoxDecoration(
                                        color: AppColors.success.withValues(alpha: 0.15),
                                        borderRadius: BorderRadius.circular(12.r),
                                      ),
                                      child: Text(
                                        type['badge']!,
                                        style: AppTextStyles.labelSmall(AppColors.success).copyWith(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                vGap(6),
                                Text(
                                  type['desc']!,
                                  style: AppTextStyles.bodyMedium(
                                    isDark ? AppColors.slate400 : AppColors.slate600,
                                  ).copyWith(height: 1.4),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            
            // Bottom Buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.brandPurple,
                      side: const BorderSide(color: AppColors.brandPurple, width: 1.2),
                      padding: EdgeInsets.symmetric(vertical: 14.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                    ),
                    onPressed: () => cubit.previousStep(),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.arrow_back),
                        hGap(8),
                        Text(
                          'السابق',
                          style: AppTextStyles.titleSmall(AppColors.brandPurple).copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                hGap(12),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.brandPurple,
                      foregroundColor: AppColors.white,
                      padding: EdgeInsets.symmetric(vertical: 14.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      elevation: 0,
                    ),
                    onPressed: state.selectedContractType.isEmpty ? null : () => cubit.nextStep(),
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
            ),
          ],
        );
      },
    );
  }
}

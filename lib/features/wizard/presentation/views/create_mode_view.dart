import 'package:arab_contracts/core/helpers/spacing.dart';
import 'package:arab_contracts/core/theme/app_colors.dart';
import 'package:arab_contracts/core/theme/app_text_styles.dart';
import 'package:arab_contracts/features/subscription/presentation/cubit/subscription_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

class CreateModeView extends StatelessWidget {
  const CreateModeView({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: isDark ? AppColors.slate900 : AppColors.slate50,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: Icon(Icons.arrow_back, color: isDark ? AppColors.white : AppColors.slate900),
            onPressed: () => context.pop(),
          ),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Header Title & Subtitle
                Text(
                  'إنشاء عقد جديد',
                  style: AppTextStyles.headlineLarge(isDark ? AppColors.white : AppColors.slate900),
                ),
                vGap(4),
                Text(
                  'اختر طريقة إنشاء العقد المناسبة لك',
                  style: AppTextStyles.bodyMedium(isDark ? AppColors.slate400 : AppColors.slate600),
                ),
                vGap(20),

                // 2. Double selection Cards Row
                Row(
                  children: [
                    // Professional Mode Card (Purple/Pink Gradient)
                    Expanded(
                      child: _buildCreationCard(
                        isDark: isDark,
                        title: 'الوضع الاحترافي',
                        subtitle: 'تحكم كامل في كل تفاصيل العقد. للمستخدمين المتقدمين والمحترفين.',
                        icon: Icons.settings,
                        gradient: const LinearGradient(
                          begin: Alignment.topRight,
                          end: Alignment.bottomLeft,
                          colors: [
                            AppColors.brandPurple,
                            AppColors.pink,
                          ],
                        ),
                        features: [
                          'سحب وإفلات البنود',
                          'مكتبة بنود شاملة',
                          'تحرير متقدم للمتغيرات',
                          'إعادة ترتيب البنود',
                        ],
                        buttonLabel: 'ابدأ بالوضع الاحترافي ←',
                        buttonColor: AppColors.brandPurple,
                        onTap: () {
                          final hasPlan = context.read<SubscriptionCubit>().state.hasProfessionalPlan;
                          if (hasPlan) {
                            context.push('/professional-editor');
                          } else {
                            context.push('/plan-selection');
                          }
                        },
                      ),
                    ),
                    hGap(12),
                    // Wizard Mode Card (Blue/Indigo Gradient)
                    Expanded(
                      child: _buildCreationCard(
                        isDark: isDark,
                        title: 'وضع المعالج',
                        subtitle: 'طريقة سهلة وسريعة لإنشاء عقدك في 4 خطوات بسيطة. مثالي للمبتدئين!',
                        icon: Icons.verified,
                        gradient: const LinearGradient(
                          begin: Alignment.topRight,
                          end: Alignment.bottomLeft,
                          colors: [
                            AppColors.brandIndigo,
                            AppColors.blue600,
                          ],
                        ),
                        features: [
                          'خطوات موجهة خطوة بخطوة',
                          'نماذج تلقائية ذكية',
                          'بنود إلزامية تلقائية',
                          'معاينة فورية',
                        ],
                        buttonLabel: 'ابدأ بالمعالج ←',
                        buttonColor: AppColors.blue600,
                        onTap: () {
                          context.push('/wizard');
                        },
                      ),
                    ),
                  ],
                ),
                vGap(30),

                // 3. Comparison Table Title
                Center(
                  child: Text(
                    'مقارنة الميزات',
                    style: AppTextStyles.titleMedium(isDark ? AppColors.white : AppColors.slate900).copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                vGap(12),

                // 4. Feature Comparison Table Container
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.slate800 : AppColors.white,
                    borderRadius: BorderRadius.circular(16.r),
                    border: Border.all(
                      color: isDark ? AppColors.slate700 : AppColors.slate200,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.03),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16.r),
                    child: Table(
                      columnWidths: const {
                        0: FlexColumnWidth(2.0), // Feature Name
                        1: FlexColumnWidth(1.5), // Wizard Mode
                        2: FlexColumnWidth(1.5), // Pro Mode
                      },
                      border: TableBorder(
                        horizontalInside: BorderSide(
                          color: isDark ? AppColors.slate700 : AppColors.slate100,
                          width: 1.0,
                        ),
                      ),
                      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
                      children: [
                        // Header Row
                        _buildTableHeaderRow(isDark),
                        // Ease of use
                        _buildTableDataRow(
                          isDark: isDark,
                          featureName: 'سهولة الاستخدام',
                          wizardWidget: _buildStars(5),
                          proWidget: _buildStars(3),
                        ),
                        // Speed
                        _buildTableDataRow(
                          isDark: isDark,
                          featureName: 'السرعة',
                          wizardWidget: _buildBolts(3),
                          proWidget: _buildBolts(2),
                        ),
                        // Control
                        _buildTableDataRow(
                          isDark: isDark,
                          featureName: 'التحكم في البنود',
                          wizardText: 'محدود',
                          proText: 'كامل',
                          proTextColor: AppColors.success,
                        ),
                        // Reordering
                        _buildTableDataRow(
                          isDark: isDark,
                          featureName: 'إعادة الترتيب',
                          wizardWidget: const Icon(Icons.close, color: AppColors.error, size: 18),
                          proWidget: const Icon(Icons.check, color: AppColors.success, size: 18),
                        ),
                        // Library
                        _buildTableDataRow(
                          isDark: isDark,
                          featureName: 'مكتبة البنود',
                          wizardText: 'تلقائي',
                          proText: 'متاح',
                          proTextColor: AppColors.brandPurple,
                        ),
                        // Suitable For
                        _buildTableDataRow(
                          isDark: isDark,
                          featureName: 'مناسب لـ',
                          wizardText: 'المبتدئين',
                          proText: 'المحترفين',
                          proTextColor: const Color(0xFF7C3AED),
                        ),
                      ],
                    ),
                  ),
                ),
                vGap(20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCreationCard({
    required bool isDark,
    required String title,
    required String subtitle,
    required IconData icon,
    required Gradient gradient,
    required List<String> features,
    required String buttonLabel,
    required Color buttonColor,
    required VoidCallback onTap,
  }) {
    return Container(
      height: 340.h,
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: buttonColor.withValues(alpha: 0.25),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Icon Badge on Top Right
          Positioned(
            top: 12.r,
            left: 12.r,
            child: Container(
              padding: EdgeInsets.all(6.r),
              decoration: BoxDecoration(
                color: AppColors.white.withValues(alpha: 0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: AppColors.white, size: 18.r),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(16.r),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                vGap(12),
                Text(
                  title,
                  style: AppTextStyles.titleMedium(AppColors.white).copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                vGap(6),
                SizedBox(
                  height: 48.h,
                  child: Text(
                    subtitle,
                    style: AppTextStyles.labelSmall(AppColors.white.withValues(alpha: 0.9)).copyWith(
                      height: 1.3,
                    ),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                vGap(10),
                // Features list
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: features.map((feat) {
                      return Padding(
                        padding: EdgeInsets.only(bottom: 6.h),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.check,
                              color: AppColors.white.withValues(alpha: 0.8),
                              size: 14.r,
                            ),
                            hGap(6),
                            Expanded(
                              child: Text(
                                feat,
                                style: AppTextStyles.labelSmall(AppColors.white.withValues(alpha: 0.9)),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
                vGap(8),
                // Action CTA Button
                SizedBox(
                  width: double.infinity,
                  height: 40.h,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.white,
                      foregroundColor: buttonColor,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                      padding: EdgeInsets.symmetric(horizontal: 4.w),
                    ),
                    onPressed: onTap,
                    child: Text(
                      buttonLabel,
                      style: AppTextStyles.labelMedium(buttonColor).copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  TableRow _buildTableHeaderRow(bool isDark) {
    return TableRow(
      decoration: BoxDecoration(
        color: isDark ? AppColors.slate900 : AppColors.slate50,
      ),
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
          child: Text(
            'الميزة',
            style: AppTextStyles.labelSmall(isDark ? AppColors.slate400 : AppColors.slate600).copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.symmetric(vertical: 12.h),
          child: Center(
            child: Text(
              'وضع المعالج',
              style: AppTextStyles.labelSmall(isDark ? AppColors.slate300 : AppColors.slate800).copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.symmetric(vertical: 12.h),
          child: Center(
            child: Text(
              'الوضع الاحترافي',
              style: AppTextStyles.labelSmall(isDark ? AppColors.slate300 : AppColors.slate800).copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ],
    );
  }

  TableRow _buildTableDataRow({
    required bool isDark,
    required String featureName,
    String? wizardText,
    String? proText,
    Color? proTextColor,
    Widget? wizardWidget,
    Widget? proWidget,
  }) {
    return TableRow(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
          child: Text(
            featureName,
            style: AppTextStyles.labelSmall(isDark ? AppColors.white : AppColors.slate800).copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.symmetric(vertical: 14.h),
          child: Center(
            child: wizardWidget ??
                Text(
                  wizardText ?? '',
                  style: AppTextStyles.labelSmall(isDark ? AppColors.slate400 : AppColors.slate500),
                ),
          ),
        ),
        Padding(
          padding: EdgeInsets.symmetric(vertical: 14.h),
          child: Center(
            child: proWidget ??
                Text(
                  proText ?? '',
                  style: AppTextStyles.labelSmall(proTextColor ?? (isDark ? AppColors.white : AppColors.slate800)).copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
          ),
        ),
      ],
    );
  }

  Widget _buildStars(int count) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(count, (index) {
        return const Icon(Icons.star, color: Colors.amber, size: 14);
      }),
    );
  }

  Widget _buildBolts(int count) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(count, (index) {
        return const Icon(Icons.flash_on, color: Colors.orange, size: 14);
      }),
    );
  }
}

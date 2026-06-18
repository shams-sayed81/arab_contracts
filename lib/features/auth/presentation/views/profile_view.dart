import 'package:arab_contracts/core/helpers/spacing.dart';
import 'package:arab_contracts/core/theme/app_colors.dart';
import 'package:arab_contracts/core/theme/app_text_styles.dart';
import 'package:arab_contracts/core/theme/theme_cubit.dart';
import 'package:arab_contracts/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

class ProfileView extends StatelessWidget {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final themeCubit = context.watch<ThemeCubit>();

    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, state) {
        final cubit = context.read<AuthCubit>();
        final status = cubit.kycStatus;
        final date = cubit.kycDate;
        final reason = cubit.rejectionReason;

        return Scaffold(
          appBar: AppBar(
            title: const Text('الملف الشخصي'),
            centerTitle: true,
            elevation: 0,
            backgroundColor: AppColors.transparent,
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.all(16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // 1. User Header Details Card
                  _buildUserHeaderCard(isDark),
                  vGap(20),

                  // 2. Identity Verification Status Section
                  _buildKycStatusSection(context, isDark, status, date, reason),
                  vGap(20),

                  // 3. Sandbox Testing Controls (Extremely useful for reviewing KYC flows)
                  _buildSandboxPanel(context, isDark, cubit),
                  vGap(20),

                  // 4. General Settings Options
                  _buildSettingsSection(context, isDark, themeCubit),
                  vGap(30),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildUserHeaderCard(bool isDark) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20.r),
      decoration: BoxDecoration(
        color: isDark ? AppColors.slate800 : AppColors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: isDark ? AppColors.slate700 : AppColors.slate100),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withValues(alpha: isDark ? 0.2 : 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 40.r,
            backgroundColor: AppColors.brandPurple.withValues(alpha: 0.1),
            child: Icon(Icons.person, color: AppColors.brandPurple, size: 44.r),
          ),
          vGap(12),
          Text(
            'shams sayed',
            style: AppTextStyles.titleSmall(isDark ? AppColors.white : AppColors.slate900).copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          vGap(4),
          Text(
            'sayedmahmoud36@gmail.com',
            style: AppTextStyles.labelSmall(isDark ? AppColors.slate400 : AppColors.slate500),
          ),
        ],
      ),
    );
  }

  Widget _buildKycStatusSection(
    BuildContext context,
    bool isDark,
    String status,
    String? date,
    String? reason,
  ) {
    Color badgeColor;
    Color badgeBg;
    String statusText;
    IconData badgeIcon;

    switch (status) {
      case 'Verified':
        badgeColor = AppColors.success;
        badgeBg = AppColors.success.withValues(alpha: 0.1);
        statusText = 'حساب موثق بالهوية الرسمية';
        badgeIcon = Icons.verified_user_outlined;
        break;
      case 'Pending':
        badgeColor = AppColors.warning;
        badgeBg = AppColors.warning.withValues(alpha: 0.1);
        statusText = 'قيد المراجعة والتدقيق';
        badgeIcon = Icons.pending_actions_outlined;
        break;
      case 'Rejected':
        badgeColor = AppColors.error;
        badgeBg = AppColors.error.withValues(alpha: 0.1);
        statusText = 'طلب توثيق الهوية مرفوض';
        badgeIcon = Icons.gpp_bad_outlined;
        break;
      default:
        badgeColor = AppColors.pureGrey;
        badgeBg = AppColors.pureGrey.withValues(alpha: 0.1);
        statusText = 'الهوية غير موثقة';
        badgeIcon = Icons.privacy_tip_outlined;
        break;
    }

    final showReSubmit = status == 'None' || status == 'Rejected';

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: isDark ? AppColors.slate800 : AppColors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: status == 'Verified'
              ? AppColors.success.withValues(alpha: 0.3)
              : (isDark ? AppColors.slate700 : AppColors.slate100),
          width: status == 'Verified' ? 1.5 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'التحقق من الهوية (KYC)',
                style: AppTextStyles.titleMedium(isDark ? AppColors.white : AppColors.slate900),
              ),
              // Badge indicator
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Row(
                  children: [
                    Icon(badgeIcon, color: badgeColor, size: 14.r),
                    hGap(6),
                    Text(
                      _getArabicStatusName(status),
                      style: AppTextStyles.labelSmall(badgeColor).copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          vGap(12),
          Divider(color: isDark ? AppColors.slate700 : AppColors.slate100),
          vGap(8),
          Text(
            statusText,
            style: AppTextStyles.bodySmall(isDark ? AppColors.slate200 : AppColors.slate800).copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          if (date != null) ...[
            vGap(6),
            Text(
              'تاريخ التقديم: $date',
              style: AppTextStyles.labelSmall(isDark ? AppColors.slate400 : AppColors.slate500),
            ),
          ],
          if (status == 'Rejected' && reason != null) ...[
            vGap(10),
            Container(
              padding: EdgeInsets.all(10.r),
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppColors.error.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(8.r),
                border: Border.all(color: AppColors.error.withValues(alpha: 0.2)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'سبب الرفض:',
                    style: AppTextStyles.labelSmall(AppColors.error).copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  vGap(4),
                  Text(
                    reason,
                    style: AppTextStyles.labelSmall(isDark ? AppColors.slate300 : AppColors.slate700).copyWith(
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (showReSubmit) ...[
            vGap(16),
            SizedBox(
              width: double.infinity,
              height: 44.h,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.brandPurple,
                  foregroundColor: AppColors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
                  elevation: 0,
                ),
                onPressed: () => context.push('/kyc'),
                icon: const Icon(Icons.shield_outlined, size: 16),
                label: Text(
                  status == 'Rejected' ? 'إعادة تقديم مستندات الهوية' : 'التحقق من الهوية الآن',
                  style: AppTextStyles.labelMedium(AppColors.white),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSandboxPanel(BuildContext context, bool isDark, AuthCubit cubit) {
    final primaryColor = AppColors.brandPurple;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: isDark ? AppColors.slate800 : AppColors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: primaryColor.withValues(alpha: 0.25), width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.science_outlined, color: AppColors.brandPurple),
              hGap(10),
              Text(
                'محاكاة حالات التحقق (Sandbox)',
                style: AppTextStyles.titleMedium(isDark ? AppColors.white : AppColors.slate900),
              ),
            ],
          ),
          vGap(6),
          Text(
            'استخدم الأزرار أدناه لتغيير حالة الهوية فورياً واختبار قيود العقد:',
            style: AppTextStyles.bodySmall(isDark ? AppColors.slate400 : AppColors.slate500),
          ),
          vGap(12),
          Wrap(
            spacing: 8.w,
            runSpacing: 8.h,
            children: [
              ActionChip(
                avatar: const Icon(Icons.verified, color: AppColors.success, size: 14),
                label: const Text('موثق (Verified)'),
                onPressed: () {
                  cubit.setKycStatusForTesting('Verified');
                  _showSnackbar(context, 'تم تغيير الحالة إلى: موثق');
                },
              ),
              ActionChip(
                avatar: const Icon(Icons.gpp_bad, color: AppColors.error, size: 14),
                label: const Text('مرفوض (Rejected)'),
                onPressed: () {
                  cubit.setKycStatusForTesting(
                    'Rejected',
                    reason: 'الصورة غير واضحة بالكامل / مستند الهوية منتهي الصلاحية.',
                  );
                  _showSnackbar(context, 'تم تغيير الحالة إلى: مرفوض');
                },
              ),
              ActionChip(
                avatar: const Icon(Icons.pending, color: AppColors.warning, size: 14),
                label: const Text('قيد المراجعة (Pending)'),
                onPressed: () {
                  cubit.setKycStatusForTesting('Pending');
                  _showSnackbar(context, 'تم تغيير الحالة إلى: قيد المراجعة');
                },
              ),
              ActionChip(
                avatar: const Icon(Icons.restart_alt, color: AppColors.pureGrey, size: 14),
                label: const Text('إعادة ضبط (None)'),
                onPressed: () {
                  cubit.setKycStatusForTesting('None');
                  _showSnackbar(context, 'تم إعادة ضبط حالة الهوية');
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsSection(BuildContext context, bool isDark, ThemeCubit themeCubit) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: isDark ? AppColors.slate800 : AppColors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: isDark ? AppColors.slate700 : AppColors.slate100),
      ),
      child: Column(
        children: [
          // Theme Toggle Tile
          ListTile(
            leading: Icon(
              isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
              color: isDark ? AppColors.white : AppColors.slate800,
            ),
            title: const Text('الوضع الداكن'),
            trailing: Switch(
              value: isDark,
              activeThumbColor: AppColors.brandPurple,
              onChanged: (_) => themeCubit.toggleTheme(),
            ),
          ),
          const Divider(height: 1),
          // Language Tile
          ListTile(
            leading: const Icon(Icons.language_outlined),
            title: const Text('لغة التطبيق'),
            trailing: Text(
              'العربية',
              style: AppTextStyles.labelSmall(AppColors.brandPurple).copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            onTap: () {},
          ),
          const Divider(height: 1),
          // Logout Tile
          ListTile(
            leading: const Icon(Icons.logout, color: AppColors.error),
            title: Text(
              'تسجيل الخروج',
              style: AppTextStyles.bodyMedium(AppColors.error).copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            onTap: () {
              context.read<AuthCubit>().setKycStatusForTesting('None'); // Reset for next login
              context.go('/login');
            },
          ),
        ],
      ),
    );
  }

  String _getArabicStatusName(String status) {
    switch (status) {
      case 'Verified':
        return 'موثق';
      case 'Pending':
        return 'قيد المراجعة';
      case 'Rejected':
        return 'مرفوض';
      default:
        return 'غير موثق';
    }
  }

  void _showSnackbar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: AppTextStyles.bodyMedium(AppColors.white),
          textAlign: TextAlign.right,
        ),
        duration: const Duration(seconds: 1),
      ),
    );
  }
}

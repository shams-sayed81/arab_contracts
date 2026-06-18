import 'package:arab_contracts/core/helpers/spacing.dart';
import 'package:arab_contracts/core/theme/app_colors.dart';
import 'package:arab_contracts/core/theme/app_text_styles.dart';
import 'package:arab_contracts/core/theme/theme_cubit.dart';
import 'package:arab_contracts/features/dashboard/presentation/cubit/dashboard_cubit.dart';
import 'package:arab_contracts/features/dashboard/presentation/cubit/contracts_cubit.dart';
import 'package:arab_contracts/features/subscription/presentation/cubit/subscription_cubit.dart';
import 'package:arab_contracts/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

class DashboardView extends StatelessWidget {
  const DashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => DashboardCubit()..loadDashboardData(),
      child: BlocBuilder<DashboardCubit, DashboardState>(
        builder: (context, state) {
          if (state is DashboardLoading || state is DashboardInitial) {
            return const Scaffold(
              body: Center(
                child: CircularProgressIndicator(color: AppColors.brandPurple),
              ),
            );
          } else if (state is DashboardSuccess) {
            return _buildDashboardBody(context, state);
          } else {
            return const Scaffold(
              body: Center(child: Text('حدث خطأ ما')),
            );
          }
        },
      ),
    );
  }

  Widget _buildDashboardBody(BuildContext context, DashboardSuccess state) {
    final themeCubit = context.watch<ThemeCubit>();
    final isDark = themeCubit.isDark;

    // Reactively watch ContractsCubit, SubscriptionCubit and AuthCubit
    final contractsState = context.watch<ContractsCubit>().state;
    final subState = context.watch<SubscriptionCubit>().state;
    final authCubit = context.watch<AuthCubit>();
    final kycStatus = authCubit.kycStatus;

    final total = contractsState.contracts.length;
    final completed = contractsState.contracts.where((c) => c.status == 'مكتمل').length;
    final drafts = contractsState.contracts.where((c) => c.status == 'مسودة').length;
    final remaining = subState.remainingContracts;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.transparent,
        elevation: 0,
        centerTitle: false,
        title: Row(
          children: [
            CircleAvatar(
              radius: 18.r,
              backgroundColor: AppColors.brandPurple.withValues(alpha: 0.1),
              child: Icon(Icons.person, color: AppColors.brandPurple, size: 20.r),
            ),
            hGap(10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'أهلاً بك 👋',
                  style: AppTextStyles.labelSmall(isDark ? AppColors.slate400 : AppColors.slate500),
                ),
                Text(
                  state.userName,
                  style: AppTextStyles.titleSmall(isDark ? AppColors.white : AppColors.slate900).copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          // Remaining contracts pill
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
            margin: EdgeInsets.symmetric(vertical: 10.h),
            decoration: BoxDecoration(
              color: isDark ? AppColors.slate800 : AppColors.blue50,
              borderRadius: BorderRadius.circular(20.r),
              border: Border.all(
                color: isDark ? AppColors.slate700 : AppColors.blue100,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.vpn_key_outlined,
                  size: 14.r,
                  color: AppColors.brandPurple,
                ),
                hGap(4),
                Text(
                  remaining == -1 ? 'العقود المتبقية: غير محدود' : 'العقود المتبقية: $remaining',
                  style: AppTextStyles.labelMedium(AppColors.brandPurple).copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          hGap(6),
          IconButton(
            icon: Icon(
              isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
              color: isDark ? AppColors.white : AppColors.slate800,
            ),
            onPressed: () => themeCubit.toggleTheme(),
          ),
          hGap(10),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.brandPurple,
          onRefresh: () async {
            context.read<DashboardCubit>().loadDashboardData();
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.all(16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Interactive Greeting Banner
                _buildGreetingBanner(isDark, state.userName),
                vGap(16),

                if (kycStatus != 'Verified') ...[
                  _buildKycWarningBanner(context, isDark, kycStatus, authCubit.rejectionReason),
                  vGap(16),
                ],

                // 2. Summary stats cards in responsive 3-column row
                _buildStatsGrid(isDark: isDark, total: total, completed: completed, drafts: drafts),
                vGap(24),

                // 3. Quick Actions Section
                Text(
                  'إجراءات سريعة',
                  style: AppTextStyles.headlineSmall(
                    isDark ? AppColors.slate50 : AppColors.slate900,
                  ),
                ),
                vGap(10),
                _buildQuickActions(context, isDark),
                vGap(24),

                // 4. Recent Contracts
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'العقود الأخيرة',
                      style: AppTextStyles.headlineSmall(
                        isDark ? AppColors.slate50 : AppColors.slate900,
                      ),
                    ),
                    TextButton(
                      onPressed: () => context.go('/home?tab=1'),
                      child: Text(
                        'عرض الكل ←',
                        style: AppTextStyles.bodyMedium(AppColors.brandPurple).copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                vGap(10),
                contractsState.contracts.isEmpty
                    ? _buildRecentContractsEmptyState(isDark)
                    : _buildRecentContractsList(context, contractsState.contracts, isDark),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGreetingBanner(bool isDark, String name) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20.r),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            AppColors.brandPurple, // Brand Purple
            AppColors.brandIndigo, // Indigo
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: AppColors.brandPurple.withValues(alpha: 0.3),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'مرحباً، $name! 👋',
                style: AppTextStyles.headlineSmall(AppColors.white),
              ),
            ],
          ),
          vGap(6),
          Text(
            'جاهز لإنشاء عقد احترافي اليوم؟',
            style: AppTextStyles.bodySmall(AppColors.white.withValues(alpha: 0.85)),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsGrid({
    required bool isDark,
    required int total,
    required int completed,
    required int drafts,
  }) {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            isDark: isDark,
            title: 'إجمالي العقود',
            value: total.toString(),
            icon: Icons.description_outlined,
            iconColor: AppColors.blue,
            iconBg: AppColors.blue.withValues(alpha: 0.1),
          ),
        ),
        hGap(10),
        Expanded(
          child: _buildStatCard(
            isDark: isDark,
            title: 'العقود المكتملة',
            value: completed.toString(),
            icon: Icons.check_circle_outline,
            iconColor: AppColors.success,
            iconBg: AppColors.success.withValues(alpha: 0.1),
          ),
        ),
        hGap(10),
        Expanded(
          child: _buildStatCard(
            isDark: isDark,
            title: 'مسودات',
            value: drafts.toString(),
            icon: Icons.edit_note_outlined,
            iconColor: AppColors.orange,
            iconBg: AppColors.orange.withValues(alpha: 0.1),
          ),
        ),
      ],
    );
  }

  Widget _buildRecentContractsList(BuildContext context, List<ContractModel> contracts, bool isDark) {
    final recent = contracts.take(3).toList();
    return Column(
      children: recent.map((contract) => _buildRecentContractCard(context, contract, isDark)).toList(),
    );
  }

  Widget _buildRecentContractCard(BuildContext context, ContractModel contract, bool isDark) {
    final isServices = contract.type == 'services';
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: isDark ? AppColors.slate800 : AppColors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: isDark ? AppColors.slate700 : AppColors.slate200,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(8.r),
            decoration: BoxDecoration(
              color: AppColors.brandPurple.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Icon(
              isServices ? Icons.work_outline : Icons.home_outlined,
              color: AppColors.brandPurple,
              size: 20.r,
            ),
          ),
          hGap(12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  contract.title,
                  style: AppTextStyles.titleSmall(isDark ? AppColors.white : AppColors.slate900),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                vGap(4),
                Text(
                  '${contract.date} • ${contract.country}',
                  style: AppTextStyles.labelSmall(isDark ? AppColors.slate400 : AppColors.slate500),
                ),
              ],
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.brandPurple,
              foregroundColor: AppColors.white,
              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8.r),
              ),
              elevation: 0,
            ),
            onPressed: () {
              context.push('/contract-details', extra: contract);
            },
            child: Text(
              'عرض',
              style: AppTextStyles.labelMedium(AppColors.white),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required bool isDark,
    required String title,
    required String value,
    required IconData icon,
    required Color iconColor,
    required Color iconBg,
  }) {
    return Container(
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: isDark ? AppColors.slate800 : AppColors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: isDark ? AppColors.slate700 : AppColors.slate100,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.pureBlack.withValues(alpha: isDark ? 0.2 : 0.04),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(6.r),
            decoration: BoxDecoration(
              color: iconBg,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: 20.r),
          ),
          vGap(12),
          Text(
            value,
            style: AppTextStyles.headlineMedium(isDark ? AppColors.white : AppColors.slate900),
          ),
          vGap(2),
          Text(
            title,
            style: AppTextStyles.labelSmall(isDark ? AppColors.slate400 : AppColors.slate500),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context, bool isDark) {
    final kycStatus = context.read<AuthCubit>().kycStatus;
    return Column(
      children: [
        _buildActionCard(
          isDark: isDark,
          title: 'إنشاء عقد جديد (معالج)',
          subtitle: 'خطوات بسيطة لإنشاء عقدك',
          icon: Icons.add,
          iconColor: AppColors.white,
          iconBg: AppColors.brandPurple,
          onTap: () {
            if (kycStatus != 'Verified') {
              _showKycRestrictedDialog(context, kycStatus);
            } else {
              context.push('/wizard');
            }
          },
        ),
        vGap(12),
        BlocBuilder<SubscriptionCubit, SubscriptionState>(
          builder: (context, subState) {
            return _buildActionCard(
              isDark: isDark,
              title: 'الوضع الاحترافي',
              subtitle: 'تحكم كامل في بنود العقد وتعديلها',
              icon: Icons.workspace_premium_rounded,
              iconColor: AppColors.brandPurple,
              iconBg: AppColors.brandPurple.withValues(alpha: 0.1),
              badge: subState.hasProfessionalPlan ? null : 'مميز ✦',
              onTap: () {
                if (kycStatus != 'Verified') {
                  _showKycRestrictedDialog(context, kycStatus);
                } else {
                  _navigateToProfessionalMode(context);
                }
              },
            );
          },
        ),
      ],
    );
  }

  void _navigateToProfessionalMode(BuildContext context) {
    final hasPlan = context.read<SubscriptionCubit>().state.hasProfessionalPlan;
    if (hasPlan) {
      context.push('/professional-editor');
    } else {
      context.push('/plan-selection');
    }
  }



  void _showKycRestrictedDialog(BuildContext context, String status) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    String statusLabel = 'غير موثق';
    if (status == 'Pending') statusLabel = 'قيد المراجعة';
    if (status == 'Rejected') statusLabel = 'مرفوض';

    showDialog(
      context: context,
      builder: (dialogContext) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            backgroundColor: isDark ? AppColors.slate800 : AppColors.white,
            title: const Text('توثيق الهوية مطلوب 🛡️'),
            content: Text(
              'عذراً! لا يمكنك إنشاء أو توقيع عقود جديدة إلا بعد إكمال التحقق من الهوية الوطنية وتفعيل الحساب.\n\nحالة حسابك الحالية: $statusLabel',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: Text(
                  'حسناً',
                  style: AppTextStyles.labelMedium(isDark ? AppColors.slate400 : AppColors.slate600),
                ),
              ),
              if (status == 'None' || status == 'Rejected')
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.brandPurple,
                    foregroundColor: AppColors.white,
                  ),
                  onPressed: () {
                    Navigator.pop(dialogContext);
                    context.push('/kyc');
                  },
                  child: const Text('إكمال التحقق الآن'),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildKycWarningBanner(BuildContext context, bool isDark, String status, String? reason) {
    Color cardColor;
    Color borderColor;
    Color textColor;
    Color buttonColor = AppColors.brandPurple;
    Color buttonTextColor = AppColors.white;
    String titleText;
    String descriptionText;
    IconData icon;
    String buttonText = 'تحقق الآن';
    bool showButton = status == 'None' || status == 'Rejected';

    switch (status) {
      case 'Pending':
        cardColor = isDark ? AppColors.pendingBgDark : AppColors.pendingBgLight;
        borderColor = isDark ? AppColors.pendingBorderDark.withValues(alpha: 0.4) : AppColors.pendingBorderLight;
        textColor = isDark ? AppColors.pendingTextDark : AppColors.pendingTextLight;
        titleText = 'جاري مراجعة وثائق الهوية ⏳';
        descriptionText = 'نقوم حالياً بمراجعة وثائق الهوية الخاصة بك. ستتمكن من استخدام كامل الميزات بمجرد تفعيل الحساب.';
        icon = Icons.pending_actions_outlined;
        break;
      case 'Rejected':
        cardColor = isDark ? AppColors.rejectedBgDark : AppColors.rejectedBgLight;
        borderColor = isDark ? AppColors.rejectedBorderDark.withValues(alpha: 0.4) : AppColors.rejectedBorderLight;
        textColor = isDark ? AppColors.rejectedTextDark : AppColors.rejectedTextLight;
        buttonColor = AppColors.brandRed;
        buttonTextColor = AppColors.white;
        titleText = 'تم رفض طلب التوثيق ❌';
        descriptionText = reason ?? 'يرجى مراجعة سبب الرفض وإعادة تقديم وثائق الهوية بشكل صحيح لتوثيق الحساب.';
        icon = Icons.gpp_bad_outlined;
        buttonText = 'إعادة التقديم';
        break;
      default: // 'None'
        cardColor = isDark ? AppColors.unverifiedBgDark : AppColors.unverifiedBgLight;
        borderColor = isDark ? AppColors.unverifiedBorderDark : AppColors.unverifiedBorderLight;
        textColor = isDark ? AppColors.unverifiedTextDark : AppColors.unverifiedTextLight;
        buttonColor = AppColors.brandPurple;
        buttonTextColor = AppColors.white;
        titleText = 'توثيق الهوية مطلوب 🛡️';
        descriptionText = 'يرجى إكمال توثيق الهوية الوطنية لتتمكن من إنشاء وتوقيع العقود قانونياً.';
        icon = Icons.shield_outlined;
        break;
    }

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: textColor, size: 24.r),
          hGap(12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titleText,
                  style: AppTextStyles.titleSmall(isDark ? AppColors.white : AppColors.slate900),
                ),
                vGap(4),
                Text(
                  descriptionText,
                  style: AppTextStyles.labelMedium(isDark ? AppColors.slate300 : AppColors.slate700).copyWith(height: 1.4),
                ),
                if (showButton) ...[
                  vGap(10),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: buttonColor,
                      foregroundColor: buttonTextColor,
                      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      elevation: 0,
                    ),
                    onPressed: () => context.push('/kyc'),
                    child: Text(
                      buttonText,
                      style: AppTextStyles.labelMedium(buttonTextColor),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionCard({
    required bool isDark,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color iconColor,
    required Color iconBg,
    required VoidCallback onTap,
    String? badge,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14.r),
      child: Container(
        padding: EdgeInsets.all(16.r),
        decoration: BoxDecoration(
          color: isDark ? AppColors.slate800 : AppColors.white,
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(
            color: isDark ? AppColors.slate700 : AppColors.slate100,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.pureBlack.withValues(alpha: isDark ? 0.2 : 0.04),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(10.r),
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Icon(icon, color: iconColor, size: 24.r),
            ),
            hGap(16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: AppTextStyles.titleSmall(
                            isDark ? AppColors.slate50 : AppColors.slate900,
                          ),
                        ),
                      ),
                      if (badge != null) ...[hGap(8), Container(
                        padding: EdgeInsets.symmetric(horizontal: 7.w, vertical: 2.h),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF7C3AED), Color(0xFFEC4899)],
                          ),
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                        child: Text(
                          badge,
                          style: AppTextStyles.labelSmall(AppColors.white).copyWith(fontSize: 9, fontWeight: FontWeight.bold),
                        ),
                      )],
                    ],
                  ),
                  vGap(4),
                  Text(
                    subtitle,
                    style: AppTextStyles.bodySmall(
                      isDark ? AppColors.slate400 : AppColors.slate500,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              size: 14.r,
              color: isDark ? AppColors.slate500 : AppColors.slate400,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentContractsEmptyState(bool isDark) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(vertical: 40.h),
      decoration: BoxDecoration(
        color: isDark ? AppColors.slate800 : AppColors.white,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(
          color: isDark ? AppColors.slate700 : AppColors.slate100,
        ),
      ),
      child: Column(
        children: [
          Icon(
            Icons.folder_open_outlined,
            size: 64.r,
            color: isDark ? AppColors.slate600 : AppColors.slate300,
          ),
          vGap(12),
          Text(
            'لا توجد عقود مؤخراً',
            style: AppTextStyles.titleSmall(
              isDark ? AppColors.slate400 : AppColors.slate600,
            ),
          ),
          vGap(4),
          Text(
            'ابدأ بإنشاء عقدك الأول الآن مجاناً.',
            style: AppTextStyles.bodySmall(
              isDark ? AppColors.slate500 : AppColors.slate400,
            ),
          ),
        ],
      ),
    );
  }
}

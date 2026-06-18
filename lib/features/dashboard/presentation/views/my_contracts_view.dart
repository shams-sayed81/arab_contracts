import 'package:arab_contracts/core/helpers/spacing.dart';
import 'package:arab_contracts/core/theme/app_colors.dart';
import 'package:arab_contracts/core/theme/app_text_styles.dart';
import 'package:arab_contracts/features/dashboard/presentation/cubit/contracts_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

class MyContractsView extends StatelessWidget {
  const MyContractsView({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return BlocBuilder<ContractsCubit, ContractsState>(
      builder: (context, state) {
        final cubit = context.read<ContractsCubit>();
        final contracts = state.searchQuery.isEmpty &&
                state.statusFilter == 'جميع الحالات' &&
                state.typeFilter == 'جميع الأنواع'
            ? state.contracts
            : state.filteredContracts;

        return Scaffold(
          appBar: AppBar(
            title: const Text('عقودي'),
            actions: [
              IconButton(
                icon: const Icon(Icons.add),
                onPressed: () => context.push('/wizard'),
              ),
            ],
          ),
          body: SafeArea(
            child: Column(
              children: [
                // Search and Filter Bar
                _buildSearchFilterBar(context, cubit, state, isDark),

                // Contracts List
                Expanded(
                  child: contracts.isEmpty
                      ? _buildEmptyState(context, isDark)
                      : ListView.separated(
                          padding: EdgeInsets.all(16.w),
                          physics: const BouncingScrollPhysics(),
                          itemCount: contracts.length,
                          separatorBuilder: (_, __) => vGap(16),
                          itemBuilder: (context, index) {
                            final contract = contracts[index];
                            return _buildContractCard(context, contract, isDark);
                          },
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSearchFilterBar(
    BuildContext context,
    ContractsCubit cubit,
    ContractsState state,
    bool isDark,
  ) {
    return Container(
      padding: EdgeInsets.all(12.r),
      color: isDark ? AppColors.slate900 : AppColors.white,
      child: Column(
        children: [
          // Search Input
          TextField(
            onChanged: (val) => cubit.setSearchQuery(val),
            decoration: InputDecoration(
              hintText: 'بحث باسم العقد أو رقم المرجع...',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: isDark ? AppColors.slate800 : AppColors.lightGrey,
              contentPadding: EdgeInsets.symmetric(vertical: 10.h),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10.r),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          vGap(10),

          // Filters Row
          Row(
            children: [
              // Status Filter
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: state.statusFilter,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: isDark ? AppColors.slate800 : AppColors.lightGrey,
                    contentPadding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8.r),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  dropdownColor: isDark ? AppColors.slate800 : AppColors.white,
                  items: const [
                    DropdownMenuItem(value: 'جميع الحالات', child: Text('جميع الحالات')),
                    DropdownMenuItem(value: 'مكتمل', child: Text('مكتمل')),
                    DropdownMenuItem(value: 'مسودة', child: Text('مسودة')),
                  ],
                  onChanged: (val) => cubit.setStatusFilter(val ?? 'جميع الحالات'),
                ),
              ),
              hGap(10),

              // Type Filter
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: state.typeFilter,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: isDark ? AppColors.slate800 : AppColors.lightGrey,
                    contentPadding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8.r),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  dropdownColor: isDark ? AppColors.slate800 : AppColors.white,
                  items: const [
                    DropdownMenuItem(value: 'جميع الأنواع', child: Text('جميع الأنواع')),
                    DropdownMenuItem(value: 'إيجار سكني', child: Text('إيجار سكني')),
                    DropdownMenuItem(value: 'عقد خدمات عام', child: Text('عقد خدمات عام')),
                  ],
                  onChanged: (val) => cubit.setTypeFilter(val ?? 'جميع الأنواع'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildContractCard(BuildContext context, ContractModel contract, bool isDark) {
    final isServices = contract.type == 'services';

    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: isDark ? AppColors.slate800 : AppColors.white,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(
          color: isDark ? AppColors.slate700 : AppColors.slate200,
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
          // Title & Status
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                contract.title,
                style: AppTextStyles.titleSmall(isDark ? AppColors.white : AppColors.slate900),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Text(
                  contract.status,
                  style: AppTextStyles.labelSmall(AppColors.success).copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          vGap(10),

          // Metadata row
          Wrap(
            spacing: 12.w,
            runSpacing: 6.h,
            children: [
              _buildMetaIconText(isDark, Icons.calendar_today_outlined, contract.date),
              _buildMetaIconText(isDark, Icons.tag_outlined, contract.referenceCode),
              _buildMetaIconText(isDark, Icons.public, contract.country),
              _buildMetaIconText(
                isDark,
                isServices ? Icons.work_outline : Icons.home_outlined,
                isServices ? 'عقد خدمات عام' : 'عقد إيجار سكني',
              ),
            ],
          ),
          vGap(16),

          // Action Buttons
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.brandPurple, // Premium Purple
                    foregroundColor: AppColors.white,
                    padding: EdgeInsets.symmetric(vertical: 12.h),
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
                    style: AppTextStyles.labelLarge(AppColors.white),
                  ),
                ),
              ),
              hGap(12),
              Expanded(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.success,
                    foregroundColor: AppColors.white,
                    padding: EdgeInsets.symmetric(vertical: 12.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    elevation: 0,
                  ),
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('تم تنزيل العقد PDF بنجاح وحفظه في جهازك', textAlign: TextAlign.right),
                        backgroundColor: AppColors.success,
                      ),
                    );
                  },
                  child: Text(
                    'تحميل PDF',
                    style: AppTextStyles.labelLarge(AppColors.white),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetaIconText(bool isDark, IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 12.r, color: isDark ? AppColors.slate400 : AppColors.slate500),
        hGap(4),
        Text(
          text,
          style: AppTextStyles.labelSmall(isDark ? AppColors.slate300 : AppColors.slate700),
        ),
      ],
    );
  }

  Widget _buildEmptyState(BuildContext context, bool isDark) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(24.r),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(20.r),
              decoration: BoxDecoration(
                color: isDark ? AppColors.slate800 : AppColors.slate50,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.folder_open,
                size: 64.r,
                color: isDark ? AppColors.slate600 : AppColors.slate300,
              ),
            ),
            vGap(16),
            Text(
              'لا توجد عقود حالياً',
              style: AppTextStyles.headlineMedium(isDark ? AppColors.white : AppColors.slate900),
            ),
            vGap(8),
            Text(
              'ابدأ بإنشاء عقدك الأول الآن باستخدام معالج إنشاء العقود.',
              style: AppTextStyles.bodyMedium(isDark ? AppColors.slate400 : AppColors.slate600),
              textAlign: TextAlign.center,
            ),
            vGap(20),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.brandPurple,
                foregroundColor: AppColors.white,
                padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
              ),
              onPressed: () => context.push('/wizard'),
              icon: const Icon(Icons.add),
              label: const Text('إنشاء عقد جديد'),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:arab_contracts/core/theme/app_colors.dart';
import 'package:arab_contracts/core/theme/app_text_styles.dart';
import 'package:arab_contracts/features/dashboard/presentation/views/dashboard_view.dart';
import 'package:arab_contracts/features/dashboard/presentation/views/my_contracts_view.dart';
import 'package:arab_contracts/features/subscription/presentation/views/prices_view.dart';
import 'package:arab_contracts/features/auth/presentation/views/profile_view.dart';
import 'package:arab_contracts/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

class HomeNavShell extends StatefulWidget {
  final int initialIndex;
  const HomeNavShell({super.key, this.initialIndex = 0});

  @override
  State<HomeNavShell> createState() => _HomeNavShellState();
}

class _HomeNavShellState extends State<HomeNavShell> {
  late int _currentIndex;

  final List<Widget> _pages = [
    const DashboardView(),
    const MyContractsView(),
    const PricesView(),
    const ProfileView(),
  ];

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  @override
  void didUpdateWidget(HomeNavShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialIndex != oldWidget.initialIndex) {
      _currentIndex = widget.initialIndex;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: IndexedStack(
          index: _currentIndex,
          children: _pages,
        ),
        bottomNavigationBar: BottomAppBar(
          shape: const CircularNotchedRectangle(),
          notchMargin: 8.0,
          color: isDark ? AppColors.slate900 : AppColors.white,
          elevation: 10,
          child: SizedBox(
            height: 60.h,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                // Right side navigation items (RTL)
                _buildNavItem(0, Icons.dashboard_outlined, Icons.dashboard, 'الرئيسية'),
                _buildNavItem(1, Icons.description_outlined, Icons.description, 'عقودي'),
                
                // Space for FAB
                SizedBox(width: 48.w),

                _buildNavItem(2, Icons.workspace_premium_outlined, Icons.workspace_premium, 'الأسعار'),
                _buildNavItem(3, Icons.person_outline, Icons.person, 'حسابي'),
              ],
            ),
          ),
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () {
            final authStatus = context.read<AuthCubit>().kycStatus;
            if (authStatus != 'Verified') {
              _showKycRestrictedDialog(context, authStatus);
            } else {
              context.push('/create-mode');
            }
          },
          backgroundColor: AppColors.brandPurple, // Premium Purple
          foregroundColor: AppColors.white,
          shape: const CircleBorder(),
          elevation: 4,
          child: Icon(Icons.add, size: 28.r),
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      ),
    );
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

  Widget _buildNavItem(int index, IconData outlineIcon, IconData filledIcon, String label) {
    final isSelected = _currentIndex == index;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final Color activeColor = AppColors.brandPurple;
    final Color inactiveColor = isDark ? AppColors.slate400 : AppColors.slate500;

    return GestureDetector(
      onTap: () {
        setState(() {
          _currentIndex = index;
        });
      },
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            isSelected ? filledIcon : outlineIcon,
            color: isSelected ? activeColor : inactiveColor,
            size: 24.r,
          ),
          SizedBox(height: 4.h),
          Text(
            label,
            style: AppTextStyles.labelSmall(isSelected ? activeColor : inactiveColor).copyWith(
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}



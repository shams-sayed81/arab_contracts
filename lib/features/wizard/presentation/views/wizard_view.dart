import 'package:arab_contracts/core/theme/app_colors.dart';
import 'package:arab_contracts/core/theme/app_text_styles.dart';
import 'package:arab_contracts/features/dashboard/presentation/cubit/contracts_cubit.dart';
import 'package:arab_contracts/features/subscription/presentation/cubit/subscription_cubit.dart';
import 'package:arab_contracts/features/wizard/presentation/cubit/wizard_cubit.dart';
import 'package:arab_contracts/features/wizard/presentation/cubit/wizard_state.dart';
import 'package:arab_contracts/features/wizard/presentation/widgets/step_choose_country.dart';
import 'package:arab_contracts/features/wizard/presentation/widgets/step_choose_type.dart';
import 'package:arab_contracts/features/wizard/presentation/widgets/step_fill_data.dart';
import 'package:arab_contracts/features/wizard/presentation/widgets/step_success_preview.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

class WizardView extends StatefulWidget {
  const WizardView({super.key});

  @override
  State<WizardView> createState() => _WizardViewState();
}

class _WizardViewState extends State<WizardView> {
  final PageController _pageController = PageController();

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _showCancelDialog(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showDialog(
      context: context,
      builder: (context) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            backgroundColor: isDark ? AppColors.slate800 : AppColors.white,
            title: const Text('إلغاء المعالج'),
            content: const Text('هل أنت متأكد من إلغاء معالج إنشاء العقد؟ سيتم فقدان جميع البيانات المدخلة.'),
            actions: [
              TextButton(
                onPressed: () => context.pop(),
                child: Text(
                  'تراجع',
                  style: AppTextStyles.labelMedium(isDark ? AppColors.slate400 : AppColors.slate600),
                ),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.error,
                  foregroundColor: AppColors.white,
                ),
                onPressed: () {
                  context.pop(); // Close dialog
                  context.go('/home'); // Go home
                },
                child: const Text('إلغاء ومسح'),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return BlocProvider(
      create: (context) => WizardCubit(
        contractsCubit: context.read<ContractsCubit>(),
        subscriptionCubit: context.read<SubscriptionCubit>(),
      ),
      child: BlocConsumer<WizardCubit, WizardState>(
        listener: (context, state) {
          // Sync PageView index with state step
          if (_pageController.hasClients && _pageController.page!.round() != state.step) {
            _pageController.animateToPage(
              state.step,
              duration: const Duration(milliseconds: 350),
              curve: Curves.easeInOut,
            );
          }
        },
        builder: (context, state) {
          return Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(
              appBar: AppBar(
                title: Text(
                  'إنشاء عقد جديد',
                  style: AppTextStyles.titleMedium(isDark ? AppColors.white : AppColors.slate900),
                ),
                leading: state.step < 3
                    ? IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => _showCancelDialog(context),
                      )
                    : null,
                automaticallyImplyLeading: false,
              ),
              body: SafeArea(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
                  child: Column(
                    children: [
                      // Linear Stepper Header (Only shown during form steps 0, 1, 2)
                      if (state.step < 3) ...[
                        _buildProgressStepper(state.step, isDark),
                        SizedBox(height: 20.h),
                      ],

                      // PageView content list
                      Expanded(
                        child: PageView(
                          controller: _pageController,
                          physics: const NeverScrollableScrollPhysics(), // Block swipe scroll
                          children: const [
                            StepChooseCountry(),
                            StepChooseType(),
                            StepFillData(),
                            StepSuccessPreview(),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildProgressStepper(int currentStep, bool isDark) {
    final activeColor = AppColors.brandPurple;
    final inactiveColor = isDark ? AppColors.slate700 : AppColors.slate200;

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'الخطوة ${currentStep + 1} من 4',
              style: AppTextStyles.labelSmall(activeColor).copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              _getStepLabel(currentStep),
              style: AppTextStyles.bodyMedium(isDark ? AppColors.slate400 : AppColors.slate600),
            ),
          ],
        ),
        SizedBox(height: 10.h),
        Row(
          children: List.generate(4, (index) {
            final isCompleted = index <= currentStep;
            return Expanded(
              child: Container(
                height: 4.h,
                margin: EdgeInsets.symmetric(horizontal: 2.w),
                decoration: BoxDecoration(
                  color: isCompleted ? activeColor : inactiveColor,
                  borderRadius: BorderRadius.circular(2.r),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }

  String _getStepLabel(int step) {
    switch (step) {
      case 0:
        return 'تحديد الدولة';
      case 1:
        return 'تحديد نوع العقد';
      case 2:
        return 'إدخال بيانات العقد';
      case 3:
        return 'معاينة ونجاح';
      default:
        return '';
    }
  }
}

import 'package:arab_contracts/core/helpers/spacing.dart';
import 'package:arab_contracts/core/theme/app_colors.dart';
import 'package:arab_contracts/core/theme/app_text_styles.dart';
import 'package:arab_contracts/core/widgets/custom_text_feild.dart';
import 'package:arab_contracts/features/subscription/presentation/cubit/subscription_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

class PaymentBottomSheet extends StatefulWidget {
  final String planId; // 'monthly' or 'pay_per_contract'
  final String price;
  final String planName;

  const PaymentBottomSheet({
    super.key,
    required this.planId,
    required this.price,
    required this.planName,
  });

  @override
  State<PaymentBottomSheet> createState() => _PaymentBottomSheetState();
}

class _PaymentBottomSheetState extends State<PaymentBottomSheet> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  void _processPayment(BuildContext context) {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    Future.delayed(const Duration(milliseconds: 1500), () {
      if (!context.mounted) return;

      final subCubit = context.read<SubscriptionCubit>();
      if (widget.planId == 'monthly') {
        subCubit.subscribeToMonthly();
      } else {
        subCubit.buyPayPerContract();
      }

      setState(() {
        _isLoading = false;
      });

      context.pop(); // Close bottom sheet

      if (!context.mounted) return;

      showDialog(
        context: context,
        builder: (dialogContext) {
          final isDark = Theme.of(dialogContext).brightness == Brightness.dark;
          final textColor = isDark ? AppColors.white : AppColors.slate900;
          final contentColor = isDark ? AppColors.slate300 : AppColors.slate700;
          return Directionality(
            textDirection: TextDirection.rtl,
            child: AlertDialog(
              backgroundColor: isDark ? AppColors.slate800 : AppColors.white,
              title: Text('تهانينا! 🎉', style: AppTextStyles.titleLarge(textColor)),
              content: Text(
                'تم تفعيل ${widget.planName} بنجاح. يمكنك الآن البدء في إنشاء وتصدير عقودك.',
                style: AppTextStyles.bodyMedium(contentColor),
              ),
              actions: [
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.brandPurple),
                  onPressed: () => dialogContext.pop(),
                  child: Text('بدء العمل', style: AppTextStyles.titleMedium(AppColors.white)),
                ),
              ],
            ),
          );
        },
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final labelColor = isDark ? AppColors.slate300 : AppColors.slate700;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        padding: EdgeInsets.only(
          left: 24.w,
          right: 24.w,
          top: 24.h,
          bottom: MediaQuery.of(context).viewInsets.bottom + 24.h,
        ),
        decoration: BoxDecoration(
          color: isDark ? AppColors.slate900 : AppColors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(24.r),
            topRight: Radius.circular(24.r),
          ),
        ),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'الدفع الإلكتروني 💳',
                      style: AppTextStyles.headlineLarge(isDark ? AppColors.white : AppColors.slate900),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => context.pop(),
                    ),
                  ],
                ),
                Text(
                  'تفاصيل الخطة: ${widget.planName} (${widget.price})',
                  style: AppTextStyles.bodyMedium(isDark ? AppColors.slate400 : AppColors.slate600),
                ),
                vGap(20),

                // Cardholder Name
                Text('اسم صاحب البطاقة', style: AppTextStyles.titleSmall(labelColor)),
                vGap(6),
                CustomTextFormField(
                  hintText: 'مثال: أحمد محمد',
                  textInputType: TextInputType.name,
                  validator: (value) => (value == null || value.isEmpty) ? 'يرجى إدخال اسم صاحب البطاقة' : null,
                ),
                vGap(16),

                // Card Number
                Text('رقم البطاقة', style: AppTextStyles.titleSmall(labelColor)),
                vGap(6),
                CustomTextFormField(
                  hintText: 'XXXX XXXX XXXX XXXX',
                  textInputType: TextInputType.number,
                  icon: Icons.credit_card_outlined,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(16),
                  ],
                  validator: (value) => (value == null || value.length < 16) ? 'رقم البطاقة غير صالح' : null,
                ),
                vGap(16),

                // Expiry & CVV Row
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('تاريخ الانتهاء', style: AppTextStyles.titleSmall(labelColor)),
                          vGap(6),
                          CustomTextFormField(
                            hintText: 'MM/YY',
                            textInputType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(4),
                            ],
                            validator: (value) => (value == null || value.length < 4) ? 'غير صالح' : null,
                          ),
                        ],
                      ),
                    ),
                    hGap(16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('رمز التحقق CVV', style: AppTextStyles.titleSmall(labelColor)),
                          vGap(6),
                          CustomTextFormField(
                            hintText: '123',
                            textInputType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(3),
                            ],
                            validator: (value) => (value == null || value.length < 3) ? 'غير صالح' : null,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                vGap(30),

                // Pay Button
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
                    onPressed: _isLoading ? null : () => _processPayment(context),
                    child: _isLoading
                        ? SizedBox(
                            height: 20.r,
                            width: 20.r,
                            child: const CircularProgressIndicator(color: AppColors.white, strokeWidth: 2),
                          )
                        : Text(
                            'تأكيد ودفع ${widget.price}',
                            style: AppTextStyles.titleMedium(AppColors.white),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

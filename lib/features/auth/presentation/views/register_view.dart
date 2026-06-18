import 'package:arab_contracts/core/theme/app_colors.dart';
import 'package:arab_contracts/core/theme/app_text_styles.dart';
import 'package:arab_contracts/core/widgets/custom_text_feild.dart';
import 'package:arab_contracts/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:arab_contracts/features/auth/presentation/widgets/auth_card_wrapper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

class RegisterView extends StatefulWidget {
  const RegisterView({super.key});

  @override
  State<RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends State<RegisterView> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final labelColor = isDark ? AppColors.slate300 : AppColors.slate700;

    return BlocConsumer<AuthCubit, AuthState>(
        listener: (context, state) {
          if (state is OtpSentState) {
            context.push('/verify', extra: state.destination);
          } else if (state is AuthError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  state.error,
                  style: AppTextStyles.bodyMedium(AppColors.white),
                  textAlign: TextAlign.right,
                ),
                backgroundColor: AppColors.error,
              ),
            );
          }
        },
        builder: (context, state) {
          final cubit = context.read<AuthCubit>();

          return AuthCardWrapper(
            title: 'إنشاء حساب جديد ✨',
            subtitle: 'انضم إلى آلاف المستخدمين اليوم',
            headerSubtitle: 'ابدأ رحلتك معنا',
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Full Name Field
                  Text(
                    'الاسم الكامل',
                    style: AppTextStyles.titleSmall(labelColor),
                  ),
                  SizedBox(height: 8.h),
                  CustomTextFormField(
                    controller: _nameController,
                    hintText: 'أحمد محمد',
                    textInputType: TextInputType.name,
                    icon: Icons.person_outline,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'يرجى إدخال الاسم الكامل';
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: 20.h),

                  // Email Field
                  Text(
                    'البريد الإلكتروني',
                    style: AppTextStyles.titleSmall(labelColor),
                  ),
                  SizedBox(height: 8.h),
                  CustomTextFormField(
                    controller: _emailController,
                    hintText: 'example@email.com',
                    textInputType: TextInputType.emailAddress,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'يرجى إدخال البريد الإلكتروني';
                      }
                      if (!value.contains('@')) {
                        return 'البريد الإلكتروني غير صالح';
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: 20.h),

                  // Password Field
                  Text(
                    'كلمة المرور',
                    style: AppTextStyles.titleSmall(labelColor),
                  ),
                  SizedBox(height: 8.h),
                  CustomTextFormField(
                    controller: _passwordController,
                    hintText: '••••••••',
                    textInputType: TextInputType.visiblePassword,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'يرجى إدخال كلمة المرور';
                      }
                      if (value.length < 8) {
                        return 'يجب أن تكون كلمة المرور 8 أحرف على الأقل';
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: 6.h),
                  Text(
                    'يجب أن تكون 8 أحرف على الأقل',
                    style: AppTextStyles.bodySmall(
                      isDark ? AppColors.slate500 : AppColors.slate400,
                    ),
                  ),
                  SizedBox(height: 20.h),

                  // Confirm Password Field
                  Text(
                    'تأكيد كلمة المرور',
                    style: AppTextStyles.titleSmall(labelColor),
                  ),
                  SizedBox(height: 8.h),
                  CustomTextFormField(
                    controller: _confirmPasswordController,
                    hintText: '••••••••',
                    textInputType: TextInputType.visiblePassword,
                    icon: Icons.check_circle_outline,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'يرجى تأكيد كلمة المرور';
                      }
                      if (value != _passwordController.text) {
                        return 'كلمة المرور وتأكيدها غير متطابقتين';
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: 16.h),

                  // Terms and Conditions checkbox
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Checkbox(
                        value: cubit.agreeToTerms,
                        activeColor: AppColors.blue600,
                        onChanged: (value) {
                          setState(() {
                            cubit.toggleAgreeToTerms(value);
                          });
                        },
                      ),
                      Expanded(
                        child: Text(
                          'أوافق على الشروط والأحكام و سياسة الخصوصية',
                          style: AppTextStyles.bodyMedium(
                            isDark ? AppColors.slate300 : AppColors.slate700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 24.h),

                  // Submit Button
                  SizedBox(
                    width: double.infinity,
                    height: 56.h,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isDark ? AppColors.white : AppColors.blue600,
                        foregroundColor: isDark ? AppColors.slate900 : AppColors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        elevation: 0,
                      ),
                      onPressed: state is AuthLoading
                          ? null
                          : () {
                              if (_formKey.currentState!.validate()) {
                                cubit.register(
                                  name: _nameController.text,
                                  email: _emailController.text,
                                  password: _passwordController.text,
                                  confirmPassword: _confirmPasswordController.text,
                                );
                              }
                            },
                      child: state is AuthLoading
                          ? SizedBox(
                              height: 20.r,
                              width: 20.r,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: isDark ? AppColors.slate900 : AppColors.white,
                              ),
                            )
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.flash_on),
                                SizedBox(width: 8.w),
                                Text(
                                  'إنشاء حساب',
                                  style: AppTextStyles.titleMedium(isDark ? AppColors.slate900 : AppColors.white),
                                ),
                              ],
                            ),
                    ),
                  ),
                  SizedBox(height: 24.h),

                  // Footer - Go to Login
                  Center(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'لديك حساب بالفعل؟ ',
                          style: AppTextStyles.bodyMedium(
                            isDark ? AppColors.slate400 : AppColors.slate600,
                          ),
                        ),
                        TextButton(
                          onPressed: () => context.pop(),
                          child: Text(
                            'تسجيل الدخول',
                            style: AppTextStyles.bodyMedium(AppColors.blue600).copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
  }
}

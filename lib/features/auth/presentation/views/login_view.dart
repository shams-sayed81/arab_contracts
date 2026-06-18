import 'package:arab_contracts/core/theme/app_colors.dart';
import 'package:arab_contracts/core/theme/app_text_styles.dart';
import 'package:arab_contracts/core/widgets/custom_text_feild.dart';
import 'package:arab_contracts/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:arab_contracts/features/auth/presentation/widgets/auth_card_wrapper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final labelColor = isDark ? AppColors.slate300 : AppColors.slate700;

    return BlocConsumer<AuthCubit, AuthState>(
        listener: (context, state) {
          if (state is AuthSuccess) {
            context.go('/home');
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
            title: 'مرحباً بعودتك! 👋',
            subtitle: 'سجل الدخول للوصول إلى عقودك',
            headerSubtitle: 'منصة العقود الذكية',
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Email Field
                  Text(
                    'البريد الإلكتروني',
                    style: AppTextStyles.titleSmall(labelColor),
                  ),
                  SizedBox(height: 8.h),
                  CustomTextFormField(
                    controller: _emailController,
                    hintText: 'sayedmahmoud36@gmail.com',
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
                      if (value.length < 6) {
                        return 'يجب أن تكون كلمة المرور 6 أحرف على الأقل';
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: 16.h),

                  // Remember me & Forgot Password Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Remember Me (RTL right-aligned)
                      Row(
                        children: [
                          Checkbox(
                            value: cubit.rememberMe,
                            activeColor: AppColors.blue600,
                            onChanged: (value) {
                              setState(() {
                                cubit.toggleRememberMe(value);
                              });
                            },
                          ),
                          Text(
                            'تذكرني',
                            style: AppTextStyles.bodyMedium(
                              isDark ? AppColors.slate300 : AppColors.slate700,
                            ),
                          ),
                        ],
                      ),
                      // Forgot Password (RTL left-aligned)
                      TextButton(
                        onPressed: () => context.push('/forgot-password'),
                        child: Text(
                          'نسيت كلمة المرور؟',
                          style: AppTextStyles.bodyMedium(AppColors.blue600).copyWith(
                            fontWeight: FontWeight.bold,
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
                                cubit.login(
                                  email: _emailController.text,
                                  password: _passwordController.text,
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
                                const Icon(Icons.login),
                                SizedBox(width: 8.w),
                                Text(
                                  'تسجيل الدخول',
                                  style: AppTextStyles.titleMedium(isDark ? AppColors.slate900 : AppColors.white),
                                ),
                              ],
                            ),
                    ),
                  ),
                  SizedBox(height: 24.h),

                  // Footer - Go to Register
                  Center(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'ليس لديك حساب؟ ',
                          style: AppTextStyles.bodyMedium(
                            isDark ? AppColors.slate400 : AppColors.slate600,
                          ),
                        ),
                        TextButton(
                          onPressed: () => context.push('/register'),
                          child: Text(
                            'إنشاء حساب جديد',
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

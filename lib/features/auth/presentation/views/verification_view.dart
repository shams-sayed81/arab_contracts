import 'dart:async';
import 'package:arab_contracts/core/theme/app_colors.dart';
import 'package:arab_contracts/core/theme/app_text_styles.dart';
import 'package:arab_contracts/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:arab_contracts/features/auth/presentation/widgets/auth_card_wrapper.dart';
import 'package:arab_contracts/features/auth/presentation/widgets/otp_input_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

class VerificationView extends StatefulWidget {
  final String destination;

  const VerificationView({super.key, required this.destination});

  @override
  State<VerificationView> createState() => _VerificationViewState();
}

class _VerificationViewState extends State<VerificationView> {
  String _otpCode = '';
  int _countdown = 59;
  Timer? _timer;
  bool _canResend = false;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    setState(() {
      _countdown = 59;
      _canResend = false;
    });
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_countdown > 0) {
        setState(() {
          _countdown--;
        });
      } else {
        setState(() {
          _canResend = true;
        });
        _timer?.cancel();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return BlocConsumer<AuthCubit, AuthState>(
        listener: (context, state) {
          if (state is OtpVerifiedState) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'تم التحقق من الحساب بنجاح! يرجى إكمال التحقق من الهوية.',
                  style: AppTextStyles.bodyMedium(AppColors.white),
                  textAlign: TextAlign.right,
                ),
                backgroundColor: AppColors.success,
              ),
            );
            context.go('/kyc');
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
            title: 'تحقق من حسابك 🛡️',
            subtitle: 'أدخل الرمز المكون من 4 أرقام المرسل إلى:\n${widget.destination}',
            headerSubtitle: 'منصة العقود الذكية',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(height: 10.h),
                // OTP boxes row
                OtpInputField(
                  onCompleted: (otp) {
                    setState(() {
                      _otpCode = otp;
                    });
                  },
                ),
                SizedBox(height: 30.h),

                // Resend section
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      _canResend ? 'لم يصلك الرمز؟ ' : 'إعادة إرسال الرمز خلال ',
                      style: AppTextStyles.bodyMedium(
                        isDark ? AppColors.slate400 : AppColors.slate600,
                      ),
                    ),
                    if (_canResend)
                      TextButton(
                        onPressed: () {
                          _startTimer();
                          cubit.sendPasswordReset(widget.destination);
                        },
                        child: Text(
                          'إعادة الإرسال',
                          style: AppTextStyles.bodyMedium(AppColors.blue600).copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      )
                    else
                      Text(
                        '$_countdown ثانية',
                        style: AppTextStyles.bodyMedium(AppColors.blue600).copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                  ],
                ),
                SizedBox(height: 30.h),

                // Confirm CTA Button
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
                    onPressed: state is AuthLoading || _otpCode.length < 4
                        ? null
                        : () {
                            cubit.verifyOtp(_otpCode);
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
                              const Icon(Icons.check_circle_outline),
                              SizedBox(width: 8.w),
                              Text(
                                'تأكيد الرمز',
                                style: AppTextStyles.titleMedium(isDark ? AppColors.slate900 : AppColors.white),
                              ),
                            ],
                          ),
                  ),
                ),
                SizedBox(height: 30.h),

                // Back to Login text
                TextButton(
                  onPressed: () => context.go('/login'),
                  child: Text(
                    'العودة لتسجيل الدخول',
                    style: AppTextStyles.bodyMedium(AppColors.blue600).copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      );
  }
}

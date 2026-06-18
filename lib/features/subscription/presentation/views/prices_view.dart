import 'package:arab_contracts/core/helpers/spacing.dart';
import 'package:arab_contracts/core/theme/app_colors.dart';
import 'package:arab_contracts/core/theme/app_text_styles.dart';
import 'package:arab_contracts/features/subscription/presentation/cubit/subscription_cubit.dart';
import 'package:arab_contracts/features/subscription/presentation/widgets/payment_bottom_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class PricesView extends StatefulWidget {
  const PricesView({super.key});

  @override
  State<PricesView> createState() => _PricesViewState();
}

class _PricesViewState extends State<PricesView> {
  final List<bool> _faqOpen = [false, false, false];

  void _openPaymentSheet(BuildContext context, String planId, String price, String planName) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.transparent,
      builder: (context) => PaymentBottomSheet(
        planId: planId,
        price: price,
        planName: planName,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('الأسعار والخطط'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                'خطط بسيطة وواضحة',
                style: AppTextStyles.headlineMedium(isDark ? AppColors.white : AppColors.slate900),
                textAlign: TextAlign.center,
              ),
              vGap(4),
              Text(
                'اختر الخطة المناسبة لك للبدء في إنشاء عقودك القانونية بكل سهولة',
                style: AppTextStyles.bodyMedium(
                  isDark ? AppColors.slate400 : AppColors.slate600,
                ),
                textAlign: TextAlign.center,
              ),
              vGap(24),

              // Horizontal Scroll for Plan Cards (optimized for mobile)
              BlocBuilder<SubscriptionCubit, SubscriptionState>(
                builder: (context, state) {
                  return SizedBox(
                    height: 380.h,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      children: [
                        // Card 1: Monthly
                        _buildPlanCard(
                          isDark: isDark,
                          title: 'الاشتراك الشهري',
                          price: '\$20.00',
                          unit: '/شهر',
                          subtitle: 'عقود غير محدودة طوال فترة الاشتراك',
                          features: [
                            'عقود غير محدودة',
                            'الوصول لجميع القوالب',
                            'تصدير فوري PDF',
                            'دعم فني أولوية 24/7',
                            'الوضع الاحترافي المتقدم',
                            'إلغاء الاشتراك في أي وقت',
                          ],
                          buttonText: 'اشترك الآن',
                          buttonColor: AppColors.brandPurple,
                          isPopular: true,
                          isCurrent: state.planName == 'monthly',
                          onPressed: () => _openPaymentSheet(context, 'monthly', '\$20.00/شهر', 'الاشتراك الشهري'),
                        ),
                        hGap(16),

                        // Card 2: Pay per Contract
                        _buildPlanCard(
                          isDark: isDark,
                          title: 'الدفع بالعقد',
                          price: '\$5.00',
                          unit: '/عقد',
                          subtitle: 'ادفع فقط عند تفعيل وإنشاء العقد',
                          features: [
                            '\$5 لكل عقد يتم تنشيطه',
                            'الوصول لجميع القوالب',
                            'تصدير فوري PDF',
                            'حفظ العقد في حسابك للأبد',
                            'دعم فني عبر البريد',
                          ],
                          buttonText: 'شراء عقد',
                          buttonColor: AppColors.slate900,
                          isCurrent: state.planName == 'pay_per_contract',
                          onPressed: () => _openPaymentSheet(context, 'pay_per_contract', '\$5.00/عقد', 'شراء عقد'),
                        ),
                        hGap(16),

                        // Card 3: Free Trial
                        _buildPlanCard(
                          isDark: isDark,
                          title: 'تجريبي مجاناً',
                          price: 'مجاناً',
                          unit: '',
                          subtitle: 'خطة تجريبية مجانية لإنشاء عقدين',
                          features: [
                            'عقدين مجانيين بالكامل',
                            'الوصول للقوالب التجريبية',
                            'تصدير فوري PDF',
                            'دعم فني أساسي',
                          ],
                          buttonText: 'الخطة الحالية',
                          buttonColor: AppColors.slate600,
                          isCurrent: state.planName == 'free_trial',
                          onPressed: () {},
                        ),
                      ],
                    ),
                  );
                },
              ),
              vGap(30),

              // FAQs Section
              Text(
                'الأسئلة الشائعة',
                style: AppTextStyles.headlineSmall(
                  isDark ? AppColors.white : AppColors.slate900,
                ),
              ),
              vGap(12),
              _buildFaqItem(
                index: 0,
                isDark: isDark,
                q: 'هل يمكنني إلغاء الاشتراك في أي وقت؟',
                a: 'نعم، يمكنك إلغاء الاشتراك الشهري في أي وقت من إعدادات حسابك. سيبقى حسابك نشطاً بالباقة المدفوعة حتى نهاية الفترة الزمنية المحددة.',
              ),
              vGap(10),
              _buildFaqItem(
                index: 1,
                isDark: isDark,
                q: 'ماذا يحدث بعد انتهاء الفترة التجريبية؟',
                a: 'بعد استهلاك العقدين المجانيين، يمكنك الترقية إلى خطة الدفع بالعقد الفردي (5\$) أو الانتقال إلى الاشتراك الشهري لتستمر في إنشاء وتصدير عقودك.',
              ),
              vGap(10),
              _buildFaqItem(
                index: 2,
                isDark: isDark,
                q: 'هل العقود قانونية ومعتمدة؟',
                a: 'جميع العقود والنماذج المقدمة هي استرشادية مبنية على صيغ معتمدة وقوانين الدول المحددة. ننصح بمراجعتها مع محامٍ مختص قبل التوقيع للتأكد من ملاءمتها الكاملة لمتطلباتك.',
              ),
              vGap(30),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPlanCard({
    required bool isDark,
    required String title,
    required String price,
    required String unit,
    required String subtitle,
    required List<String> features,
    required String buttonText,
    required Color buttonColor,
    bool isPopular = false,
    bool isCurrent = false,
    required VoidCallback onPressed,
  }) {
    return Container(
      width: 270.w,
      padding: EdgeInsets.all(20.r),
      decoration: BoxDecoration(
        color: isDark ? AppColors.slate800 : AppColors.white,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(
          color: isCurrent
              ? AppColors.brandPurple
              : (isDark ? AppColors.slate700 : AppColors.slate200),
          width: isCurrent ? 2.5 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.pureBlack.withValues(alpha: isDark ? 0.25 : 0.05),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title
              Text(
                title,
                style: AppTextStyles.titleLarge(isDark ? AppColors.white : AppColors.slate900),
              ),
              vGap(8),
              // Price
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    price,
                    style: AppTextStyles.displaySmall(
                      isCurrent ? AppColors.brandPurple : (isDark ? AppColors.white : AppColors.slate900),
                    ),
                  ),
                  Text(
                    unit,
                    style: AppTextStyles.bodyMedium(isDark ? AppColors.slate400 : AppColors.slate600),
                  ),
                ],
              ),
              vGap(6),
              Text(
                subtitle,
                style: AppTextStyles.bodySmall(isDark ? AppColors.slate400 : AppColors.slate500),
                maxLines: 2,
              ),
              vGap(12),
              Divider(color: isDark ? AppColors.slate700 : AppColors.slate200),
              vGap(10),

              // Features
              Expanded(
                child: ListView.separated(
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: features.length,
                  separatorBuilder: (_, __) => vGap(6),
                  itemBuilder: (context, index) {
                    return Row(
                      children: [
                        Icon(Icons.check, color: AppColors.success, size: 14.r),
                        hGap(8),
                        Expanded(
                          child: Text(
                            features[index],
                            style: AppTextStyles.labelSmall(isDark ? AppColors.slate300 : AppColors.slate700),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),

              // Button
              SizedBox(
                width: double.infinity,
                height: 48.h,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isCurrent ? AppColors.pureGrey : buttonColor,
                    foregroundColor: AppColors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    elevation: 0,
                  ),
                  onPressed: isCurrent ? null : onPressed,
                  child: Text(
                    isCurrent ? 'الخطة الحالية' : buttonText,
                    style: AppTextStyles.labelLarge(AppColors.white),
                  ),
                ),
              ),
            ],
          ),
          if (isPopular)
            Positioned(
              top: 0,
              left: 0,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: AppColors.brandPurple.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Text(
                  'الأكثر شعبية',
                  style: AppTextStyles.labelSmall(AppColors.brandPurple).copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildFaqItem({required int index, required bool isDark, required String q, required String a}) {
    final isOpen = _faqOpen[index];

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.slate800 : AppColors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: isOpen ? AppColors.brandPurple : (isDark ? AppColors.slate700 : AppColors.slate200),
        ),
      ),
      child: Column(
        children: [
          ListTile(
            title: Text(
              q,
              style: AppTextStyles.labelSmall(isDark ? AppColors.white : AppColors.slate900),
            ),
            trailing: Icon(
              isOpen ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
              color: isDark ? AppColors.slate400 : AppColors.slate600,
            ),
            onTap: () {
              setState(() {
                _faqOpen[index] = !_faqOpen[index];
              });
            },
          ),
          if (isOpen)
            Padding(
              padding: EdgeInsets.only(left: 16.w, right: 16.w, bottom: 16.h),
              child: Text(
                a,
                style: AppTextStyles.bodyMedium(isDark ? AppColors.slate400 : AppColors.slate600).copyWith(height: 1.4),
              ),
            ),
        ],
      ),
    );
  }
}

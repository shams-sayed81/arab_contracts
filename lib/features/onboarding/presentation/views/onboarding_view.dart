import 'package:arab_contracts/core/helpers/spacing.dart';
import 'package:arab_contracts/core/theme/app_colors.dart';
import 'package:arab_contracts/core/theme/app_text_styles.dart';
import 'package:arab_contracts/core/theme/theme_cubit.dart';
import 'package:arab_contracts/features/onboarding/presentation/cubit/onboarding_cubit.dart';
import 'package:arab_contracts/features/onboarding/presentation/widgets/onboarding_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

class OnboardingView extends StatefulWidget {
  const OnboardingView({super.key});

  @override
  State<OnboardingView> createState() => _OnboardingViewState();
}

class _OnboardingViewState extends State<OnboardingView> {
  final PageController _pageController = PageController();
  final ScrollController _pageTwoScrollController = ScrollController();

  @override
  void dispose() {
    _pageController.dispose();
    _pageTwoScrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => OnboardingCubit(),
      child: BlocConsumer<OnboardingCubit, OnboardingState>(
        listener: (context, state) {
          if (state is OnboardingCompleted) {
            context.go('/login');
          }
        },
        builder: (context, state) {
          final cubit = context.read<OnboardingCubit>();
          final themeCubit = context.watch<ThemeCubit>();
          final isDark = themeCubit.isDark;

          return Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(
              appBar: AppBar(
                backgroundColor: AppColors.transparent,
                elevation: 0,
                leading: IconButton(
                  icon: Icon(
                    isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
                    color: isDark ? AppColors.slate300 : AppColors.slate700,
                  ),
                  onPressed: () => themeCubit.toggleTheme(),
                ),
                actions: [
                  if (cubit.currentPage < 2)
                    TextButton(
                      onPressed: () => cubit.completeOnboarding(),
                      child: Text(
                        'تخطي',
                        style: AppTextStyles.titleMedium(AppColors.blue600),
                      ),
                    ),
                ],
              ),
              body: SafeArea(
                child: Column(
                  children: [
                    Expanded(
                      child: PageView(
                        controller: _pageController,
                        onPageChanged: (index) => cubit.changePage(index),
                        children: [
                          _buildPageOne(context, isDark),
                          _buildPageTwo(context, isDark),
                          _buildPageThree(context, isDark),
                        ],
                      ),
                    ),
                    _buildBottomControls(context, cubit, isDark),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildPageOne(BuildContext context, bool isDark) {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 10.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Styled Logo / Branding
          Container(
            padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 16.w),
            decoration: BoxDecoration(
              color: AppColors.blue600.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20.r),
            ),
            child: Text(
              'ArabContracts',
              style: AppTextStyles.headlineMedium(AppColors.blue600).copyWith(
                letterSpacing: 0.5,
              ),
            ),
          ),
          vGap(20),
          // Styled Legal Document Graphic
          Container(
            height: 180.h,
            width: double.infinity,
            decoration: BoxDecoration(
              color: isDark ? AppColors.slate800 : AppColors.white,
              borderRadius: BorderRadius.circular(24.r),
              boxShadow: [
                BoxShadow(
                  color: AppColors.pureBlack.withValues(alpha: isDark ? 0.3 : 0.06),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            padding: EdgeInsets.all(20.r),
            child: Stack(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(height: 12.h, width: 80.w, color: isDark ? AppColors.slate700 : AppColors.slate200),
                    vGap(10),
                    Container(height: 8.h, width: double.infinity, color: isDark ? AppColors.slate700 : AppColors.slate100),
                    vGap(6),
                    Container(height: 8.h, width: double.infinity, color: isDark ? AppColors.slate700 : AppColors.slate100),
                    vGap(6),
                    Container(height: 8.h, width: 180.w, color: isDark ? AppColors.slate700 : AppColors.slate100),
                    vGap(12),
                    // Inner accent container representing the clauses block
                    Container(
                      height: 40.h,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: AppColors.blue600.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: Center(
                        child: Icon(
                          Icons.description_outlined,
                          color: AppColors.blue600,
                          size: 24.r,
                        ),
                      ),
                    ),
                  ],
                ),
                // Gold Seal/Shield Badge Overlay
                Positioned(
                  bottom: 0,
                  left: 0,
                  child: Container(
                    padding: EdgeInsets.all(10.r),
                    decoration: const BoxDecoration(
                      color: AppColors.brandOrange,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.verified_user,
                      color: AppColors.white,
                      size: 24.r,
                    ),
                  ),
                ),
              ],
            ),
          ),
          vGap(30),
          // Title
          Text(
            'أنشئ عقودك القانونية في دقائق',
            style: AppTextStyles.headlineMedium(isDark ? AppColors.slate50 : AppColors.slate900),
            textAlign: TextAlign.center,
          ),
          vGap(12),
          // Description
          Text(
            'منصة عربية احترافية لإنشاء العقود باستخدام محرك بنود ذكي. جاهزة لمصر، السعودية، الإمارات، الكويت، وقطر.',
            style: AppTextStyles.bodySmall(isDark ? AppColors.slate400 : AppColors.slate600).copyWith(height: 1.5),
            textAlign: TextAlign.center,
          ),
          vGap(30),
          // Stats row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: const [
              StatBadge(value: '5', label: 'دول مدعومة'),
              StatBadge(value: '2', label: 'عقود تجريبية'),
              StatBadge(value: '100%', label: 'عربي RTL'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPageTwo(BuildContext context, bool isDark) {
    final List<Map<String, dynamic>> features = [
      {
        'title': 'محرك بنود ذكي',
        'desc': 'نظام قواعد متقدم يقترح البنود المناسبة تلقائياً حسب نوع العقد والدولة',
        'icon': Icons.psychology_outlined,
        'color': AppColors.pink,
        'bg': AppColors.pink.withValues(alpha: 0.1),
      },
      {
        'title': 'سهل الاستخدام',
        'desc': 'وضع المعالج للمبتدئين والوضع الاحترافي للخبراء - اختر ما يناسبك',
        'icon': Icons.track_changes_outlined,
        'color': AppColors.red,
        'bg': AppColors.red.withValues(alpha: 0.1),
      },
      {
        'title': 'PDF احترافي',
        'desc': 'تصدير فوري لعقود بتنسيق RTL عربي احترافي جاهزة للطباعة',
        'icon': Icons.picture_as_pdf_outlined,
        'color': AppColors.purple,
        'bg': AppColors.purple.withValues(alpha: 0.1),
      },
      {
        'title': 'دعم متعدد الدول',
        'desc': 'بنود قانونية مخصصة لكل دولة مع دعم العملات المحلية',
        'icon': Icons.public_outlined,
        'color': AppColors.blue,
        'bg': AppColors.blue.withValues(alpha: 0.1),
      },
      {
        'title': 'آمن وموثوق',
        'desc': 'جميع عقودك محفوظة بأمان ويمكنك الوصول إليها في أي وقت',
        'icon': Icons.lock_outline,
        'color': AppColors.orange,
        'bg': AppColors.orange.withValues(alpha: 0.1),
      },
      {
        'title': 'سريع جداً',
        'desc': 'أنشئ عقدك الأول في أقل من 5 دقائق',
        'icon': Icons.bolt_outlined,
        'color': AppColors.amber,
        'bg': AppColors.amber.withValues(alpha: 0.1),
      },
    ];

    return Scrollbar(
      controller: _pageTwoScrollController,
      thumbVisibility: true,
      child: SingleChildScrollView(
        controller: _pageTwoScrollController,
        padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 10.h),
        child: Column(
          children: [
            Text(
              'لماذا ArabContracts؟',
              style: AppTextStyles.headlineMedium(isDark ? AppColors.slate50 : AppColors.slate900),
              textAlign: TextAlign.center,
            ),
            vGap(6),
            Text(
              'مميزات تجعل إنشاء العقود سهلاً واحترافياً',
              style: AppTextStyles.bodySmall(isDark ? AppColors.slate400 : AppColors.slate500),
              textAlign: TextAlign.center,
            ),
            vGap(20),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12.w,
                mainAxisSpacing: 12.h,
                childAspectRatio: 1.1,
              ),
              itemCount: features.length,
              itemBuilder: (context, index) {
                final feat = features[index];
                return FeatureCardGridItem(
                  icon: feat['icon'] as IconData,
                  iconColor: feat['color'] as Color,
                  iconBgColor: feat['bg'] as Color,
                  title: feat['title'] as String,
                  description: feat['desc'] as String,
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPageThree(BuildContext context, bool isDark) {
    final cubit = context.read<OnboardingCubit>();
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 10.h),
      child: Column(
        children: [
          Text(
            'العقود التجريبية المتاحة',
            style: AppTextStyles.headlineMedium(isDark ? AppColors.slate50 : AppColors.slate900),
            textAlign: TextAlign.center,
          ),
          vGap(6),
          Text(
            'ابدأ مجاناً مع عقدين احترافيين جاهزين',
            style: AppTextStyles.bodySmall(isDark ? AppColors.slate400 : AppColors.slate500),
            textAlign: TextAlign.center,
          ),
          vGap(20),
          TrialContractCard(
            icon: Icons.work_outline,
            iconColor: AppColors.brown,
            title: 'عقد خدمات عام',
            description: 'عقد لتقديم خدمات عامة بين طرفين',
            onStartWizard: () => cubit.completeOnboarding(),
            onProMode: () => cubit.completeOnboarding(),
          ),
          vGap(14),
          TrialContractCard(
            icon: Icons.home_outlined,
            iconColor: AppColors.teal,
            title: 'عقد إيجار سكني',
            description: 'عقد إيجار للوحدات السكنية (شقق، فلل، منازل)',
            onStartWizard: () => cubit.completeOnboarding(),
            onProMode: () => cubit.completeOnboarding(),
          ),
          vGap(20),
          const LegalDisclaimerCard(),
        ],
      ),
    );
  }

  Widget _buildBottomControls(BuildContext context, OnboardingCubit cubit, bool isDark) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 16.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Page Indicator
          SmoothPageIndicator(
            controller: _pageController,
            count: 3,
            effect: ExpandingDotsEffect(
              dotHeight: 8.r,
              dotWidth: 8.r,
              activeDotColor: AppColors.blue600,
              dotColor: isDark ? AppColors.slate700 : AppColors.slate200,
              expansionFactor: 3,
              spacing: 6.r,
            ),
          ),
          // Navigation Button
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: cubit.currentPage == 2 ? AppColors.brandOrange : AppColors.blue600,
              foregroundColor: AppColors.white,
              padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 14.h),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.r),
              ),
              elevation: 2,
            ),
            onPressed: () {
              if (cubit.currentPage < 2) {
                _pageController.nextPage(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                );
              } else {
                cubit.completeOnboarding();
              }
            },
            child: Text(
              cubit.currentPage == 2 ? 'ابدأ الآن مجاناً ←' : 'التالي ←',
              style: AppTextStyles.labelLarge(AppColors.white),
            ),
          ),
        ],
      ),
    );
  }
}

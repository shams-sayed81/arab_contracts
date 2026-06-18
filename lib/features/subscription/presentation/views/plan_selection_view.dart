import 'package:arab_contracts/core/helpers/spacing.dart';
import 'package:arab_contracts/core/theme/app_colors.dart';
import 'package:arab_contracts/core/theme/app_text_styles.dart';
import 'package:arab_contracts/features/subscription/presentation/cubit/subscription_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

class PlanSelectionView extends StatefulWidget {
  const PlanSelectionView({super.key});

  @override
  State<PlanSelectionView> createState() => _PlanSelectionViewState();
}

class _PlanSelectionViewState extends State<PlanSelectionView>
    with TickerProviderStateMixin {
  String _selectedPlan = 'monthly'; // 'monthly' | 'pay_per_contract'
  late AnimationController _headerController;
  late Animation<double> _headerFade;
  late Animation<Offset> _headerSlide;

  @override
  void initState() {
    super.initState();
    _headerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _headerFade = CurvedAnimation(parent: _headerController, curve: Curves.easeOut);
    _headerSlide = Tween<Offset>(
      begin: const Offset(0, -0.2),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _headerController, curve: Curves.easeOut));
    _headerController.forward();
  }

  @override
  void dispose() {
    _headerController.dispose();
    super.dispose();
  }

  void _continue(BuildContext context) {
    final subCubit = context.read<SubscriptionCubit>();

    // Show payment bottom sheet simulation
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.transparent,
      builder: (sheetCtx) => _PaymentSheet(
        planId: _selectedPlan,
        planName: _selectedPlan == 'monthly' ? 'الاشتراك الشهري' : 'الدفع بالعقد',
        price: _selectedPlan == 'monthly' ? '\$20.00/شهر' : '\$5.00/عقد',
        onPaymentSuccess: () {
          if (_selectedPlan == 'monthly') {
            subCubit.subscribeToMonthly();
          } else {
            subCubit.buyPayPerContract();
          }
          subCubit.unlockProfessionalMode();
          // Navigate to professional editor
          context.go('/professional-editor');
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: isDark ? AppColors.slate900 : AppColors.slate50,
        body: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // ── Hero App Bar ──
            SliverAppBar(
              expandedHeight: 220.h,
              pinned: true,
              backgroundColor: isDark ? AppColors.slate900 : AppColors.slate50,
              leading: IconButton(
                icon: Icon(Icons.arrow_back_ios_new_rounded,
                    color: AppColors.white, size: 20.r),
                onPressed: () => context.pop(),
              ),
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF4C1D95), Color(0xFF7C3AED), Color(0xFFEC4899)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: SafeArea(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 16.h),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          vGap(36),
                          FadeTransition(
                            opacity: _headerFade,
                            child: SlideTransition(
                              position: _headerSlide,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                        horizontal: 12.w, vertical: 6.h),
                                    decoration: BoxDecoration(
                                      color: AppColors.white.withValues(alpha: 0.15),
                                      borderRadius: BorderRadius.circular(20.r),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(Icons.workspace_premium_rounded,
                                            color: AppColors.white, size: 16.r),
                                        hGap(6),
                                        Text('الوضع الاحترافي',
                                            style: AppTextStyles.labelSmall(
                                                AppColors.white)),
                                      ],
                                    ),
                                  ),
                                  vGap(10),
                                  Text(
                                    'اختر خطتك\nالاحترافية',
                                    style: AppTextStyles.displaySmall(AppColors.white),
                                  ),
                                  vGap(6),
                                  Text(
                                    'وصول كامل لجميع أدوات إنشاء العقود المتقدمة',
                                    style: AppTextStyles.bodyMedium(
                                        AppColors.white.withValues(alpha: 0.85)),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // ── Content ──
            SliverPadding(
              padding: EdgeInsets.all(20.r),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  // Section Title
                  Text(
                    'الخطط المتاحة',
                    style: AppTextStyles.headlineSmall(
                        isDark ? AppColors.white : AppColors.slate900),
                  ),
                  vGap(4),
                  Text(
                    'اختر خطة واحدة للمتابعة إلى الوضع الاحترافي',
                    style: AppTextStyles.bodySmall(
                        isDark ? AppColors.slate400 : AppColors.slate500),
                  ),
                  vGap(20),

                  // Monthly Plan Card
                  _PlanCard(
                    isDark: isDark,
                    planId: 'monthly',
                    isSelected: _selectedPlan == 'monthly',
                    badge: 'الأكثر شعبية',
                    badgeColor: AppColors.brandPurple,
                    icon: Icons.all_inclusive_rounded,
                    iconGradient: const [Color(0xFF7C3AED), Color(0xFF6366F1)],
                    title: 'الاشتراك الشهري',
                    price: '\$20',
                    unit: '/شهر',
                    description: 'عقود غير محدودة طوال فترة الاشتراك',
                    features: const [
                      'عقود غير محدودة',
                      'الوصول لجميع القوالب',
                      'تصدير فوري PDF',
                      'الوضع الاحترافي المتقدم',
                      'مكتبة بنود قانونية كاملة',
                      'دعم فني أولوية 24/7',
                    ],
                    onTap: () => setState(() => _selectedPlan = 'monthly'),
                  ),
                  vGap(16),

                  // Pay Per Contract Card
                  _PlanCard(
                    isDark: isDark,
                    planId: 'pay_per_contract',
                    isSelected: _selectedPlan == 'pay_per_contract',
                    icon: Icons.receipt_long_rounded,
                    iconGradient: const [Color(0xFF0F766E), Color(0xFF0D9488)],
                    title: 'الدفع بالعقد',
                    price: '\$5',
                    unit: '/عقد',
                    description: 'ادفع فقط عند تفعيل وإنشاء كل عقد',
                    features: const [
                      '\$5 لكل عقد يتم تنشيطه',
                      'الوصول لجميع القوالب',
                      'تصدير فوري PDF',
                      'الوضع الاحترافي المتقدم',
                      'حفظ العقد دائماً في حسابك',
                    ],
                    onTap: () => setState(() => _selectedPlan = 'pay_per_contract'),
                  ),
                  vGap(24),

                  // Feature Comparison Row
                  _buildComparisonRow(isDark),
                  vGap(28),

                  // Continue Button
                  SizedBox(
                    width: double.infinity,
                    height: 56.h,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.brandPurple,
                        foregroundColor: AppColors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16.r),
                        ),
                        elevation: 4,
                        shadowColor: AppColors.brandPurple.withValues(alpha: 0.4),
                      ),
                      onPressed: () => _continue(context),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'متابعة مع ',
                            style: AppTextStyles.titleMedium(AppColors.white),
                          ),
                          Text(
                            _selectedPlan == 'monthly'
                                ? 'الاشتراك الشهري'
                                : 'الدفع بالعقد',
                            style: AppTextStyles.titleMedium(AppColors.white).copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          hGap(8),
                          Icon(Icons.arrow_forward_ios_rounded,
                              size: 16.r, color: AppColors.white),
                        ],
                      ),
                    ),
                  ),
                  vGap(12),

                  // Skip / Cancel note
                  Center(
                    child: TextButton(
                      onPressed: () => context.pop(),
                      child: Text(
                        'ليس الآن، العودة للوراء',
                        style: AppTextStyles.bodyMedium(
                            isDark ? AppColors.slate400 : AppColors.slate500),
                      ),
                    ),
                  ),
                  vGap(16),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildComparisonRow(bool isDark) {
    final features = [
      ('سحب وإفلات البنود', true, true),
      ('مكتبة بنود شاملة', true, true),
      ('عقود غير محدودة', true, false),
      ('تعديل متقدم للمتغيرات', true, true),
      ('تصدير PDF فوري', true, true),
    ];

    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: isDark ? AppColors.slate800 : AppColors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: isDark ? AppColors.slate700 : AppColors.slate200,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.pureBlack.withValues(alpha: isDark ? 0.2 : 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'مقارنة الخطط',
            style: AppTextStyles.titleMedium(
                isDark ? AppColors.white : AppColors.slate900),
          ),
          vGap(12),
          Row(
            children: [
              Expanded(
                  flex: 3,
                  child: Text('الميزة',
                      style: AppTextStyles.labelSmall(
                          isDark ? AppColors.slate400 : AppColors.slate500))),
              Expanded(
                  flex: 2,
                  child: Text('شهري',
                      style: AppTextStyles.labelSmall(AppColors.brandPurple),
                      textAlign: TextAlign.center)),
              Expanded(
                  flex: 2,
                  child: Text('بالعقد',
                      style: AppTextStyles.labelSmall(
                          isDark ? AppColors.slate300 : AppColors.slate600),
                      textAlign: TextAlign.center)),
            ],
          ),
          vGap(8),
          Divider(color: isDark ? AppColors.slate700 : AppColors.slate200),
          vGap(4),
          ...features.map((f) => Padding(
                padding: EdgeInsets.symmetric(vertical: 6.h),
                child: Row(
                  children: [
                    Expanded(
                        flex: 3,
                        child: Text(f.$1,
                            style: AppTextStyles.bodySmall(
                                isDark ? AppColors.slate300 : AppColors.slate700))),
                    Expanded(
                      flex: 2,
                      child: Icon(
                        f.$2 ? Icons.check_circle : Icons.remove_circle_outline,
                        color: f.$2 ? AppColors.success : AppColors.slate400,
                        size: 18.r,
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Icon(
                        f.$3 ? Icons.check_circle : Icons.remove_circle_outline,
                        color: f.$3 ? AppColors.success : AppColors.slate400,
                        size: 18.r,
                      ),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Plan Card Widget
// ─────────────────────────────────────────────────────────────────────────────
class _PlanCard extends StatelessWidget {
  final bool isDark;
  final String planId;
  final bool isSelected;
  final String? badge;
  final Color? badgeColor;
  final IconData icon;
  final List<Color> iconGradient;
  final String title;
  final String price;
  final String unit;
  final String description;
  final List<String> features;
  final VoidCallback onTap;

  const _PlanCard({
    required this.isDark,
    required this.planId,
    required this.isSelected,
    this.badge,
    this.badgeColor,
    required this.icon,
    required this.iconGradient,
    required this.title,
    required this.price,
    required this.unit,
    required this.description,
    required this.features,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        padding: EdgeInsets.all(18.r),
        decoration: BoxDecoration(
          color: isDark ? AppColors.slate800 : AppColors.white,
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(
            color: isSelected ? AppColors.brandPurple : (isDark ? AppColors.slate700 : AppColors.slate200),
            width: isSelected ? 2.5 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: isSelected
                  ? AppColors.brandPurple.withValues(alpha: 0.18)
                  : AppColors.pureBlack.withValues(alpha: isDark ? 0.2 : 0.04),
              blurRadius: isSelected ? 16 : 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header row
            Row(
              children: [
                // Icon Badge
                Container(
                  padding: EdgeInsets.all(10.r),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: iconGradient,
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Icon(icon, color: AppColors.white, size: 22.r),
                ),
                hGap(12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title,
                          style: AppTextStyles.titleMedium(
                              isDark ? AppColors.white : AppColors.slate900)),
                      Text(description,
                          style: AppTextStyles.bodySmall(
                              isDark ? AppColors.slate400 : AppColors.slate500)),
                    ],
                  ),
                ),
                // Radio indicator
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 24.r,
                  height: 24.r,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isSelected
                        ? AppColors.brandPurple
                        : AppColors.transparent,
                    border: Border.all(
                      color: isSelected
                          ? AppColors.brandPurple
                          : (isDark ? AppColors.slate600 : AppColors.slate300),
                      width: 2,
                    ),
                  ),
                  child: isSelected
                      ? Icon(Icons.check, color: AppColors.white, size: 14.r)
                      : null,
                ),
              ],
            ),
            vGap(14),

            // Price Row
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  price,
                  style: AppTextStyles.displaySmall(
                      isSelected
                          ? AppColors.brandPurple
                          : (isDark ? AppColors.white : AppColors.slate900)),
                ),
                hGap(4),
                Text(
                  unit,
                  style: AppTextStyles.bodyMedium(
                      isDark ? AppColors.slate400 : AppColors.slate500),
                ),
              ],
            ),
            vGap(14),

            Divider(color: isDark ? AppColors.slate700 : AppColors.slate200),
            vGap(10),

            // Features
            ...features.map((f) => Padding(
                  padding: EdgeInsets.only(bottom: 7.h),
                  child: Row(
                    children: [
                      Icon(Icons.check_circle_rounded,
                          color: AppColors.success, size: 16.r),
                      hGap(8),
                      Expanded(
                        child: Text(
                          f,
                          style: AppTextStyles.bodySmall(
                              isDark ? AppColors.slate300 : AppColors.slate700),
                        ),
                      ),
                    ],
                  ),
                )),

            // Popular badge
            if (badge != null) ...[
              vGap(10),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: badgeColor!.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20.r),
                  border: Border.all(color: badgeColor!.withValues(alpha: 0.3)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.star_rounded, color: badgeColor!, size: 13.r),
                    hGap(4),
                    Text(badge!,
                        style: AppTextStyles.labelSmall(badgeColor!).copyWith(
                          fontWeight: FontWeight.bold,
                        )),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Inline Payment Sheet (simplified for plan selection flow)
// ─────────────────────────────────────────────────────────────────────────────
class _PaymentSheet extends StatefulWidget {
  final String planId;
  final String planName;
  final String price;
  final VoidCallback onPaymentSuccess;

  const _PaymentSheet({
    required this.planId,
    required this.planName,
    required this.price,
    required this.onPaymentSuccess,
  });

  @override
  State<_PaymentSheet> createState() => _PaymentSheetState();
}

class _PaymentSheetState extends State<_PaymentSheet> {
  bool _loading = false;

  void _pay() async {
    setState(() => _loading = true);
    await Future.delayed(const Duration(milliseconds: 1400));
    if (!mounted) return;
    setState(() => _loading = false);
    Navigator.pop(context); // close sheet
    widget.onPaymentSuccess();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        padding: EdgeInsets.only(
          left: 24.w,
          right: 24.w,
          top: 24.h,
          bottom: MediaQuery.of(context).viewInsets.bottom + 32.h,
        ),
        decoration: BoxDecoration(
          color: isDark ? AppColors.slate900 : AppColors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(28.r),
            topRight: Radius.circular(28.r),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Drag Handle
            Center(
              child: Container(
                width: 40.w,
                height: 4.h,
                margin: EdgeInsets.only(bottom: 20.h),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.slate700 : AppColors.slate300,
                  borderRadius: BorderRadius.circular(2.r),
                ),
              ),
            ),

            // Header
            Row(
              children: [
                Container(
                  padding: EdgeInsets.all(10.r),
                  decoration: BoxDecoration(
                    color: AppColors.brandPurple.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Icon(Icons.credit_card_rounded,
                      color: AppColors.brandPurple, size: 24.r),
                ),
                hGap(12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'تأكيد الاشتراك',
                        style: AppTextStyles.titleLarge(
                            isDark ? AppColors.white : AppColors.slate900),
                      ),
                      Text(
                        '${widget.planName} — ${widget.price}',
                        style: AppTextStyles.bodySmall(
                            isDark ? AppColors.slate400 : AppColors.slate500),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.close,
                      color: isDark ? AppColors.slate400 : AppColors.slate600),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            vGap(24),

            // Info box
            Container(
              padding: EdgeInsets.all(14.r),
              decoration: BoxDecoration(
                color: AppColors.brandPurple.withValues(alpha: 0.07),
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(
                  color: AppColors.brandPurple.withValues(alpha: 0.2),
                ),
              ),
              child: Row(
                children: [
                  Icon(Icons.workspace_premium_rounded,
                      color: AppColors.brandPurple, size: 20.r),
                  hGap(10),
                  Expanded(
                    child: Text(
                      'بعد التأكيد ستحصل على وصول كامل للوضع الاحترافي وجميع الأدوات المتقدمة.',
                      style: AppTextStyles.bodySmall(
                          isDark ? AppColors.slate300 : AppColors.slate700),
                    ),
                  ),
                ],
              ),
            ),
            vGap(24),

            // Confirm Button
            SizedBox(
              width: double.infinity,
              height: 52.h,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.brandPurple,
                  foregroundColor: AppColors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14.r),
                  ),
                  elevation: 0,
                ),
                onPressed: _loading ? null : _pay,
                child: _loading
                    ? SizedBox(
                        height: 22.r,
                        width: 22.r,
                        child: const CircularProgressIndicator(
                            color: AppColors.white, strokeWidth: 2.5),
                      )
                    : Text(
                        'تأكيد وتفعيل ${widget.price}',
                        style: AppTextStyles.titleMedium(AppColors.white),
                      ),
              ),
            ),
            vGap(12),
            Center(
              child: Text(
                '🔒 الدفع محمي وآمن بالكامل',
                style: AppTextStyles.bodySmall(
                    isDark ? AppColors.slate400 : AppColors.slate500),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

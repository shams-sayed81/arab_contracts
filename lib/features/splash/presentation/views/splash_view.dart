import 'dart:math';
import 'package:arab_contracts/core/helpers/app_constants.dart';
import 'package:arab_contracts/core/helpers/shared_pref_helper.dart';
import 'package:arab_contracts/core/theme/app_colors.dart';
import 'package:arab_contracts/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

class SplashView extends StatefulWidget {
  const SplashView({super.key});

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView> with TickerProviderStateMixin {
  late AnimationController _logoAnimationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _opacityAnimation;
  late Animation<double> _rotateAnimation;

  late AnimationController _pulseAnimationController;
  late Animation<double> _pulseScaleAnimation;

  @override
  void initState() {
    super.initState();

    // 1. Logo Entry Animation Controller
    _logoAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    _scaleAnimation = CurvedAnimation(
      parent: _logoAnimationController,
      curve: Curves.elasticOut,
    );

    _opacityAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _logoAnimationController,
        curve: const Interval(0.0, 0.5, curve: Curves.easeIn),
      ),
    );

    _rotateAnimation = Tween<double>(begin: -0.15, end: 0.0).animate(
      CurvedAnimation(
        parent: _logoAnimationController,
        curve: Curves.easeOutBack,
      ),
    );

    // 2. Pulse Animation Controller (Infinite subtle loop)
    _pulseAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );

    _pulseScaleAnimation = Tween<double>(begin: 1.0, end: 1.06).animate(
      CurvedAnimation(
        parent: _pulseAnimationController,
        curve: Curves.easeInOut,
      ),
    );

    _pulseAnimationController.repeat(reverse: true);

    // Start Entry animation, then trigger navigation check
    _logoAnimationController.forward().then((_) {
      _navigateToNextScreen();
    });
  }

  @override
  void dispose() {
    _logoAnimationController.dispose();
    _pulseAnimationController.dispose();
    super.dispose();
  }

  Future<void> _navigateToNextScreen() async {
    // Wait for splash representation to feel natural
    await Future.delayed(const Duration(milliseconds: 1000));

    if (!mounted) return;

    final onboardingDone = await SharedPrefHelper.getBool(AppConstants.onboardingDone);

    if (!mounted) return;

    if (onboardingDone) {
      context.go('/login');
    } else {
      context.go('/onboarding');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: RadialGradient(
            colors: isDark
                ? [
                    AppColors.slate800,
                    AppColors.slate900,
                  ]
                : [
                    AppColors.white,
                    AppColors.slate100,
                  ],
            radius: 1.2,
            center: Alignment.center,
          ),
        ),
        child: Stack(
          children: [
            // Floating legal background accent curves
            Positioned(
              top: -100.h,
              right: -100.w,
              child: _buildBackgroundAccentCircle(isDark, 300.r, 0.03),
            ),
            Positioned(
              bottom: -150.h,
              left: -150.w,
              child: _buildBackgroundAccentCircle(isDark, 400.r, 0.02),
            ),
            Center(
              child: AnimatedBuilder(
                animation: Listenable.merge([
                  _logoAnimationController,
                  _pulseAnimationController,
                ]),
                builder: (context, child) {
                  return Transform.scale(
                    scale: _scaleAnimation.value * _pulseScaleAnimation.value,
                    child: Transform.rotate(
                      angle: _rotateAnimation.value,
                      child: Opacity(
                        opacity: _opacityAnimation.value,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Custom Painter scales of justice logo
                            CustomPaint(
                              size: Size(120.r, 120.r),
                              painter: ScalesOfJusticePainter(
                                color: AppColors.brandOrange, // Golden accent
                                baseColor: isDark ? AppColors.white : AppColors.slate900,
                              ),
                            ),
                            SizedBox(height: 24.h),
                            // Title
                            Text(
                              'Arab Contracts',
                              style: AppTextStyles.displayMedium(isDark ? AppColors.white : AppColors.slate900).copyWith(
                                letterSpacing: 1.0,
                              ),
                            ),
                            SizedBox(height: 8.h),
                            // Subtitle
                            Text(
                              'العقود العربية الذكية',
                              style: AppTextStyles.bodySmall(isDark ? AppColors.slate400 : AppColors.slate500),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            // Bottom tagline
            Positioned(
              bottom: 40.h,
              left: 0,
              right: 0,
              child: Center(
                child: Text(
                  'آمن . موثوق . ذكي',
                  style: AppTextStyles.labelSmall(isDark ? AppColors.slate500 : AppColors.slate400).copyWith(
                    letterSpacing: 2,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBackgroundAccentCircle(bool isDark, double radius, double opacity) {
    return Container(
      width: radius,
      height: radius,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: (isDark ? AppColors.white : AppColors.blue600).withValues(alpha: opacity),
      ),
    );
  }
}

class ScalesOfJusticePainter extends CustomPainter {
  final Color color;
  final Color baseColor;

  ScalesOfJusticePainter({required this.color, required this.baseColor});

  @override
  void paint(Canvas canvas, Size size) {
    final paintGold = Paint()
      ..color = color
      ..strokeWidth = 4.r
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final paintBase = Paint()
      ..color = baseColor
      ..strokeWidth = 5.r
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final double w = size.width;
    final double h = size.height;

    // 1. Draw central pillar
    canvas.drawLine(Offset(w / 2, h * 0.15), Offset(w / 2, h * 0.8), paintBase);

    // 2. Draw pedestal base
    canvas.drawLine(Offset(w * 0.35, h * 0.8), Offset(w * 0.65, h * 0.8), paintBase);
    canvas.drawArc(
      Rect.fromLTWH(w * 0.4, h * 0.76, w * 0.2, h * 0.08),
      pi,
      pi,
      false,
      Paint()
        ..color = baseColor
        ..style = PaintingStyle.fill,
    );

    // 3. Draw top pointer / ornament
    canvas.drawCircle(
      Offset(w / 2, h * 0.12),
      6.r,
      Paint()
        ..color = color
        ..style = PaintingStyle.fill,
    );

    // 4. Draw horizontal main beam
    canvas.drawLine(Offset(w * 0.15, h * 0.3), Offset(w * 0.85, h * 0.3), paintGold);

    // 5. Draw left balance pan suspension cords
    canvas.drawLine(Offset(w * 0.2, h * 0.3), Offset(w * 0.12, h * 0.55), paintGold..strokeWidth = 2.r);
    canvas.drawLine(Offset(w * 0.2, h * 0.3), Offset(w * 0.28, h * 0.55), paintGold);

    // 6. Draw left pan
    canvas.drawArc(
      Rect.fromCenter(center: Offset(w * 0.2, h * 0.55), width: w * 0.16, height: h * 0.08),
      0,
      pi,
      false,
      Paint()
        ..color = color
        ..style = PaintingStyle.fill,
    );
    canvas.drawLine(Offset(w * 0.12, h * 0.55), Offset(w * 0.28, h * 0.55), paintGold..strokeWidth = 3.r);

    // 7. Draw right balance pan suspension cords
    canvas.drawLine(Offset(w * 0.8, h * 0.3), Offset(w * 0.72, h * 0.55), paintGold..strokeWidth = 2.r);
    canvas.drawLine(Offset(w * 0.8, h * 0.3), Offset(w * 0.88, h * 0.55), paintGold);

    // 8. Draw right pan
    canvas.drawArc(
      Rect.fromCenter(center: Offset(w * 0.8, h * 0.55), width: w * 0.16, height: h * 0.08),
      0,
      pi,
      false,
      Paint()
        ..color = color
        ..style = PaintingStyle.fill,
    );
    canvas.drawLine(Offset(w * 0.72, h * 0.55), Offset(w * 0.88, h * 0.55), paintGold..strokeWidth = 3.r);
  }

  @override
  bool shouldRepaint(covariant ScalesOfJusticePainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.baseColor != baseColor;
  }
}

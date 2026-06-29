import 'dart:typed_data';
import 'package:arab_contracts/core/helpers/spacing.dart';
import 'package:arab_contracts/core/theme/app_colors.dart';
import 'package:arab_contracts/core/theme/app_text_styles.dart';
import 'package:arab_contracts/core/widgets/signature_pad.dart';
import 'package:arab_contracts/features/signing/data/models/signature_model.dart';
import 'package:arab_contracts/features/signing/presentation/cubit/signing_cubit.dart';
import 'package:arab_contracts/features/signing/presentation/cubit/signing_state.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' hide TextDirection;

/// Step 2 of the signing flow.
/// Allows the first party to draw and confirm their handwritten signature.
class FirstPartySignView extends StatefulWidget {
  const FirstPartySignView({super.key});

  @override
  State<FirstPartySignView> createState() => _FirstPartySignViewState();
}

class _FirstPartySignViewState extends State<FirstPartySignView> {
  final GlobalKey<SignaturePadState> _padKey = GlobalKey<SignaturePadState>();
  final TextEditingController _nameController = TextEditingController();
  final String _dateString = DateFormat('yyyy/MM/dd').format(DateTime.now());

  bool _hasDrawn = false;
  bool _isSaving = false;

  bool get _isValid =>
      _nameController.text.trim().isNotEmpty && _hasDrawn;

  @override
  void initState() {
    super.initState();
    // Pre-fill name from the contract if available
    final state = context.read<SigningCubit>().state;
    if (state is SigningFirstParty) {
      _nameController.text = state.contract.partyOneName;
    }
    _nameController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _clearPad() {
    _padKey.currentState?.clear();
    setState(() => _hasDrawn = false);
  }

  Future<void> _saveSignature() async {
    if (!_isValid || _isSaving) return;
    setState(() => _isSaving = true);

    final Uint8List? bytes = await _padKey.currentState?.exportPngBytes();
    if (bytes == null || !mounted) {
      setState(() => _isSaving = false);
      return;
    }

    final signature = SignatureModel(
      signatureBytes: bytes,
      signerName: _nameController.text.trim(),
      signDate: _dateString,
      capturedAt: DateTime.now(),
    );

    // TODO: When backend is ready, the cubit will upload this signature
    // via SigningRepository.uploadFirstPartySignature() before emitting the next state.
    await context.read<SigningCubit>().saveFirstPartySignature(signature);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return BlocListener<SigningCubit, SigningState>(
      listener: (context, state) {
        if (state is SigningSharing) {
          // Replace the stack so back doesn't return to signature screen
          context.pushReplacement('/signing/share');
        } else if (state is SigningError) {
          setState(() => _isSaving = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppColors.error,
            ),
          );
        }
      },
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          backgroundColor: isDark ? AppColors.slate900 : AppColors.slate50,
          appBar: AppBar(
            backgroundColor:
                isDark ? AppColors.slate900 : AppColors.white,
            elevation: 0,
            leading: IconButton(
              icon: Icon(Icons.arrow_back,
                  color: isDark ? AppColors.white : AppColors.slate900),
              onPressed: () => context.pop(),
            ),
            title: Text(
              'توقيع الطرف الأول',
              style: AppTextStyles.titleMedium(
                  isDark ? AppColors.white : AppColors.slate900),
            ),
            centerTitle: true,
          ),
          body: Column(
            children: [
              _SigningProgressBarStub(step: 2, isDark: isDark),
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: EdgeInsets.all(16.r),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Instruction card
                      _InstructionCard(isDark: isDark),
                      vGap(20),

                      // Signer name field
                      Text(
                        'اسم الموقّع بالكامل',
                        style: AppTextStyles.labelMedium(
                            isDark
                                ? AppColors.slate300
                                : AppColors.slate700),
                      ),
                      vGap(8),
                      _NameTextField(
                        controller: _nameController,
                        isDark: isDark,
                      ),
                      vGap(20),

                      // Signature canvas
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'ارسم توقيعك',
                            style: AppTextStyles.labelMedium(
                                isDark
                                    ? AppColors.slate300
                                    : AppColors.slate700),
                          ),
                          TextButton.icon(
                            onPressed: _clearPad,
                            icon: Icon(Icons.refresh,
                                size: 16.r, color: AppColors.error),
                            label: Text(
                              'مسح',
                              style: AppTextStyles.labelSmall(
                                  AppColors.error),
                            ),
                            style: TextButton.styleFrom(
                              padding: EdgeInsets.symmetric(
                                  horizontal: 10.w, vertical: 4.h),
                              minimumSize: Size.zero,
                              tapTargetSize:
                                  MaterialTapTargetSize.shrinkWrap,
                            ),
                          ),
                        ],
                      ),
                      vGap(8),
                      _SignatureCanvas(
                        padKey: _padKey,
                        hasDrawn: _hasDrawn,
                        isDark: isDark,
                        onDraw: () {
                          if (!_hasDrawn) setState(() => _hasDrawn = true);
                        },
                      ),
                      vGap(12),

                      // Date row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'تاريخ التوقيع:',
                            style: AppTextStyles.labelSmall(
                                isDark
                                    ? AppColors.slate500
                                    : AppColors.slate500),
                          ),
                          Text(
                            _dateString,
                            style: AppTextStyles.labelSmall(isDark
                                    ? AppColors.white
                                    : AppColors.slate900)
                                .copyWith(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      vGap(16),

                      // Legal note
                      _LegalNote(isDark: isDark),
                      vGap(80),
                    ],
                  ),
                ),
              ),

              // Bottom action bar
              _SignBottomBar(
                isDark: isDark,
                isValid: _isValid,
                isSaving: _isSaving,
                onConfirm: _saveSignature,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ────────────────────────────────────────────────────────────────────────────
// Sub-widgets
// ────────────────────────────────────────────────────────────────────────────

class _InstructionCard extends StatelessWidget {
  final bool isDark;
  const _InstructionCard({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: AppColors.brandPurple.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
            color: AppColors.brandPurple.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Icon(Icons.draw_outlined,
              color: AppColors.brandPurple, size: 22.r),
          hGap(12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'خطوة التوقيع',
                  style: AppTextStyles.titleSmall(AppColors.brandPurple),
                ),
                vGap(2),
                Text(
                  'ارسم توقيعك في الحقل أدناه. سيتم حفظه محلياً في الجلسة الحالية.',
                  style: AppTextStyles.bodySmall(
                      isDark ? AppColors.slate300 : AppColors.slate600),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NameTextField extends StatelessWidget {
  final TextEditingController controller;
  final bool isDark;
  const _NameTextField(
      {required this.controller, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      style: TextStyle(
        color: isDark ? AppColors.white : AppColors.slate900,
        fontSize: 14.sp,
        fontFamily: 'Inter',
      ),
      decoration: InputDecoration(
        hintText: 'مثال: محمد أحمد عبدالله',
        hintStyle: AppTextStyles.bodySmall(
            isDark ? AppColors.slate500 : AppColors.slate400),
        contentPadding:
            EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
        filled: true,
        fillColor:
            isDark ? AppColors.slate800 : AppColors.white,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10.r),
          borderSide: BorderSide(
              color: isDark ? AppColors.slate700 : AppColors.slate200),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10.r),
          borderSide: const BorderSide(
              color: AppColors.brandPurple, width: 1.5),
        ),
      ),
    );
  }
}

class _SignatureCanvas extends StatelessWidget {
  final GlobalKey<SignaturePadState> padKey;
  final bool hasDrawn;
  final bool isDark;
  final VoidCallback onDraw;
  const _SignatureCanvas({
    required this.padKey,
    required this.hasDrawn,
    required this.isDark,
    required this.onDraw,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 200.h,
      width: double.infinity,
      decoration: BoxDecoration(
        color: isDark ? AppColors.slate800 : AppColors.white,
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: DottedBorder(
        options: RoundedRectDottedBorderOptions(
          radius: Radius.circular(14.r),
          color: hasDrawn
              ? AppColors.brandPurple
              : (isDark ? AppColors.slate600 : AppColors.slate300),
          strokeWidth: 1.5,
          dashPattern: const [6, 4],
        ),
        child: Padding(
          padding: EdgeInsets.all(2.r),
          child: Stack(
            children: [
              SignaturePad(
                key: padKey,
                onDraw: onDraw,
                strokeColor: isDark ? AppColors.white : AppColors.slate900,
                backgroundColor:
                    isDark ? AppColors.slate800 : AppColors.white,
                strokeWidth: 3.5,
              ),
              if (!hasDrawn)
                Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.gesture,
                          color: isDark
                              ? AppColors.slate600
                              : AppColors.slate300,
                          size: 36.r),
                      vGap(6),
                      Text(
                        'اسحب إصبعك هنا للتوقيع',
                        style: AppTextStyles.bodySmall(isDark
                            ? AppColors.slate600
                            : AppColors.slate400),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LegalNote extends StatelessWidget {
  final bool isDark;
  const _LegalNote({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: AppColors.disclaimerBgLight,
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(
            color: AppColors.disclaimerBorderLight.withValues(alpha: 0.6)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.gavel, color: AppColors.disclaimerIcon, size: 16.r),
          hGap(8),
          Expanded(
            child: Text(
              'بالنقر على "تأكيد التوقيع" فإنك توافق على أن هذا التوقيع الإلكتروني يُعادل التوقيع اليدوي وفقاً للقوانين المعمول بها.',
              style: AppTextStyles.labelSmall(AppColors.disclaimerTextLight)
                  .copyWith(height: 1.5),
            ),
          ),
        ],
      ),
    );
  }
}

class _SignBottomBar extends StatelessWidget {
  final bool isDark;
  final bool isValid;
  final bool isSaving;
  final VoidCallback onConfirm;
  const _SignBottomBar({
    required this.isDark,
    required this.isValid,
    required this.isSaving,
    required this.onConfirm,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 24.h),
      decoration: BoxDecoration(
        color: isDark ? AppColors.slate900 : AppColors.white,
        boxShadow: [
          BoxShadow(
            color: AppColors.pureBlack.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SizedBox(
        width: double.infinity,
        height: 52.h,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.brandPurple,
            foregroundColor: AppColors.white,
            disabledBackgroundColor:
                AppColors.brandPurple.withValues(alpha: 0.4),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.r)),
            elevation: 0,
          ),
          onPressed: isValid && !isSaving ? onConfirm : null,
          child: isSaving
              ? SizedBox(
                  width: 22.r,
                  height: 22.r,
                  child: const CircularProgressIndicator(
                    color: AppColors.white,
                    strokeWidth: 2.5,
                  ),
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'تأكيد التوقيع',
                      style: AppTextStyles.titleSmall(AppColors.white)
                          .copyWith(fontWeight: FontWeight.bold),
                    ),
                    hGap(8),
                    Icon(Icons.check_circle_outline, size: 20.r),
                  ],
                ),
        ),
      ),
    );
  }
}

/// Thin wrapper — imports the shared progress bar from the review view
class _SigningProgressBarStub extends StatelessWidget {
  final int step;
  final bool isDark;
  const _SigningProgressBarStub(
      {required this.step, required this.isDark});

  static const _labels = [
    'مراجعة',
    'توقيعك',
    'المشاركة',
    'الطرف الثاني',
    'مكتمل'
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      color: isDark ? AppColors.slate900 : AppColors.white,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
      child: Row(
        children: List.generate(_labels.length * 2 - 1, (i) {
          if (i.isOdd) {
            final lineStep = (i ~/ 2) + 2;
            return Expanded(
              child: Container(
                height: 2.h,
                color: lineStep <= step
                    ? AppColors.brandPurple
                    : (isDark ? AppColors.slate700 : AppColors.slate200),
              ),
            );
          }
          final dotStep = (i ~/ 2) + 1;
          final isActive = dotStep <= step;
          final isCurrent = dotStep == step;
          return Column(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                width: isCurrent ? 26.r : 22.r,
                height: isCurrent ? 26.r : 22.r,
                decoration: BoxDecoration(
                  color: isActive
                      ? AppColors.brandPurple
                      : (isDark ? AppColors.slate700 : AppColors.slate200),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: isActive
                      ? Icon(
                          dotStep < step ? Icons.check : Icons.circle,
                          color: AppColors.white,
                          size: dotStep < step ? 14.r : 8.r)
                      : Text('$dotStep',
                          style: AppTextStyles.labelSmall(isDark
                              ? AppColors.slate500
                              : AppColors.slate400)),
                ),
              ),
              vGap(3),
              Text(
                _labels[dotStep - 1],
                style: AppTextStyles.labelSmall(isActive
                        ? AppColors.brandPurple
                        : (isDark
                            ? AppColors.slate600
                            : AppColors.slate400))
                    .copyWith(fontSize: 9),
              ),
            ],
          );
        }),
      ),
    );
  }
}

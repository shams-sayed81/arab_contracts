import 'package:arab_contracts/core/helpers/spacing.dart';
import 'package:arab_contracts/core/theme/app_colors.dart';
import 'package:arab_contracts/core/theme/app_text_styles.dart';
import 'package:arab_contracts/features/signing/presentation/cubit/signing_cubit.dart';
import 'package:arab_contracts/features/signing/presentation/cubit/signing_state.dart';
import 'package:arab_contracts/features/wizard/presentation/cubit/wizard_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

/// Step 6 (Final): Contract is completed.
/// Shows success feedback, previews of both signatures, and actions to preview or download PDF.
class ContractCompletedView extends StatelessWidget {
  const ContractCompletedView({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return BlocBuilder<SigningCubit, SigningState>(
      builder: (context, state) {
        if (state is! SigningCompleted) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(color: AppColors.brandPurple),
            ),
          );
        }

        final contract = state.contract;

        return Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            backgroundColor: isDark ? AppColors.slate900 : AppColors.slate50,
            appBar: AppBar(
              backgroundColor: isDark ? AppColors.slate900 : AppColors.white,
              elevation: 0,
              leading: IconButton(
                icon: Icon(Icons.close,
                    color: isDark ? AppColors.white : AppColors.slate900),
                onPressed: () {
                  context.read<SigningCubit>().reset();
                  context.go('/home');
                },
              ),
              title: Text(
                'تم اكتمال العقد',
                style: AppTextStyles.titleMedium(
                    isDark ? AppColors.white : AppColors.slate900),
              ),
              centerTitle: true,
            ),
            body: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.all(16.r),
              child: Column(
                children: [
                  _SigningProgressBar(step: 5, isDark: isDark),
                  vGap(24),

                  // Success Card
                  _SuccessHeaderCard(isDark: isDark),
                  vGap(20),

                  // Contract Info Summary
                  _ContractSummaryCard(contract: contract, isDark: isDark),
                  vGap(20),

                  // Double Signature display
                  _SignaturesDisplayCard(
                    isDark: isDark,
                    firstPartyName: contract.partyOneName,
                    firstPartySignature: contract.firstPartySignature?.signatureBytes,
                    firstPartyDate: contract.firstPartySignature?.signDate,
                    secondPartyName: contract.partyTwoName,
                    secondPartySignature: contract.secondPartySignature?.signatureBytes,
                    secondPartyDate: contract.secondPartySignature?.signDate,
                  ),
                  vGap(24),

                  // PDF Generation Note
                  _FinalPdfNote(isDark: isDark),
                  vGap(30),

                  // Primary Actions
                  SizedBox(
                    width: double.infinity,
                    height: 52.h,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.brandPurple,
                        foregroundColor: AppColors.white,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.r)),
                        elevation: 0,
                      ),
                      onPressed: () {
                        // Navigate to updated PDF preview screen
                        // Translate SigningContractModel info to WizardState for PdfPreviewView compatibility
                        final wizardState = WizardState(
                          selectedCountry: contract.country == 'مصر' ? 'EG' : 'SA',
                          selectedContractType: contract.type,
                          referenceCode: contract.referenceCode,
                          formData: contract.formData,
                          partyOneSignature: contract.firstPartySignature?.signatureBytes,
                          partyOneName: contract.firstPartySignature?.signerName,
                          partyOneDate: contract.firstPartySignature?.signDate,
                          partyTwoSignature: contract.secondPartySignature?.signatureBytes,
                          partyTwoName: contract.secondPartySignature?.signerName,
                          partyTwoDate: contract.secondPartySignature?.signDate,
                          disclaimerAccepted: true,
                        );
                        context.push('/pdf-preview', extra: wizardState);
                      },
                      icon: Icon(Icons.picture_as_pdf, size: 20.r),
                      label: Text(
                        'عرض ومعاينة نسخة الـ PDF النهائية',
                        style: AppTextStyles.titleSmall(AppColors.white)
                            .copyWith(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  vGap(12),

                  // Secondary action (Return home)
                  SizedBox(
                    width: double.infinity,
                    height: 52.h,
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(
                            color: isDark ? AppColors.slate700 : AppColors.slate300),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.r)),
                      ),
                      onPressed: () {
                        context.read<SigningCubit>().reset();
                        context.go('/home');
                      },
                      child: Text(
                        'العودة إلى الرئيسية',
                        style: AppTextStyles.titleSmall(isDark
                            ? AppColors.slate300
                            : AppColors.slate700),
                      ),
                    ),
                  ),
                  vGap(24),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

// ────────────────────────────────────────────────────────────────────────────
// Sub-widgets
// ────────────────────────────────────────────────────────────────────────────

class _SuccessHeaderCard extends StatelessWidget {
  final bool isDark;
  const _SuccessHeaderCard({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(vertical: 24.h, horizontal: 16.w),
      decoration: BoxDecoration(
        color: AppColors.success.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16.r),
        border:
            Border.all(color: AppColors.success.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(12.r),
            decoration: const BoxDecoration(
              color: AppColors.success,
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.verified, color: AppColors.white, size: 32.r),
          ),
          vGap(16),
          Text(
            'تم توقيع العقد قانونياً! 🎉',
            style: AppTextStyles.headlineSmall(AppColors.success),
            textAlign: TextAlign.center,
          ),
          vGap(8),
          Text(
            'تم إتمام العقد بنجاح بتوقيع كلا الطرفين. تم قفل المستند وتأمين بنوده بالكامل.',
            style: AppTextStyles.bodyMedium(
                isDark ? AppColors.slate300 : AppColors.slate600),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _ContractSummaryCard extends StatelessWidget {
  final dynamic contract;
  final bool isDark;
  const _ContractSummaryCard(
      {required this.contract, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: isDark ? AppColors.slate800 : AppColors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
            color: isDark ? AppColors.slate700 : AppColors.slate200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            contract.title,
            style: AppTextStyles.titleSmall(
                isDark ? AppColors.white : AppColors.slate900),
          ),
          vGap(6),
          Text(
            'رقم المرجع: ${contract.referenceCode}',
            style: AppTextStyles.labelSmall(
                isDark ? AppColors.slate400 : AppColors.slate500),
          ),
          vGap(10),
          Row(
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20.r),
                  border: Border.all(color: AppColors.success.withValues(alpha: 0.3)),
                ),
                child: Text(
                  'الحالة: مكتمل وموقع إلكترونياً 🔒',
                  style: AppTextStyles.labelSmall(AppColors.success)
                      .copyWith(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SignaturesDisplayCard extends StatelessWidget {
  final bool isDark;
  final String firstPartyName;
  final dynamic firstPartySignature;
  final String? firstPartyDate;
  final String secondPartyName;
  final dynamic secondPartySignature;
  final String? secondPartyDate;

  const _SignaturesDisplayCard({
    required this.isDark,
    required this.firstPartyName,
    required this.firstPartySignature,
    required this.firstPartyDate,
    required this.secondPartyName,
    required this.secondPartySignature,
    required this.secondPartyDate,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: isDark ? AppColors.slate800 : AppColors.white,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(
            color: isDark ? AppColors.slate700 : AppColors.slate200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'التوقيعات المسجلة',
            style: AppTextStyles.titleSmall(
                isDark ? AppColors.white : AppColors.slate900),
          ),
          vGap(16),
          Row(
            children: [
              Expanded(
                child: _buildSignatureThumb(
                  title: 'توقيع الطرف الأول',
                  name: firstPartyName,
                  signatureBytes: firstPartySignature,
                  date: firstPartyDate ?? '',
                ),
              ),
              hGap(16),
              Expanded(
                child: _buildSignatureThumb(
                  title: 'توقيع الطرف الثاني',
                  name: secondPartyName,
                  signatureBytes: secondPartySignature,
                  date: secondPartyDate ?? '',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSignatureThumb({
    required String title,
    required String name,
    required dynamic signatureBytes,
    required String date,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          title,
          style: AppTextStyles.labelSmall(isDark ? AppColors.slate400 : AppColors.slate500),
        ),
        vGap(8),
        Container(
          height: 70.h,
          width: double.infinity,
          decoration: BoxDecoration(
            color: isDark ? AppColors.slate900 : AppColors.slate50,
            borderRadius: BorderRadius.circular(8.r),
            border: Border.all(color: isDark ? AppColors.slate700 : AppColors.slate200),
          ),
          padding: EdgeInsets.all(6.r),
          child: signatureBytes != null
              ? Image.memory(
                  signatureBytes,
                  fit: BoxFit.contain,
                  color: isDark ? Colors.white : Colors.black,
                )
              : const Center(
                  child: Icon(Icons.error_outline, color: AppColors.error),
                ),
        ),
        vGap(8),
        Text(
          name,
          style: AppTextStyles.labelMedium(isDark ? AppColors.white : AppColors.slate900)
              .copyWith(fontWeight: FontWeight.bold),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
        ),
        vGap(2),
        Text(
          date,
          style: AppTextStyles.labelSmall(isDark ? AppColors.slate500 : AppColors.slate500),
        ),
      ],
    );
  }
}

class _FinalPdfNote extends StatelessWidget {
  final bool isDark;
  const _FinalPdfNote({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: AppColors.brandPurple.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10.r),
        border:
            Border.all(color: AppColors.brandPurple.withValues(alpha: 0.2)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.lock_outline, color: AppColors.brandPurple, size: 18.r),
          hGap(10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'قفل التعديل والمستند',
                  style: AppTextStyles.labelMedium(AppColors.brandPurple)
                      .copyWith(fontWeight: FontWeight.bold),
                ),
                vGap(3),
                Text(
                  'سيتم قفل العقد بالكامل. النسخة النهائية المصدرة تحتوي على توقيع الطرفين والأختام الرقمية الآمنة لضمان أصالة العقد قانونياً.',
                  style: AppTextStyles.bodySmall(
                      isDark ? AppColors.slate400 : AppColors.slate600)
                      .copyWith(height: 1.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SigningProgressBar extends StatelessWidget {
  final int step;
  final bool isDark;
  const _SigningProgressBar({required this.step, required this.isDark});

  static const _labels = ['مراجعة', 'توقيعك', 'المشاركة', 'الطرف الثاني', 'مكتمل'];

  @override
  Widget build(BuildContext context) {
    return Container(
      color: isDark ? AppColors.slate900 : AppColors.white,
      padding: EdgeInsets.symmetric(horizontal: 0, vertical: 10.h),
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
                      ? Icon(dotStep < step ? Icons.check : Icons.circle,
                          color: AppColors.white,
                          size: dotStep < step ? 14.r : 8.r)
                      : Text(
                          '$dotStep',
                          style: AppTextStyles.labelSmall(
                              isDark ? AppColors.slate500 : AppColors.slate400),
                        ),
                ),
              ),
              vGap(3),
              Text(
                _labels[dotStep - 1],
                style: AppTextStyles.labelSmall(isActive
                        ? AppColors.brandPurple
                        : (isDark ? AppColors.slate600 : AppColors.slate400))
                    .copyWith(fontSize: 9),
              ),
            ],
          );
        }),
      ),
    );
  }
}

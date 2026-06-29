import 'package:arab_contracts/core/helpers/spacing.dart';
import 'package:arab_contracts/core/theme/app_colors.dart';
import 'package:arab_contracts/core/theme/app_text_styles.dart';
import 'package:arab_contracts/core/services/pdf_generator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:printing/printing.dart';
import '../cubit/wizard_state.dart';

/// Redesigned PDF Preview screen.
/// Offers a high-end, responsive preview matching the final exported PDF layout.
/// Features clean typography, custom error and loading indicators, and a professional layout.
class PdfPreviewView extends StatelessWidget {
  final WizardState state;

  const PdfPreviewView({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: isDark ? AppColors.slate900 : AppColors.slate50,
        appBar: AppBar(
          backgroundColor: isDark ? AppColors.slate900 : AppColors.white,
          elevation: 0,
          leading: IconButton(
            icon: Icon(Icons.arrow_back, color: isDark ? AppColors.white : AppColors.slate900),
            onPressed: () => context.pop(),
          ),
          title: Text(
            'معاينة العقد والمستند',
            style: AppTextStyles.titleMedium(isDark ? AppColors.white : AppColors.slate900),
          ),
          centerTitle: true,
        ),
        body: Column(
          children: [
            // Header Stats/Status
            _buildContractInfoBar(isDark),

            // Main PDF Viewer
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 12.w),
                child: PdfPreview(
                  build: (format) => PdfGeneratorService.generateContractPdf(state),
                  useActions: true,
                  canChangePageFormat: false,
                  canChangeOrientation: false,
                  canDebug: false,
                  pdfFileName: '${state.referenceCode}.pdf',
                  loadingWidget: _buildLoadingWidget(isDark),
                  onError: (context, error) => _buildErrorWidget(context, isDark),
                  scrollViewDecoration: BoxDecoration(
                    color: isDark ? AppColors.slate900 : AppColors.slate100,
                  ),
                  pdfPreviewPageDecoration: BoxDecoration(
                    color: isDark ? AppColors.slate800 : AppColors.white,
                    borderRadius: BorderRadius.circular(8.r),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.pureBlack.withValues(alpha: 0.15),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            vGap(12),
          ],
        ),
      ),
    );
  }

  Widget _buildContractInfoBar(bool isDark) {
    final hasBothSignatures = state.partyOneSignature != null && state.partyTwoSignature != null;
    final statusColor = hasBothSignatures ? AppColors.success : AppColors.warning;
    final statusText = hasBothSignatures ? 'مكتمل وموقع 🔒' : 'مسودة / بانتظار التوقيع ⏳';

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      color: isDark ? AppColors.slate900 : AppColors.white,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'رمز العقد: ${state.referenceCode}',
                  style: AppTextStyles.labelMedium(isDark ? AppColors.white : AppColors.slate900)
                      .copyWith(fontWeight: FontWeight.bold),
                ),
                vGap(2),
                Text(
                  'المستند النهائي للتحميل والطباعة والمشاركة القانونية',
                  style: AppTextStyles.labelSmall(isDark ? AppColors.slate500 : AppColors.slate500),
                ),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20.r),
              border: Border.all(color: statusColor.withValues(alpha: 0.3)),
            ),
            child: Text(
              statusText,
              style: AppTextStyles.labelSmall(statusColor).copyWith(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingWidget(bool isDark) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(color: AppColors.brandPurple),
          vGap(16),
          Text(
            'جاري توليد ملف الـ PDF...',
            style: AppTextStyles.bodyMedium(isDark ? AppColors.slate300 : AppColors.slate600),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorWidget(BuildContext context, bool isDark) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, color: AppColors.error, size: 48.r),
          vGap(12),
          Text(
            'عذراً، فشل توليد المستند.',
            style: AppTextStyles.titleMedium(AppColors.error),
          ),
          vGap(6),
          Text(
            'يرجى التحقق من صحة البيانات والمحاولة مرة أخرى.',
            style: AppTextStyles.bodySmall(isDark ? AppColors.slate400 : AppColors.slate600),
          ),
          vGap(16),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.brandPurple,
              foregroundColor: AppColors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
            ),
            onPressed: () => context.pop(),
            child: const Text('العودة لتعديل البيانات'),
          ),
        ],
      ),
    );
  }
}

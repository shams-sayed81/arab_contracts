import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import 'package:arab_contracts/core/theme/app_colors.dart';
import 'package:arab_contracts/core/theme/app_text_styles.dart';
import 'package:arab_contracts/core/services/pdf_generator.dart';
import '../cubit/wizard_state.dart';

class PdfPreviewView extends StatelessWidget {
  final WizardState state;

  const PdfPreviewView({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            'معاينة العقد PDF',
            style: AppTextStyles.titleMedium(isDark ? AppColors.white : AppColors.slate900),
          ),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
        body: SafeArea(
          child: PdfPreview(
            build: (format) => PdfGeneratorService.generateContractPdf(state),
            useActions: true,
            canChangePageFormat: false,
            canChangeOrientation: false,
            canDebug: false,
            pdfFileName: '${state.referenceCode}.pdf',
            loadingWidget: const Center(
              child: CircularProgressIndicator(color: AppColors.brandPurple),
            ),
            actions: const [],
            scrollViewDecoration: BoxDecoration(
              color: isDark ? AppColors.slate900 : AppColors.slate100,
            ),
            pdfPreviewPageDecoration: BoxDecoration(
              color: isDark ? AppColors.slate800 : AppColors.white,
              borderRadius: BorderRadius.circular(4),
              boxShadow: [
                BoxShadow(
                  color: AppColors.pureBlack.withValues(alpha: 0.1),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

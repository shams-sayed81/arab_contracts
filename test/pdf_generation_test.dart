import 'package:flutter_test/flutter_test.dart';
import 'package:arab_contracts/core/services/pdf_generator.dart';
import 'package:arab_contracts/features/wizard/presentation/cubit/wizard_state.dart';

void main() {
  test('Test PDF generation', () async {
    TestWidgetsFlutterBinding.ensureInitialized();

    const state = WizardState(
      selectedCountry: 'EG',
      selectedContractType: 'rent',
      formData: {
        'contract_title': 'عقد إيجار شقة سكنية',
        'party_one_name': 'أحمد',
        'party_two_name': 'محمد',
      },
      referenceCode: 'AC-EG-2026-12345',
    );

    try {
      final pdfBytes = await PdfGeneratorService.generateContractPdf(state);
      expect(pdfBytes.isNotEmpty, true);
    } catch (e) {
      rethrow;
    }
  });
}

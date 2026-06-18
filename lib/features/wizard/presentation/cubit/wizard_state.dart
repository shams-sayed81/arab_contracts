import 'dart:typed_data';

class WizardState {
  final int step;
  final String selectedCountry;
  final String selectedContractType;
  final Map<String, String> formData;
  final bool electronicSignature;
  final bool isGenerating;
  final bool isSuccess;
  final bool disclaimerAccepted;
  final String referenceCode;
  final String? errorMessage;

  // Handwritten Signatures
  final Uint8List? partyOneSignature;
  final String? partyOneName;
  final String? partyOneDate;

  final Uint8List? partyTwoSignature;
  final String? partyTwoName;
  final String? partyTwoDate;

  // Custom Clauses (Professional Mode)
  final List<Map<String, String>>? customClauses;

  const WizardState({
    this.step = 0,
    this.selectedCountry = '',
    this.selectedContractType = '',
    this.formData = const {},
    this.electronicSignature = false,
    this.isGenerating = false,
    this.isSuccess = false,
    this.disclaimerAccepted = false,
    this.referenceCode = '',
    this.errorMessage,
    this.partyOneSignature,
    this.partyOneName,
    this.partyOneDate,
    this.partyTwoSignature,
    this.partyTwoName,
    this.partyTwoDate,
    this.customClauses,
  });

  WizardState copyWith({
    int? step,
    String? selectedCountry,
    String? selectedContractType,
    Map<String, String>? formData,
    bool? electronicSignature,
    bool? isGenerating,
    bool? isSuccess,
    bool? disclaimerAccepted,
    String? referenceCode,
    String? errorMessage,
    Uint8List? partyOneSignature,
    String? partyOneName,
    String? partyOneDate,
    Uint8List? partyTwoSignature,
    String? partyTwoName,
    String? partyTwoDate,
    List<Map<String, String>>? customClauses,
  }) {
    return WizardState(
      step: step ?? this.step,
      selectedCountry: selectedCountry ?? this.selectedCountry,
      selectedContractType: selectedContractType ?? this.selectedContractType,
      formData: formData ?? this.formData,
      electronicSignature: electronicSignature ?? this.electronicSignature,
      isGenerating: isGenerating ?? this.isGenerating,
      isSuccess: isSuccess ?? this.isSuccess,
      disclaimerAccepted: disclaimerAccepted ?? this.disclaimerAccepted,
      referenceCode: referenceCode ?? this.referenceCode,
      errorMessage: errorMessage,
      partyOneSignature: partyOneSignature ?? this.partyOneSignature,
      partyOneName: partyOneName ?? this.partyOneName,
      partyOneDate: partyOneDate ?? this.partyOneDate,
      partyTwoSignature: partyTwoSignature ?? this.partyTwoSignature,
      partyTwoName: partyTwoName ?? this.partyTwoName,
      partyTwoDate: partyTwoDate ?? this.partyTwoDate,
      customClauses: customClauses ?? this.customClauses,
    );
  }
}

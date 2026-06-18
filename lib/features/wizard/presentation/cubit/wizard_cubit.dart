import 'dart:typed_data';
import 'dart:math';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../dashboard/presentation/cubit/contracts_cubit.dart';
import '../../../subscription/presentation/cubit/subscription_cubit.dart';
import 'wizard_state.dart';

class WizardCubit extends Cubit<WizardState> {
  final ContractsCubit contractsCubit;
  final SubscriptionCubit subscriptionCubit;

  WizardCubit({
    required this.contractsCubit,
    required this.subscriptionCubit,
  }) : super(const WizardState());

  void selectCountry(String countryCode) {
    emit(state.copyWith(selectedCountry: countryCode));
  }

  void selectContractType(String typeCode) {
    emit(state.copyWith(selectedContractType: typeCode));
  }

  void updateFormValue(String key, String value) {
    final updatedForm = Map<String, String>.from(state.formData);
    updatedForm[key] = value;
    emit(state.copyWith(formData: updatedForm));
  }

  void toggleElectronicSignature(bool value) {
    emit(state.copyWith(electronicSignature: value));
  }

  void toggleDisclaimer(bool value) {
    emit(state.copyWith(disclaimerAccepted: value));
  }

  void nextStep() {
    if (state.step < 3) {
      emit(state.copyWith(step: state.step + 1));
    }
  }

  void previousStep() {
    if (state.step > 0) {
      emit(state.copyWith(step: state.step - 1));
    }
  }

  Future<void> generateContract() async {
    emit(state.copyWith(isGenerating: true));
    
    // Simulate compilation of legal clauses and PDF generation
    await Future.delayed(const Duration(seconds: 2));
    
    // Generate a mock contract reference number: AC-[COUNTRY]-[YEAR]-[RANDOM_5_DIGITS]
    final randomNum = Random().nextInt(90000) + 10000;
    final country = state.selectedCountry.isEmpty ? 'EG' : state.selectedCountry.toUpperCase();
    final generatedCode = 'AC-$country-2026-$randomNum';

    // Save contract to ContractsCubit
    final isServices = state.selectedContractType == 'services';
    final String contractTitle = state.formData['contract_title'] ?? 
        (isServices ? 'عقد تقديم خدمات استشارية' : 'عقد إيجار شقة سكنية');

    contractsCubit.addContract(
      title: contractTitle,
      type: state.selectedContractType,
      country: country,
      referenceCode: generatedCode,
      formData: state.formData,
      electronicSignature: state.electronicSignature,
    );

    // Use a contract credit from SubscriptionCubit
    subscriptionCubit.useContract();

    emit(state.copyWith(
      isGenerating: false,
      isSuccess: true,
      referenceCode: generatedCode,
      disclaimerAccepted: false, // Reset disclaimer checkbox on new generation
      step: 3, // Redirects directly to final preview success screen
    ));
  }

  void savePartyOneSignature({required Uint8List signature, required String name, required String date}) {
    emit(state.copyWith(
      partyOneSignature: signature,
      partyOneName: name,
      partyOneDate: date,
    ));
  }

  void savePartyTwoSignature({required Uint8List signature, required String name, required String date}) {
    emit(state.copyWith(
      partyTwoSignature: signature,
      partyTwoName: name,
      partyTwoDate: date,
    ));
  }

  void clearPartyOneSignature() {
    emit(WizardState(
      step: state.step,
      selectedCountry: state.selectedCountry,
      selectedContractType: state.selectedContractType,
      formData: state.formData,
      electronicSignature: state.electronicSignature,
      isGenerating: state.isGenerating,
      isSuccess: state.isSuccess,
      disclaimerAccepted: state.disclaimerAccepted,
      referenceCode: state.referenceCode,
      errorMessage: state.errorMessage,
      partyOneSignature: null,
      partyOneName: null,
      partyOneDate: null,
      partyTwoSignature: state.partyTwoSignature,
      partyTwoName: state.partyTwoName,
      partyTwoDate: state.partyTwoDate,
    ));
  }

  void clearPartyTwoSignature() {
    emit(WizardState(
      step: state.step,
      selectedCountry: state.selectedCountry,
      selectedContractType: state.selectedContractType,
      formData: state.formData,
      electronicSignature: state.electronicSignature,
      isGenerating: state.isGenerating,
      isSuccess: state.isSuccess,
      disclaimerAccepted: state.disclaimerAccepted,
      referenceCode: state.referenceCode,
      errorMessage: state.errorMessage,
      partyOneSignature: state.partyOneSignature,
      partyOneName: state.partyOneName,
      partyOneDate: state.partyOneDate,
      partyTwoSignature: null,
      partyTwoName: null,
      partyTwoDate: null,
    ));
  }

  void resetWizard() {
    emit(const WizardState());
  }
}

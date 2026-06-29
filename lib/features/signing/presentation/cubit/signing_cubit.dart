import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arab_contracts/features/signing/data/models/contract_invitation_model.dart';
import 'package:arab_contracts/features/signing/data/models/contract_signing_status.dart';
import 'package:arab_contracts/features/signing/data/models/signature_model.dart';
import 'package:arab_contracts/features/signing/data/models/signing_contract_model.dart';
import 'package:arab_contracts/features/signing/presentation/cubit/signing_state.dart';

/// Manages the entire contract signing lifecycle.
///
/// The cubit drives the state machine:
/// [SigningInitial] → [SigningReviewing] → [SigningFirstParty]
///   → [SigningSharing] → [SigningSecondPartyReview]
///   → [SigningSecondParty] → [SigningCompleted]
class SigningCubit extends Cubit<SigningState> {
  // TODO: Inject SigningRepository here when backend is ready:
  // final SigningRepository _repository;
  // SigningCubit(this._repository) : super(const SigningInitial());

  SigningCubit() : super(const SigningInitial());

  /// Sets up the sharing state directly after a contract is created in the wizard
  /// and the creator (first party) has signed.
  void initializeWithFirstPartySignature({
    required SigningContractModel contract,
    required SignatureModel signature,
  }) {
    final updatedContract = contract.copyWith(
      signingStatus: ContractSigningStatus.signedByParty1,
      firstPartySignature: signature,
    );
    final placeholderInvitation = ContractInvitationModel(
      contractReferenceCode: updatedContract.referenceCode,
    );
    emit(SigningSharing(
      contract: updatedContract,
      invitation: placeholderInvitation,
      isGeneratingLink: false,
    ));
  }

  // ────────────────────────────────────────────────────────────────────────────
  // Step 1 — Load contract for review (First Party)
  // ────────────────────────────────────────────────────────────────────────────

  /// Loads a [SigningContractModel] and navigates to the review step.
  /// Called from ContractDetailsView when the user taps "بدء التوقيع".
  void startReview(SigningContractModel contract) {
    emit(SigningReviewing(
      contract: contract.copyWith(
        signingStatus: ContractSigningStatus.awaitingSignature1,
      ),
    ));
  }

  // ────────────────────────────────────────────────────────────────────────────
  // Step 2 — First party proceeds to signature
  // ────────────────────────────────────────────────────────────────────────────

  /// Moves to the first party signature capture screen.
  void proceedToFirstPartySignature() {
    final current = state;
    if (current is! SigningReviewing) return;
    emit(SigningFirstParty(contract: current.contract));
  }

  // ────────────────────────────────────────────────────────────────────────────
  // Step 3 — Save first party signature and move to sharing
  // ────────────────────────────────────────────────────────────────────────────

  /// Stores the first party's signature locally and transitions to sharing.
  ///
  /// TODO: When backend is ready, call:
  ///   await _repository.uploadFirstPartySignature(contract.referenceCode, signature);
  /// Then call:
  ///   final invitation = await _repository.generateInvitationLink(contract.referenceCode);
  /// Instead of using an empty [ContractInvitationModel].
  Future<void> saveFirstPartySignature(SignatureModel signature) async {
    final current = state;
    if (current is! SigningFirstParty) return;

    final updatedContract = current.contract.copyWith(
      signingStatus: ContractSigningStatus.signedByParty1,
      firstPartySignature: signature,
    );

    // TODO: Upload signature to backend here
    // TODO: Generate invitation link from backend here
    // For now, create a placeholder invitation (no link yet)
    final placeholderInvitation = ContractInvitationModel(
      contractReferenceCode: updatedContract.referenceCode,
      // invitationToken and invitationLink remain null until backend provides them
    );

    emit(SigningSharing(
      contract: updatedContract,
      invitation: placeholderInvitation,
      isGeneratingLink: false,
    ));
  }

  // ────────────────────────────────────────────────────────────────────────────
  // Step 4 — Second party opens contract via invitation link
  // ────────────────────────────────────────────────────────────────────────────

  /// Called when the second party opens the app via the invitation link.
  ///
  /// TODO: When backend is ready, call:
  ///   final contract = await _repository.validateInvitationToken(token);
  /// And pass the result here.
  void openContractAsSecondParty(SigningContractModel contract) {
    emit(SigningSecondPartyReview(
      contract: contract.copyWith(
        signingStatus: ContractSigningStatus.awaitingSignature2,
      ),
    ));
  }

  // ────────────────────────────────────────────────────────────────────────────
  // Step 5 — Second party proceeds to signature
  // ────────────────────────────────────────────────────────────────────────────

  /// Moves to the second party signature capture screen.
  void proceedToSecondPartySignature() {
    final current = state;
    if (current is! SigningSecondPartyReview) return;
    emit(SigningSecondParty(contract: current.contract));
  }

  // ────────────────────────────────────────────────────────────────────────────
  // Step 6 — Save second party signature and complete
  // ────────────────────────────────────────────────────────────────────────────

  /// Stores the second party's signature and marks the contract as completed.
  ///
  /// TODO: When backend is ready, call:
  ///   await _repository.uploadSecondPartySignature(contract.referenceCode, signature);
  ///   await _repository.completeContract(contract.referenceCode);
  Future<void> saveSecondPartySignature(SignatureModel signature) async {
    final current = state;
    if (current is! SigningSecondParty) return;

    final completedContract = current.contract.copyWith(
      signingStatus: ContractSigningStatus.completed,
      secondPartySignature: signature,
      completedAt: DateTime.now(),
    );

    // TODO: Upload second party signature to backend
    // TODO: Complete the contract on backend
    // TODO: Trigger final PDF generation on backend

    emit(SigningCompleted(contract: completedContract));
  }

  // ────────────────────────────────────────────────────────────────────────────
  // Utility
  // ────────────────────────────────────────────────────────────────────────────

  /// Resets the cubit to initial state (e.g., after returning to dashboard).
  void reset() {
    emit(const SigningInitial());
  }
}

import 'package:arab_contracts/features/signing/data/models/contract_invitation_model.dart';
import 'package:arab_contracts/features/signing/data/models/signing_contract_model.dart';

/// Base class for all signing flow states.
abstract class SigningState {
  const SigningState();
}

/// Initial state — no contract loaded yet.
class SigningInitial extends SigningState {
  const SigningInitial();
}

/// A contract has been loaded and the first party is reviewing it.
class SigningReviewing extends SigningState {
  final SigningContractModel contract;
  const SigningReviewing({required this.contract});
}

/// First party is in the signature capture step.
class SigningFirstParty extends SigningState {
  final SigningContractModel contract;
  const SigningFirstParty({required this.contract});
}

/// First party signed; the invitation link is being prepared.
/// [isGeneratingLink] = true while waiting for backend to generate link.
class SigningSharing extends SigningState {
  final SigningContractModel contract;
  final ContractInvitationModel invitation;
  final bool isGeneratingLink;
  const SigningSharing({
    required this.contract,
    required this.invitation,
    this.isGeneratingLink = false,
  });
}

/// Second party is reviewing the contract (via invitation link).
class SigningSecondPartyReview extends SigningState {
  final SigningContractModel contract;
  const SigningSecondPartyReview({required this.contract});
}

/// Second party is in the signature capture step.
class SigningSecondParty extends SigningState {
  final SigningContractModel contract;
  const SigningSecondParty({required this.contract});
}

/// Both parties have signed; the contract is complete.
class SigningCompleted extends SigningState {
  final SigningContractModel contract;
  const SigningCompleted({required this.contract});
}

/// A signing operation failed.
class SigningError extends SigningState {
  final String message;
  final SigningContractModel? contract; // optional — to allow retry
  const SigningError({required this.message, this.contract});
}

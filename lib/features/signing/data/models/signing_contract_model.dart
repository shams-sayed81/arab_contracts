import 'package:arab_contracts/features/signing/data/models/contract_signing_status.dart';
import 'package:arab_contracts/features/signing/data/models/contract_invitation_model.dart';
import 'package:arab_contracts/features/signing/data/models/signature_model.dart';

/// A rich contract model that carries all data needed for the signing flow.
/// Extends the basic contract data with signing lifecycle state.
class SigningContractModel {
  // ── Core Identity ──────────────────────────────────────────────────────────
  final String referenceCode;
  final String title;
  final String type; // 'rent' | 'services'
  final String country;
  final String createdDate;

  // ── Parties ────────────────────────────────────────────────────────────────
  final String partyOneName;
  final String partyOneId;
  final String partyTwoName;
  final String partyTwoId;

  // ── Form Data (clauses source) ─────────────────────────────────────────────
  final Map<String, String> formData;

  // ── Signing State ──────────────────────────────────────────────────────────
  final ContractSigningStatus signingStatus;

  /// Signature captured from the first party locally
  final SignatureModel? firstPartySignature;

  /// Signature captured from the second party locally
  final SignatureModel? secondPartySignature;

  // ── Invitation (Backend) ───────────────────────────────────────────────────
  /// Populated after backend generates the secure link
  final ContractInvitationModel? invitation;

  // ── Completion ─────────────────────────────────────────────────────────────
  /// Set by backend when both parties have signed
  final DateTime? completedAt;

  // TODO: Backend — final String? finalPdfUrl; // URL of the locked, signed PDF

  const SigningContractModel({
    required this.referenceCode,
    required this.title,
    required this.type,
    required this.country,
    required this.createdDate,
    required this.partyOneName,
    required this.partyOneId,
    required this.partyTwoName,
    required this.partyTwoId,
    required this.formData,
    this.signingStatus = ContractSigningStatus.draft,
    this.firstPartySignature,
    this.secondPartySignature,
    this.invitation,
    this.completedAt,
  });

  bool get isCompleted => signingStatus == ContractSigningStatus.completed;
  bool get firstPartySigned => firstPartySignature != null;
  bool get secondPartySigned => secondPartySignature != null;
  bool get isServices => type == 'services';

  SigningContractModel copyWith({
    ContractSigningStatus? signingStatus,
    SignatureModel? firstPartySignature,
    SignatureModel? secondPartySignature,
    ContractInvitationModel? invitation,
    DateTime? completedAt,
  }) {
    return SigningContractModel(
      referenceCode: referenceCode,
      title: title,
      type: type,
      country: country,
      createdDate: createdDate,
      partyOneName: partyOneName,
      partyOneId: partyOneId,
      partyTwoName: partyTwoName,
      partyTwoId: partyTwoId,
      formData: formData,
      signingStatus: signingStatus ?? this.signingStatus,
      firstPartySignature: firstPartySignature ?? this.firstPartySignature,
      secondPartySignature: secondPartySignature ?? this.secondPartySignature,
      invitation: invitation ?? this.invitation,
      completedAt: completedAt ?? this.completedAt,
    );
  }
}

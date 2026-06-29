import 'dart:typed_data';
import 'package:arab_contracts/features/signing/data/models/contract_invitation_model.dart';
import 'package:arab_contracts/features/signing/data/models/signature_model.dart';
import 'package:arab_contracts/features/signing/data/models/signing_contract_model.dart';

/// Abstract interface for all signing-related backend operations.
///
/// This repository defines the contract between the presentation layer
/// and the data/network layer. All methods that require backend are
/// marked with TODO comments.
///
/// When the backend is ready, create a concrete implementation:
/// `SigningRepositoryImpl implements SigningRepository`
abstract class SigningRepository {
  // ────────────────────────────────────────────────────────────────────────────
  // TODO: Implement these methods in SigningRepositoryImpl when backend is ready
  // ────────────────────────────────────────────────────────────────────────────

  /// TODO: Load a contract by ID from the backend.
  /// Used when navigating from a notification or dashboard.
  Future<SigningContractModel> loadContractById(String contractId);

  /// TODO: Upload the first party's handwritten signature to the backend.
  /// The backend should:
  ///   1. Accept the PNG bytes
  ///   2. Store securely with metadata (IP, timestamp, device)
  ///   3. Return confirmation
  Future<void> uploadFirstPartySignature(
    String contractReferenceCode,
    SignatureModel signature,
  );

  /// TODO: Request the backend to generate a secure, expiring invitation link
  /// for the second party to review and sign the contract.
  /// The backend should:
  ///   1. Verify first party signature exists
  ///   2. Generate a cryptographic token
  ///   3. Return the full shareable URL + expiry
  Future<ContractInvitationModel> generateInvitationLink(
    String contractReferenceCode,
  );

  /// TODO: Validate the invitation token from a deep link or URL.
  /// The backend should:
  ///   1. Verify token authenticity and expiry
  ///   2. Return the full contract data for the second party to review
  Future<SigningContractModel> validateInvitationToken(String token);

  /// TODO: Upload the second party's handwritten signature to the backend.
  /// Same flow as uploadFirstPartySignature but for party two.
  Future<void> uploadSecondPartySignature(
    String contractReferenceCode,
    SignatureModel signature,
  );

  /// TODO: Mark the contract as fully completed on the backend.
  /// The backend should:
  ///   1. Verify both signatures exist
  ///   2. Lock the contract content
  ///   3. Generate the final legally-binding PDF
  ///   4. Notify both parties
  Future<void> completeContract(String contractReferenceCode);

  /// TODO: Request the final signed PDF from the backend.
  /// Returns raw bytes of the locked, immutable signed PDF document.
  Future<Uint8List> generateFinalSignedPdf(String contractReferenceCode);
}

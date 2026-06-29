import 'dart:typed_data';

/// Represents a handwritten signature captured locally.
/// When backend integration is ready, [signatureBytes] will be uploaded
/// and the returned URL stored server-side.
class SignatureModel {
  /// Raw PNG bytes of the drawn signature
  final Uint8List signatureBytes;

  /// Full name of the signer as entered by the user
  final String signerName;

  /// Date string formatted as yyyy/MM/dd
  final String signDate;

  /// Timestamp of when the signature was captured locally
  final DateTime capturedAt;

  // TODO: Backend fields — populated after upload
  // final String? signatureUrl;   // URL returned by backend after upload
  // final String? ipAddress;      // Captured by backend at signing time
  // final String? deviceFingerprint; // Captured by backend for legal proof

  const SignatureModel({
    required this.signatureBytes,
    required this.signerName,
    required this.signDate,
    required this.capturedAt,
  });

  SignatureModel copyWith({
    Uint8List? signatureBytes,
    String? signerName,
    String? signDate,
    DateTime? capturedAt,
  }) {
    return SignatureModel(
      signatureBytes: signatureBytes ?? this.signatureBytes,
      signerName: signerName ?? this.signerName,
      signDate: signDate ?? this.signDate,
      capturedAt: capturedAt ?? this.capturedAt,
    );
  }
}

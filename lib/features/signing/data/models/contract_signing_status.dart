/// Represents the lifecycle status of a contract signing session.
/// Each value maps directly to a backend contract state.
enum ContractSigningStatus {
  /// Contract created but review not yet started
  draft,

  /// First party is reviewing or has been invited to sign
  awaitingSignature1,

  /// First party has signed; waiting for second party
  signedByParty1,

  /// Second party is reviewing or has been invited to sign
  awaitingSignature2,

  /// Both parties have signed; contract is legally complete
  completed,

  /// Contract signing was cancelled by either party
  cancelled,
}

/// Extension for display labels (Arabic)
extension ContractSigningStatusLabel on ContractSigningStatus {
  String get arabicLabel {
    switch (this) {
      case ContractSigningStatus.draft:
        return 'مسودة';
      case ContractSigningStatus.awaitingSignature1:
        return 'في انتظار توقيع الطرف الأول';
      case ContractSigningStatus.signedByParty1:
        return 'في انتظار توقيع الطرف الثاني';
      case ContractSigningStatus.awaitingSignature2:
        return 'مُرسَل للطرف الثاني';
      case ContractSigningStatus.completed:
        return 'مكتمل';
      case ContractSigningStatus.cancelled:
        return 'ملغي';
    }
  }

  bool get isComplete => this == ContractSigningStatus.completed;
  bool get isPending => this == ContractSigningStatus.signedByParty1 || this == ContractSigningStatus.awaitingSignature2;
}

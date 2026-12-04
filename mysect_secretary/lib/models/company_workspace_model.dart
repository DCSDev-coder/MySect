enum StampingStatus {
  draft,
  submittedOnPortal,
  stampedAndSent,
}

enum ResolutionStatus {
  drafted,
  sentForSigning,
  signed,
  filedWithSsm,
}

enum SoaEntryType {
  credit, // + Payment received / Top-up
  debit,  // - Fee / Disbursement / Stamping / SSM charge
}

class StampingRecord {
  final String id;
  final String companyName;
  final String title;
  final String portalRefNo;
  final StampingStatus status;
  final String? fileName;
  final DateTime updatedAt;
  final String? notes;

  const StampingRecord({
    required this.id,
    required this.companyName,
    required this.title,
    required this.portalRefNo,
    required this.status,
    this.fileName,
    required this.updatedAt,
    this.notes,
  });

  StampingRecord copyWith({
    String? title,
    String? portalRefNo,
    StampingStatus? status,
    String? fileName,
    DateTime? updatedAt,
    String? notes,
  }) {
    return StampingRecord(
      id: id,
      companyName: companyName,
      title: title ?? this.title,
      portalRefNo: portalRefNo ?? this.portalRefNo,
      status: status ?? this.status,
      fileName: fileName ?? this.fileName,
      updatedAt: updatedAt ?? this.updatedAt,
      notes: notes ?? this.notes,
    );
  }
}

class ResolutionRecord {
  final String id;
  final String companyName;
  final String title;
  final String resolutionType; // Board Resolution | Members' Resolution
  final String referenceNo;
  final ResolutionStatus status;
  final DateTime resolutionDate;

  const ResolutionRecord({
    required this.id,
    required this.companyName,
    required this.title,
    required this.resolutionType,
    required this.referenceNo,
    required this.status,
    required this.resolutionDate,
  });

  ResolutionRecord copyWith({
    String? title,
    String? resolutionType,
    String? referenceNo,
    ResolutionStatus? status,
    DateTime? resolutionDate,
  }) {
    return ResolutionRecord(
      id: id,
      companyName: companyName,
      title: title ?? this.title,
      resolutionType: resolutionType ?? this.resolutionType,
      referenceNo: referenceNo ?? this.referenceNo,
      status: status ?? this.status,
      resolutionDate: resolutionDate ?? this.resolutionDate,
    );
  }
}

class SoaTransaction {
  final String id;
  final String companyName;
  final DateTime date;
  final String description;
  final SoaEntryType type;
  final double amount;
  final String receiptNo;
  final String? receiptFileName;
  final String recordedBy;

  const SoaTransaction({
    required this.id,
    required this.companyName,
    required this.date,
    required this.description,
    required this.type,
    required this.amount,
    required this.receiptNo,
    this.receiptFileName,
    required this.recordedBy,
  });
}

class NewCompanyRegistration {
  final String id;
  final String proposedName;
  final String ssmNo;
  final String entityType;
  final String directorEmail;
  final String registrationLink;
  final DateTime sentAt;
  final DateTime expiresAt;
  final String status; // Link Sent | Pending Approval | Approved | Rejected

  const NewCompanyRegistration({
    required this.id,
    required this.proposedName,
    this.ssmNo = 'Pending SSM',
    this.entityType = 'Sdn. Bhd.',
    required this.directorEmail,
    required this.registrationLink,
    required this.sentAt,
    required this.expiresAt,
    this.status = 'Link Sent',
  });

  NewCompanyRegistration copyWith({
    String? id,
    String? proposedName,
    String? ssmNo,
    String? entityType,
    String? directorEmail,
    String? registrationLink,
    DateTime? sentAt,
    DateTime? expiresAt,
    String? status,
  }) {
    return NewCompanyRegistration(
      id: id ?? this.id,
      proposedName: proposedName ?? this.proposedName,
      ssmNo: ssmNo ?? this.ssmNo,
      entityType: entityType ?? this.entityType,
      directorEmail: directorEmail ?? this.directorEmail,
      registrationLink: registrationLink ?? this.registrationLink,
      sentAt: sentAt ?? this.sentAt,
      expiresAt: expiresAt ?? this.expiresAt,
      status: status ?? this.status,
    );
  }
}

class SecretaryDocument {
  final String id;
  final String title;
  final String category;
  final String fileName;
  final DateTime uploadedAt;
  final String? lastForwardedTo;

  const SecretaryDocument({
    required this.id,
    required this.title,
    required this.category,
    required this.fileName,
    required this.uploadedAt,
    this.lastForwardedTo,
  });

  SecretaryDocument copyWith({
    String? title,
    String? category,
    String? fileName,
    DateTime? uploadedAt,
    String? lastForwardedTo,
  }) {
    return SecretaryDocument(
      id: id,
      title: title ?? this.title,
      category: category ?? this.category,
      fileName: fileName ?? this.fileName,
      uploadedAt: uploadedAt ?? this.uploadedAt,
      lastForwardedTo: lastForwardedTo ?? this.lastForwardedTo,
    );
  }
}

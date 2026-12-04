import 'package:flutter/foundation.dart';
import '../models/company_workspace_model.dart';

class CompanyWorkspaceService extends ChangeNotifier {
  static final CompanyWorkspaceService _instance =
      CompanyWorkspaceService._internal();
  static CompanyWorkspaceService get instance => _instance;

  CompanyWorkspaceService._internal() {
    _seedInitialData();
  }

  final List<StampingRecord> _stampingRecords = [];
  final List<ResolutionRecord> _resolutions = [];
  final List<SoaTransaction> _soaTransactions = [];
  final List<NewCompanyRegistration> _newCompanyRegistrations = [];
  final List<SecretaryDocument> _secretaryDocuments = [];

  // Secretary PIN account state (in-memory for prototype; backend-hashed in prod)
  String _secretaryPin = '1234';
  bool _isPinUnlocked = false;
  String _vaultMode = 'Documents'; // Documents | New Company

  bool get isPinUnlocked => _isPinUnlocked;
  String get vaultMode => _vaultMode;

  void setVaultMode(String mode) {
    if (_vaultMode != mode) {
      _vaultMode = mode;
      notifyListeners();
    }
  }

  bool verifyPin(String pin) {
    if (pin.trim() == _secretaryPin) {
      _isPinUnlocked = true;
      notifyListeners();
      return true;
    }
    return false;
  }

  void lockPin() {
    if (_isPinUnlocked) {
      _isPinUnlocked = false;
      notifyListeners();
    }
  }

  void updatePin(String newPin) {
    if (newPin.trim().length >= 4) {
      _secretaryPin = newPin.trim();
      notifyListeners();
    }
  }

  // --- Stamping ---
  List<StampingRecord> getStampingForCompany(String companyName) {
    return _stampingRecords
        .where((r) => r.companyName.toLowerCase() == companyName.toLowerCase())
        .toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  }

  void addStampingRecord({
    required String companyName,
    required String title,
    required String portalRefNo,
    required StampingStatus status,
    String? fileName,
    String? notes,
  }) {
    _stampingRecords.insert(
      0,
      StampingRecord(
        id: 'stp-${DateTime.now().millisecondsSinceEpoch}',
        companyName: companyName,
        title: title,
        portalRefNo: portalRefNo,
        status: status,
        fileName: fileName,
        updatedAt: DateTime.now(),
        notes: notes,
      ),
    );
    notifyListeners();
  }

  void markStampingSentToClient(String id, {String? fileName}) {
    final idx = _stampingRecords.indexWhere((r) => r.id == id);
    if (idx != -1) {
      _stampingRecords[idx] = _stampingRecords[idx].copyWith(
        status: StampingStatus.stampedAndSent,
        fileName: fileName ?? _stampingRecords[idx].fileName ?? 'Stamped_Certificate.pdf',
        updatedAt: DateTime.now(),
      );
      notifyListeners();
    }
  }

  // --- Resolutions ---
  List<ResolutionRecord> getResolutionsForCompany(String companyName) {
    return _resolutions
        .where((r) => r.companyName.toLowerCase() == companyName.toLowerCase())
        .toList()
      ..sort((a, b) => b.resolutionDate.compareTo(a.resolutionDate));
  }

  void addResolution({
    required String companyName,
    required String title,
    required String resolutionType,
    required String referenceNo,
    required ResolutionStatus status,
    DateTime? resolutionDate,
  }) {
    _resolutions.insert(
      0,
      ResolutionRecord(
        id: 'res-${DateTime.now().millisecondsSinceEpoch}',
        companyName: companyName,
        title: title,
        resolutionType: resolutionType,
        referenceNo: referenceNo,
        status: status,
        resolutionDate: resolutionDate ?? DateTime.now(),
      ),
    );
    notifyListeners();
  }

  void updateResolutionStatus(String id, ResolutionStatus nextStatus) {
    final idx = _resolutions.indexWhere((r) => r.id == id);
    if (idx != -1) {
      _resolutions[idx] = _resolutions[idx].copyWith(status: nextStatus);
      notifyListeners();
    }
  }

  // --- SOA (Statement of Account) ---
  List<SoaTransaction> getSoaForCompany(String companyName) {
    return _soaTransactions
        .where((t) => t.companyName.toLowerCase() == companyName.toLowerCase())
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  double getSoaBalance(String companyName) {
    final txns = getSoaForCompany(companyName);
    double balance = 0.0;
    for (final t in txns) {
      if (t.type == SoaEntryType.credit) {
        balance += t.amount;
      } else {
        balance -= t.amount;
      }
    }
    return balance;
  }

  void addSoaTransaction({
    required String companyName,
    required String description,
    required SoaEntryType type,
    required double amount,
    required String receiptNo,
    String? receiptFileName,
    String recordedBy = 'Licensed Secretary',
  }) {
    _soaTransactions.insert(
      0,
      SoaTransaction(
        id: 'soa-${DateTime.now().millisecondsSinceEpoch}',
        companyName: companyName,
        date: DateTime.now(),
        description: description,
        type: type,
        amount: amount,
        receiptNo: receiptNo,
        receiptFileName: receiptFileName ?? 'Receipt_$receiptNo.pdf',
        recordedBy: recordedBy,
      ),
    );
    notifyListeners();
  }

  // --- New Company Registration Links ---
  List<NewCompanyRegistration> get newCompanyRegistrations =>
      List.unmodifiable(_newCompanyRegistrations);

  NewCompanyRegistration sendNewCompanyRegistrationLink({
    required String proposedName,
    required String directorEmail,
  }) {
    final now = DateTime.now();
    final token = (now.millisecondsSinceEpoch % 1000000).toString().padLeft(6, '0');
    final reg = NewCompanyRegistration(
      id: 'newco-${now.millisecondsSinceEpoch}',
      proposedName: proposedName,
      directorEmail: directorEmail,
      registrationLink: 'https://mysect.my/register/$token',
      sentAt: now,
      expiresAt: now.add(const Duration(hours: 48)),
      status: 'Link Sent',
    );
    _newCompanyRegistrations.insert(0, reg);
    notifyListeners();
    return reg;
  }

  // --- Secretary Documents (Reusable / Forwardable to Clients) ---
  List<SecretaryDocument> get secretaryDocuments =>
      List.unmodifiable(_secretaryDocuments);

  void addSecretaryDocument({
    required String title,
    required String category,
    required String fileName,
  }) {
    _secretaryDocuments.insert(
      0,
      SecretaryDocument(
        id: 'secdoc-${DateTime.now().millisecondsSinceEpoch}',
        title: title,
        category: category,
        fileName: fileName,
        uploadedAt: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  void forwardSecretaryDocumentToClient(String docId, String companyName) {
    final idx = _secretaryDocuments.indexWhere((d) => d.id == docId);
    if (idx != -1) {
      _secretaryDocuments[idx] = _secretaryDocuments[idx].copyWith(
        lastForwardedTo: companyName,
      );
      notifyListeners();
    }
  }

  void deleteSecretaryDocument(String docId) {
    _secretaryDocuments.removeWhere((d) => d.id == docId);
    notifyListeners();
  }

  void _seedInitialData() {
    final now = DateTime.now();
    _stampingRecords.addAll([
      StampingRecord(
        id: 'stp-1',
        companyName: 'Data Center Solutions Sdn Bhd',
        title: 'Share Transfer Form (Form 32A) Stamping',
        portalRefNo: 'STAMPS-2026-88412',
        status: StampingStatus.stampedAndSent,
        fileName: 'STAMPS_Cert_88412.pdf',
        updatedAt: now.subtract(const Duration(days: 2)),
        notes: 'Stamped via LHDN STAMPS and delivered to director.',
      ),
      StampingRecord(
        id: 'stp-2',
        companyName: 'Data Center Solutions Sdn Bhd',
        title: 'Tenancy Agreement Stamping',
        portalRefNo: 'STAMPS-2026-90125',
        status: StampingStatus.submittedOnPortal,
        updatedAt: now.subtract(const Duration(hours: 5)),
        notes: 'Awaiting stamp certificate download from portal.',
      ),
    ]);

    _resolutions.addAll([
      ResolutionRecord(
        id: 'res-1',
        companyName: 'Data Center Solutions Sdn Bhd',
        title: 'Opening of Corporate Maybank Account',
        resolutionType: 'Board Resolution',
        referenceNo: 'BR/2026/004',
        status: ResolutionStatus.signed,
        resolutionDate: now.subtract(const Duration(days: 10)),
      ),
      ResolutionRecord(
        id: 'res-2',
        companyName: 'Data Center Solutions Sdn Bhd',
        title: 'Appointment of Additional Director',
        resolutionType: "Members' Resolution",
        referenceNo: 'MR/2026/002',
        status: ResolutionStatus.sentForSigning,
        resolutionDate: now.subtract(const Duration(days: 3)),
      ),
    ]);

    _soaTransactions.addAll([
      SoaTransaction(
        id: 'soa-1',
        companyName: 'Data Center Solutions Sdn Bhd',
        date: now.subtract(const Duration(days: 15)),
        description: 'Retainer & Statutory Deposit',
        type: SoaEntryType.credit,
        amount: 2000.00,
        receiptNo: 'RESIT-2026-101',
        receiptFileName: 'RESIT-2026-101.pdf',
        recordedBy: 'Secretary Admin',
      ),
      SoaTransaction(
        id: 'soa-2',
        companyName: 'Data Center Solutions Sdn Bhd',
        date: now.subtract(const Duration(days: 8)),
        description: 'SSM Annual Return Lodgement Fee',
        type: SoaEntryType.debit,
        amount: 350.00,
        receiptNo: 'RESIT-2026-114',
        receiptFileName: 'SSM_Receipt_114.pdf',
        recordedBy: 'Secretary Admin',
      ),
      SoaTransaction(
        id: 'soa-3',
        companyName: 'Data Center Solutions Sdn Bhd',
        date: now.subtract(const Duration(days: 2)),
        description: 'LHDN Stamping Duty (Form 32A)',
        type: SoaEntryType.debit,
        amount: 120.00,
        receiptNo: 'RESIT-2026-129',
        receiptFileName: 'STAMPS_Receipt_129.pdf',
        recordedBy: 'Secretary Admin',
      ),
    ]);

    _secretaryDocuments.addAll([
      SecretaryDocument(
        id: 'secdoc-1',
        title: 'Board Resolution — Bank Account Opening',
        category: 'Resolution',
        fileName: 'Board_Resolution_Bank_Template.pdf',
        uploadedAt: now.subtract(const Duration(days: 5)),
      ),
      SecretaryDocument(
        id: 'secdoc-2',
        title: 'Section 68 Annual Return Checklist',
        category: 'SSM Statutory',
        fileName: 'SSM_Sec68_Checklist_2026.pdf',
        uploadedAt: now.subtract(const Duration(days: 12)),
      ),
      SecretaryDocument(
        id: 'secdoc-3',
        title: 'Form 48A Director Declaration',
        category: 'Corporate',
        fileName: 'Form_48A_Declaration.pdf',
        uploadedAt: now.subtract(const Duration(days: 20)),
      ),
    ]);
  }
}

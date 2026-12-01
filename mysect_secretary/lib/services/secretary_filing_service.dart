import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

import '../models/ssm_filing_model.dart';

class SecretaryFilingService extends ChangeNotifier {
  static final SecretaryFilingService _instance =
      SecretaryFilingService._internal();
  static SecretaryFilingService get instance => _instance;

  SecretaryFilingService._internal() {
    _initDefaultFilings();
    syncFromBackend();
  }

  List<SsmFiling> _filings = [];
  bool _isSyncing = false;

  List<SsmFiling> get filings => List.unmodifiable(_filings);
  bool get isSyncing => _isSyncing;

  int get waitingReviewCount => _filings
      .where((f) => f.status == SsmFilingStatus.waitingSecretaryReview)
      .length;
  int get repliedCount =>
      _filings.where((f) => f.status == SsmFilingStatus.secretaryReplied).length;
  int get waitingApprovalCount => _filings
      .where((f) => f.status == SsmFilingStatus.waitingClientApproval)
      .length;
  int get lodgedCount =>
      _filings.where((f) => f.status == SsmFilingStatus.lodgedToSsm).length;
  int get completedCount =>
      _filings.where((f) => f.status == SsmFilingStatus.completed).length;
  int get stampingPendingCount => _filings
      .where(
        (f) =>
            f.hasStamping &&
            (f.stampingStatus == null ||
                !f.stampingStatus!.toLowerCase().contains('endorsed')),
      )
      .length;

  /// Filings that need immediate secretary attention (awaiting review or client replied)
  int get actionRequiredCount => waitingReviewCount;

  SsmFiling? getFilingById(String id) {
    final matches = _filings.where((f) => f.id == id);
    return matches.isNotEmpty ? matches.first : null;
  }

  SsmFiling? getFilingByRefOrCompany(String refNo, String companyName) {
    if (refNo.isNotEmpty) {
      final match = _filings.where(
        (f) => f.referenceNo.toLowerCase().trim() == refNo.toLowerCase().trim(),
      );
      if (match.isNotEmpty) return match.first;
    }
    final compMatch = _filings.where(
      (f) =>
          f.companyName.toLowerCase().trim() ==
          companyName.toLowerCase().trim(),
    );
    if (compMatch.isNotEmpty) return compMatch.first;
    return null;
  }

  void _initDefaultFilings() {
    _filings = [
      SsmFiling(
        id: 'SSM-01',
        referenceNo: 'SSM/S68/2026/04812',
        companyId: 'comp-01',
        companyName: 'Data Center Specialists Sdn Bhd (M)',
        companySsmNo: '202101039281 (1429581-X)',
        assignedSecretary: 'Lim Mei Ling (MIA)',
        assignedFirmName: 'SectPro Corporate Services Sdn Bhd',
        filingType: 'Section 68 Annual Return',
        title: 'Section 68 Annual Return Lodgement 2026',
        description: 'Annual Return submission with unaudited management accounts and audited director report for statutory filing.',
        submittedDate: DateTime(2026, 10, 20, 14, 30),
        deadline: '2026-11-14',
        status: SsmFilingStatus.waitingSecretaryReview,
        attachedFiles: [
          'DCS_Management_Accounts_FY2026.pdf (2.4 MB)',
          'Director_Declaration_Form.pdf (850 KB)',
          'Bank_Statement_Confirmation.pdf (1.1 MB)',
        ],
        hasStamping: true,
        stampingCategory: 'Share Transfer / Statutory Instrument',
        stampingFee: 45.0,
        stampingStatus: 'Pending LHDN Endorsement',
        stampingPaymentStatus: 'Paid (FPX)',
        totalPaymentAmount: 245.0,
        messages: [],
        timeline: [
          const SsmTimelineStep(
            title: 'File Submitted to Secretary',
            description:
                'Uploaded management accounts and statutory declarations.',
            timestamp: '20 Oct 2026, 2:30 PM',
            isCompleted: true,
          ),
          const SsmTimelineStep(
            title: 'Waiting for Secretary Review',
            description:
                'Assigned to Lim Mei Ling (MIA) at SectPro Corporate Services.',
            timestamp: 'In Progress',
            isCompleted: false,
            isCurrent: true,
          ),
          const SsmTimelineStep(
            title: 'Secretary Preparation & Customer Approval',
            description:
                'Drafting Section 68 e-Filing schedule and resolution.',
            timestamp: 'Pending review',
            isCompleted: false,
          ),
          const SsmTimelineStep(
            title: 'Submitted to SSM',
            description:
                'Official submission to Suruhanjaya Syarikat Malaysia.',
            timestamp: 'Scheduled',
            isCompleted: false,
          ),
        ],
      ),
      SsmFiling(
        id: 'SSM-02',
        referenceNo: 'SSM/S58/2026/01192',
        companyId: 'comp-01',
        companyName: 'Data Center Specialists Sdn Bhd (M)',
        companySsmNo: '202101039281 (1429581-X)',
        assignedSecretary: 'Lim Mei Ling (MIA)',
        assignedFirmName: 'SectPro Corporate Services Sdn Bhd',
        filingType: 'Section 58 Notice of Director Change',
        title: 'Section 58 Notice of Appointment of Director',
        description:
            'Appointment of new Non-Executive Director (Dato Adam Bin Hamzah).',
        submittedDate: DateTime(2026, 10, 18, 10, 0),
        deadline: '2026-10-31',
        status: SsmFilingStatus.secretaryReplied,
        attachedFiles: [
          'Dato_Adam_Profile_Resume.pdf (1.2 MB)',
          'Draft_Board_Resolution_Director.docx (420 KB)',
        ],
        messages: [
          const SsmMessage(
            id: 'msg-ssm02-1',
            senderName: 'Adam Bin Hamzah',
            senderRole: 'Managing Director (Client)',
            text:
                'Submitted Dato Adam appointment details for Section 58 lodgement.',
            time: '18 Oct, 10:00 AM',
            isFromSecretary: false,
          ),
          const SsmMessage(
            id: 'msg-ssm02-2',
            senderName: 'Lim Mei Ling (MIA)',
            senderRole: 'Licensed Corporate Secretary',
            text:
                'Hi Dato Adam, please upload the signed Form 48A (Declaration by a Person Before Appointment as Director) and a clearer copy of the NRIC under Section 201.',
            time: '19 Oct, 11:20 AM',
            isFromSecretary: true,
          ),
        ],
        timeline: [
          const SsmTimelineStep(
            title: 'File Submitted to Secretary',
            description: 'Uploaded appointment documentation.',
            timestamp: '18 Oct 2026, 10:00 AM',
            isCompleted: true,
          ),
          const SsmTimelineStep(
            title: 'Waiting for Secretary Review',
            description: 'Verified by Lim Mei Ling (MIA).',
            timestamp: '19 Oct 2026, 11:20 AM',
            isCompleted: true,
          ),
          const SsmTimelineStep(
            title: 'Clarification & Form 48A Requested',
            description:
                'Requested Form 48A and clear NRIC scan under Section 201.',
            timestamp: 'In Progress',
            isCompleted: false,
            isCurrent: true,
          ),
          const SsmTimelineStep(
            title: 'Submitted to SSM',
            description: 'Pending document resolution from client.',
            timestamp: 'Pending',
            isCompleted: false,
          ),
        ],
      ),
      SsmFiling(
        id: 'SSM-03',
        referenceNo: 'SSM/S46/2026/00731',
        companyId: 'comp-02',
        companyName: 'C2 Coffee + Candle',
        companySsmNo: '202001019482 (1382941-T)',
        assignedSecretary: 'Lim Mei Ling (MIA)',
        assignedFirmName: 'SectPro Corporate Services Sdn Bhd',
        filingType: 'Section 46 Change of Registered Address',
        title: 'Section 46 Change of Registered Office Address',
        description:
            'Relocation of registered office address to Level 18, Menara Binjai.',
        submittedDate: DateTime(2026, 10, 12, 16, 45),
        deadline: '2026-10-25',
        status: SsmFilingStatus.lodgedToSsm,
        attachedFiles: [
          'Tenancy_Agreement_Binjai.pdf (3.1 MB)',
          'Signed_Board_Resolution_S46.pdf (640 KB)',
        ],
        messages: [
          const SsmMessage(
            id: 'msg-ssm03-1',
            senderName: 'Lim Mei Ling (MIA)',
            senderRole: 'Principal Secretary',
            text:
                'Good day! Section 46 documents verified and signed. Successfully submitted to SSM (Ref: MBRS-2026-99381). Awaiting SSM Certificate generation.',
            time: '15 Oct 2026, 4:10 PM',
            isFromSecretary: true,
          ),
        ],
        timeline: [
          const SsmTimelineStep(
            title: 'SSM File Submitted',
            description: 'Registered address relocation request submitted.',
            timestamp: '12 Oct 2026, 4:45 PM',
            isCompleted: true,
          ),
          const SsmTimelineStep(
            title: 'Secretary Verification Complete',
            description: 'Board resolution vetted and approved.',
            timestamp: '14 Oct 2026, 10:30 AM',
            isCompleted: true,
          ),
          const SsmTimelineStep(
            title: 'Submitted to SSM',
            description: 'Submitted under SSM Reference MBRS-2026-99381.',
            timestamp: '15 Oct 2026, 4:10 PM',
            isCompleted: true,
            isCurrent: true,
          ),
          const SsmTimelineStep(
            title: 'SSM Registration Acknowledged',
            description: 'SSM generates official confirmation notice.',
            timestamp: 'Expected within 2 business days',
            isCompleted: false,
          ),
        ],
      ),
      SsmFiling(
        id: 'SSM-04',
        referenceNo: 'SSM/S78/2026/00194',
        companyId: 'comp-03',
        companyName: '5Luxe Scents Co.',
        companySsmNo: '202201082918 (1482910-P)',
        assignedSecretary: 'Lim Mei Ling (MIA)',
        assignedFirmName: 'SectPro Corporate Services Sdn Bhd',
        filingType: 'Section 78 Return of Allotment of Shares',
        title: 'Section 78 Return of Share Allotment (Capital Increase)',
        description: 'Increase of paid-up capital from RM 20,000 to RM 50,000.',
        submittedDate: DateTime(2026, 09, 20, 11, 0),
        deadline: '2026-10-15',
        status: SsmFilingStatus.completed,
        attachedFiles: [
          'Bank_In_Slip_Capital.pdf (890 KB)',
          'Members_Resolution_S78.pdf (1.2 MB)',
          'SSM_Official_Receipt_S78.pdf (520 KB)',
        ],
        messages: [
          const SsmMessage(
            id: 'msg-ssm04-1',
            senderName: 'Lim Mei Ling (MIA)',
            senderRole: 'Licensed Corporate Secretary',
            text:
                'Success! SSM has registered your Section 78 Return of Share Allotment and issued the official receipt.',
            time: '28 Sep 2026, 2:30 PM',
            isFromSecretary: true,
            attachments: ['SSM_Official_Receipt_S78.pdf'],
          ),
        ],
        timeline: [
          const SsmTimelineStep(
            title: 'SSM File Submitted',
            description: 'Capital increase documents uploaded.',
            timestamp: '20 Sep 2026, 11:00 AM',
            isCompleted: true,
          ),
          const SsmTimelineStep(
            title: 'Secretary Preparation',
            description: 'Vetted bank slip and member resolutions.',
            timestamp: '22 Sep 2026, 2:15 PM',
            isCompleted: true,
          ),
          const SsmTimelineStep(
            title: 'Lodged to SSM MBRS',
            description: 'Lodged and verified by SSM registrar.',
            timestamp: '25 Sep 2026, 11:45 AM',
            isCompleted: true,
          ),
          const SsmTimelineStep(
            title: 'Filing Approved & Endorsed',
            description: 'Certified Return of Share Allotment released.',
            timestamp: '28 Sep 2026, 2:30 PM',
            isCompleted: true,
          ),
        ],
      ),
      SsmFiling(
        id: 'general-support',
        referenceNo: 'INQ/2026/0001',
        companyId: 'comp-01',
        companyName: 'Data Center Specialists Sdn Bhd (M)',
        companySsmNo: '202101039281 (1429581-X)',
        assignedSecretary: 'Lim Mei Ling (MIA)',
        assignedFirmName: 'SectPro Corporate Services Sdn Bhd',
        filingType: 'General Submission & Inquiry',
        title: 'General Support',
        description: 'Client inquiry regarding recent document upload.',
        submittedDate: DateTime(2026, 11, 26, 10, 5),
        deadline: '2026-12-05',
        status: SsmFilingStatus.waitingSecretaryReview,
        attachedFiles: [],
        messages: [
          const SsmMessage(
            id: 'gen-1',
            senderName: 'Adam Bin Hamzah',
            senderRole: 'Managing Director (Client)',
            text: 'I have a question about my recent document upload.',
            time: '10:02 AM',
            isFromSecretary: false,
          ),
        ],
        timeline: [
          const SsmTimelineStep(
            title: 'Client Inquiry Started',
            description: 'Client initiated General Support chat from MySect App.',
            timestamp: '10:02 AM',
            isCompleted: true,
            isCurrent: true,
          ),
        ],
      ),
    ];
  }

  Future<void> updateFilingStep({
    required String referenceNo,
    required int
    targetStepIndex, // 0 = Submitted, 1 = Review, 2 = Preparation, 3 = Lodged
  }) async {
    final idx = _filings.indexWhere(
      (f) =>
          f.referenceNo.toLowerCase().trim() ==
          referenceNo.toLowerCase().trim(),
    );
    if (idx == -1) return;

    final filing = _filings[idx];
    final now = DateTime.now();
    final timeStr = DateFormat('dd MMM yyyy, h:mm a').format(now);

    final updatedTimeline = <SsmTimelineStep>[];
    for (int i = 0; i < filing.timeline.length; i++) {
      final step = filing.timeline[i];
      if (i < targetStepIndex) {
        updatedTimeline.add(
          step.copyWith(
            isCompleted: true,
            isCurrent: false,
            timestamp:
                step.timestamp.contains('Progress') ||
                    step.timestamp.contains('Pending')
                ? timeStr
                : step.timestamp,
          ),
        );
      } else if (i == targetStepIndex) {
        final isLast = targetStepIndex == filing.timeline.length - 1;
        updatedTimeline.add(
          step.copyWith(
            isCompleted: isLast,
            isCurrent: !isLast,
            timestamp: isLast ? 'Lodged at $timeStr' : 'In Progress ($timeStr)',
          ),
        );
      } else {
        updatedTimeline.add(
          step.copyWith(
            isCompleted: false,
            isCurrent: false,
            timestamp: 'Scheduled',
          ),
        );
      }
    }

    filing.timeline = updatedTimeline;

    // Update filing status
    if (targetStepIndex >= 3) {
      filing.status = SsmFilingStatus.lodgedToSsm;
    } else if (targetStepIndex == 2) {
      filing.status = SsmFilingStatus.waitingClientApproval;
    } else if (targetStepIndex == 1) {
      filing.status = SsmFilingStatus.waitingSecretaryReview;
    }

    notifyListeners();

    // Push to backend
    await _pushFilingUpdateToBackend(filing);
  }

  String _formattedNow() =>
      DateFormat('dd MMM yyyy, h:mm a').format(DateTime.now());

  Future<void> sendSecretaryReply({
    required String filingId,
    required String messageText,
    required String secretaryName,
    String secretaryRole = 'Licensed Corporate Secretary',
    List<String> attachments = const [],
  }) async {
    final idx = _filings.indexWhere((f) => f.id == filingId);
    if (idx == -1) return;

    final filing = _filings[idx];
    final timeStr = _formattedNow();
    final updatedMessages = [
      ...filing.messages,
      SsmMessage(
        id: 'sec-msg-${DateTime.now().millisecondsSinceEpoch}',
        senderName: secretaryName,
        senderRole: secretaryRole,
        text: messageText,
        time: timeStr,
        isFromSecretary: true,
        attachments: attachments,
      ),
    ];

    final updatedFiles = List<String>.from(filing.attachedFiles);
    for (final att in attachments) {
      if (!updatedFiles.contains(att)) {
        updatedFiles.add(att);
      }
    }

    final updatedTimeline = [
      ...filing.timeline,
      SsmTimelineStep(
        title: 'Secretary Replied to Client',
        description: messageText,
        timestamp: timeStr,
        isCompleted: false,
        isCurrent: true,
      ),
    ];

    final updated = filing.copyWith(
      status: SsmFilingStatus.secretaryReplied,
      messages: updatedMessages,
      attachedFiles: updatedFiles,
      timeline: updatedTimeline,
    );
    _filings[idx] = updated;
    notifyListeners();
    await _pushFilingUpdateToBackend(updated);
  }

  Future<void> requestClientApproval({
    required String filingId,
    required String secretaryName,
    String? draftFileName,
    String? note,
  }) async {
    final idx = _filings.indexWhere((f) => f.id == filingId);
    if (idx == -1) return;

    final filing = _filings[idx];
    final timeStr = _formattedNow();
    final files = List<String>.from(filing.attachedFiles);
    if (draftFileName != null &&
        draftFileName.isNotEmpty &&
        !files.contains(draftFileName)) {
      files.add(draftFileName);
    }

    final msgText = note?.isNotEmpty == true
        ? note!
        : 'Prepared statutory draft${draftFileName != null ? ' ($draftFileName)' : ''} for Director review and digital sign-off.';

    final updated = filing.copyWith(
      status: SsmFilingStatus.waitingClientApproval,
      attachedFiles: files,
      messages: [
        ...filing.messages,
        SsmMessage(
          id: 'sec-appr-${DateTime.now().millisecondsSinceEpoch}',
          senderName: secretaryName,
          senderRole: 'Licensed Corporate Secretary',
          text: msgText,
          time: timeStr,
          isFromSecretary: true,
          attachments: draftFileName != null ? [draftFileName] : const [],
        ),
      ],
      timeline: [
        ...filing.timeline.map((t) => t.copyWith(isCurrent: false)),
        SsmTimelineStep(
          title: 'Draft Issued for Client Approval',
          description: msgText,
          timestamp: timeStr,
          isCompleted: false,
          isCurrent: true,
        ),
      ],
    );
    _filings[idx] = updated;
    notifyListeners();
    await _pushFilingUpdateToBackend(updated);
  }

  Future<void> markLodgedToSsm({
    required String filingId,
    required String secretaryName,
    String? mbrsRef,
  }) async {
    final idx = _filings.indexWhere((f) => f.id == filingId);
    if (idx == -1) return;

    final filing = _filings[idx];
    final timeStr = _formattedNow();
    final refLabel = (mbrsRef != null && mbrsRef.trim().isNotEmpty)
        ? mbrsRef.trim()
        : 'MBRS-${DateTime.now().year}-${DateTime.now().millisecondsSinceEpoch % 100000}';
    final msgText =
        'All documents verified. Officially lodged to SSM MBRS portal (Ref: $refLabel).';

    final updated = filing.copyWith(
      status: SsmFilingStatus.lodgedToSsm,
      messages: [
        ...filing.messages,
        SsmMessage(
          id: 'sec-lodge-${DateTime.now().millisecondsSinceEpoch}',
          senderName: secretaryName,
          senderRole: 'Licensed Corporate Secretary',
          text: msgText,
          time: timeStr,
          isFromSecretary: true,
        ),
      ],
      timeline: [
        ...filing.timeline.map((t) => t.copyWith(isCompleted: true, isCurrent: false)),
        SsmTimelineStep(
          title: 'Submitted to SSM MBRS',
          description: 'Lodged under reference $refLabel.',
          timestamp: timeStr,
          isCompleted: true,
          isCurrent: true,
        ),
      ],
    );
    _filings[idx] = updated;
    notifyListeners();
    await _pushFilingUpdateToBackend(updated);
  }

  Future<void> markCompleted({
    required String filingId,
    required String secretaryName,
    String? receiptFileName,
  }) async {
    final idx = _filings.indexWhere((f) => f.id == filingId);
    if (idx == -1) return;

    final filing = _filings[idx];
    final timeStr = _formattedNow();
    final files = List<String>.from(filing.attachedFiles);
    if (receiptFileName != null &&
        receiptFileName.isNotEmpty &&
        !files.contains(receiptFileName)) {
      files.add(receiptFileName);
    }

    final msgText =
        'SSM has registered and endorsed this filing.${receiptFileName != null ? ' Official receipt attached ($receiptFileName).' : ''} Filing is now complete.';

    final updated = filing.copyWith(
      status: SsmFilingStatus.completed,
      attachedFiles: files,
      messages: [
        ...filing.messages,
        SsmMessage(
          id: 'sec-comp-${DateTime.now().millisecondsSinceEpoch}',
          senderName: secretaryName,
          senderRole: 'Licensed Corporate Secretary',
          text: msgText,
          time: timeStr,
          isFromSecretary: true,
          attachments: receiptFileName != null ? [receiptFileName] : const [],
        ),
      ],
      timeline: [
        ...filing.timeline.map((t) => t.copyWith(isCompleted: true, isCurrent: false)),
        SsmTimelineStep(
          title: 'SSM Registration Acknowledged & Completed',
          description: msgText,
          timestamp: timeStr,
          isCompleted: true,
          isCurrent: false,
        ),
      ],
    );
    _filings[idx] = updated;
    notifyListeners();
    await _pushFilingUpdateToBackend(updated);
  }

  Future<void> updateStampingStatus({
    required String filingId,
    required String secretaryName,
    required String status,
    String? certNo,
  }) async {
    final idx = _filings.indexWhere((f) => f.id == filingId);
    if (idx == -1) return;

    final filing = _filings[idx];
    final timeStr = _formattedNow();
    final resolvedCert = (certNo != null && certNo.trim().isNotEmpty)
        ? certNo.trim()
        : 'LHDN-STMP-${DateTime.now().year}-${DateTime.now().millisecondsSinceEpoch % 100000}';
    final msgText =
        'LHDN Stamping updated to "$status" (Certificate No: $resolvedCert).';

    final updated = filing.copyWith(
      hasStamping: true,
      stampingStatus: status,
      stampingCertNo: resolvedCert,
      messages: [
        ...filing.messages,
        SsmMessage(
          id: 'sec-stmp-${DateTime.now().millisecondsSinceEpoch}',
          senderName: secretaryName,
          senderRole: 'Licensed Corporate Secretary',
          text: msgText,
          time: timeStr,
          isFromSecretary: true,
        ),
      ],
      timeline: [
        ...filing.timeline,
        SsmTimelineStep(
          title: 'LHDN Stamping: $status',
          description: 'Certificate $resolvedCert',
          timestamp: timeStr,
          isCompleted: status.toLowerCase().contains('endorsed'),
        ),
      ],
    );
    _filings[idx] = updated;
    notifyListeners();
    await _pushFilingUpdateToBackend(updated);
  }

  Future<void> attachFileToFiling({
    required String filingId,
    required String fileName,
    required String secretaryName,
  }) async {
    final idx = _filings.indexWhere((f) => f.id == filingId);
    if (idx == -1 || fileName.trim().isEmpty) return;

    final filing = _filings[idx];
    final files = List<String>.from(filing.attachedFiles);
    if (!files.contains(fileName.trim())) {
      files.add(fileName.trim());
    }
    final updated = filing.copyWith(attachedFiles: files);
    _filings[idx] = updated;
    notifyListeners();
    await _pushFilingUpdateToBackend(updated);
  }

  Future<SsmFiling> createSubmissionForClient({
    required String companyName,
    required String companySsmNo,
    required String filingType,
    required String title,
    required String description,
    required String deadline,
    required String secretaryName,
    required String firmName,
    List<String> attachedFiles = const [],
    SsmFilingStatus initialStatus = SsmFilingStatus.waitingClientApproval,
  }) async {
    final now = DateTime.now();
    final timeStr = _formattedNow();
    final refNo =
        'SSM/${filingType.contains('68') ? 'S68' : filingType.contains('58') ? 'S58' : filingType.contains('46') ? 'S46' : filingType.contains('78') ? 'S78' : 'GEN'}/${now.year}/${(now.millisecondsSinceEpoch % 90000) + 10000}';
    final newFiling = SsmFiling(
      id: 'SSM-${now.millisecondsSinceEpoch}',
      referenceNo: refNo,
      companyId: 'comp-01',
      companyName: companyName,
      companySsmNo: companySsmNo,
      assignedSecretary: secretaryName,
      assignedFirmName: firmName,
      filingType: filingType,
      title: title,
      description: description,
      submittedDate: now,
      deadline: deadline,
      status: initialStatus,
      attachedFiles: attachedFiles,
      messages: [
        SsmMessage(
          id: 'sec-init-${now.millisecondsSinceEpoch}',
          senderName: secretaryName,
          senderRole: 'Licensed Corporate Secretary',
          text:
              'Prepared $filingType ($title) for $companyName. Please review and respond.',
          time: timeStr,
          isFromSecretary: true,
          attachments: attachedFiles,
        ),
      ],
      timeline: [
        SsmTimelineStep(
          title: 'Initiated by Licensed Secretary',
          description: '$filingType prepared by $secretaryName.',
          timestamp: timeStr,
          isCompleted: true,
          isCurrent: initialStatus != SsmFilingStatus.completed,
        ),
      ],
    );
    _filings.insert(0, newFiling);
    notifyListeners();
    await _pushFilingUpdateToBackend(newFiling);
    return newFiling;
  }

  Future<void> updateFilingDeadline({
    required String filingId,
    required String deadline,
  }) async {
    final idx = _filings.indexWhere((f) => f.id == filingId);
    if (idx == -1) return;

    final filing = _filings[idx];
    final timeStr = _formattedNow();
    final updated = filing.copyWith(
      deadline: deadline,
      timeline: [
        ...filing.timeline,
        SsmTimelineStep(
          title: 'Deadline Updated',
          description: 'Task deadline set to $deadline.',
          timestamp: timeStr,
          isCompleted: true,
        ),
      ],
    );
    _filings[idx] = updated;
    notifyListeners();
    await _pushFilingUpdateToBackend(updated);
  }

  Future<void> syncFromBackend() async {
    _isSyncing = true;
    notifyListeners();

    final candidateUrls = [
      'http://127.0.0.1:5173/api/ssm-filings',
      'http://localhost:5173/api/ssm-filings',
      'http://10.0.2.2:5173/api/ssm-filings',
    ];

    for (final url in candidateUrls) {
      try {
        final uri = Uri.parse(url);
        final res = await http
            .get(uri)
            .timeout(const Duration(milliseconds: 1500));
        if (res.statusCode == 200) {
          final List<dynamic> data = jsonDecode(res.body);
          if (data.isNotEmpty) {
            final previousById = {for (final f in _filings) f.id: f};
            final synced = data.map((json) {
              final incoming = SsmFiling.fromJson(
                Map<String, dynamic>.from(json as Map),
              );
              final prev = previousById[incoming.id];
              if (prev == null) return incoming;
              return incoming.copyWith(
                messages: incoming.messages.isNotEmpty
                    ? incoming.messages
                    : prev.messages,
                hasStamping: incoming.hasStamping || prev.hasStamping,
                stampingCategory:
                    incoming.stampingCategory ?? prev.stampingCategory,
                stampingFee: incoming.stampingFee > 0
                    ? incoming.stampingFee
                    : prev.stampingFee,
                stampingStatus: incoming.stampingStatus ?? prev.stampingStatus,
                stampingPaymentStatus:
                    incoming.stampingPaymentStatus ?? prev.stampingPaymentStatus,
                stampingCertNo: incoming.stampingCertNo ?? prev.stampingCertNo,
              );
            }).toList();

            final syncedIds = synced.map((f) => f.id).toSet();
            for (final prev in _filings) {
              if (!syncedIds.contains(prev.id)) {
                synced.add(prev);
              }
            }
            _filings = synced;
            _isSyncing = false;
            notifyListeners();
            return;
          }
        }
      } catch (_) {}
    }

    _isSyncing = false;
    notifyListeners();
  }

  Future<void> _pushFilingUpdateToBackend(SsmFiling filing) async {
    final candidateUrls = [
      'http://127.0.0.1:5173/api/ssm-filings/${filing.referenceNo}',
      'http://localhost:5173/api/ssm-filings/${filing.referenceNo}',
      'http://10.0.2.2:5173/api/ssm-filings/${filing.referenceNo}',
    ];

    for (final url in candidateUrls) {
      try {
        final uri = Uri.parse(url);
        await http
            .patch(
              uri,
              headers: {'Content-Type': 'application/json'},
              body: jsonEncode(filing.toJson()),
            )
            .timeout(const Duration(milliseconds: 1500));
        break;
      } catch (_) {}
    }
  }
}

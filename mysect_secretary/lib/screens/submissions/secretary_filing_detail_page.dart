import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../models/ssm_filing_model.dart';
import '../../services/secretary_document_service.dart';
import '../../services/secretary_filing_service.dart';
import '../../widgets/secretary_desktop_top_bar.dart';

class SecretaryFilingDetailPage extends StatefulWidget {
  final String filingId;
  final bool chatFirst;
  final String? focusDocumentName;

  const SecretaryFilingDetailPage({
    super.key,
    required this.filingId,
    this.chatFirst = false,
    this.focusDocumentName,
  });

  @override
  State<SecretaryFilingDetailPage> createState() =>
      _SecretaryFilingDetailPageState();
}

class _SecretaryFilingDetailPageState extends State<SecretaryFilingDetailPage> {
  final TextEditingController _replyController = TextEditingController();
  final List<String> _pendingAttachments = [];
  bool _isSending = false;

  @override
  void dispose() {
    _replyController.dispose();
    super.dispose();
  }

  String get _secretaryName {
    final p = SecretaryDocumentService.instance.profile;
    return '${p.name} (${p.licenseNo.split(' /').first})';
  }

  Future<void> _sendDeadlineReminder(SsmFiling filing) async {
    await SecretaryFilingService.instance.sendSecretaryReply(
      filingId: filing.id,
      messageText:
          'SSM Deadline Reminder: Please complete "${filing.title}" (${filing.referenceNo}) by ${filing.deadline}.',
      secretaryName: _secretaryName,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Deadline reminder sent to ${filing.companyName} (Due ${filing.deadline})',
          style: GoogleFonts.poppins(fontSize: 12),
        ),
        backgroundColor: const Color(0xFF062AAE),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showAskDetailsDialog(SsmFiling filing) {
    final detailsCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(
          'Ask Client for More Details',
          style:
              GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.bold),
        ),
        content: SizedBox(
          width: 420,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${filing.companyName} • ${filing.referenceNo}',
                style: GoogleFonts.poppins(
                  fontSize: 11.5,
                  color: const Color(0xFF64748B),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: detailsCtrl,
                maxLines: 3,
                autofocus: true,
                style: GoogleFonts.poppins(fontSize: 13),
                decoration: InputDecoration(
                  labelText: 'Details / Documents Needed',
                  hintText:
                      'e.g. Please upload signed Form 48A and NRIC copy.',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel', style: GoogleFonts.poppins()),
          ),
          ElevatedButton(
            onPressed: () async {
              final text = detailsCtrl.text.trim();
              if (text.isEmpty) return;
              Navigator.pop(ctx);
              await SecretaryFilingService.instance.sendSecretaryReply(
                filingId: filing.id,
                messageText: text,
                secretaryName: _secretaryName,
              );
              if (!mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Clarification request sent to ${filing.companyName}',
                    style: GoogleFonts.poppins(fontSize: 12),
                  ),
                  backgroundColor: const Color(0xFF062AAE),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF062AAE),
              foregroundColor: Colors.white,
            ),
            child: Text('Send Request', style: GoogleFonts.poppins()),
          ),
        ],
      ),
    );
  }

  Future<void> _sendReply(SsmFiling filing) async {
    final text = _replyController.text.trim();
    if (text.isEmpty && _pendingAttachments.isEmpty) return;

    setState(() => _isSending = true);
    await SecretaryFilingService.instance.sendSecretaryReply(
      filingId: filing.id,
      messageText: text.isEmpty
          ? 'Attached ${_pendingAttachments.join(', ')}'
          : text,
      secretaryName: _secretaryName,
      attachments: List<String>.from(_pendingAttachments),
    );
    _replyController.clear();
    _pendingAttachments.clear();
    if (mounted) setState(() => _isSending = false);
  }

  void _showAddAttachmentDialog(SsmFiling filing, {bool attachToMessage = false}) {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          attachToMessage ? 'Attach File to Reply' : 'Attach File to Filing',
          style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          style: GoogleFonts.poppins(fontSize: 13),
          decoration: InputDecoration(
            labelText: 'File name (e.g. Board_Resolution_Signed.pdf)',
            labelStyle: GoogleFonts.poppins(fontSize: 12),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel', style: GoogleFonts.poppins()),
          ),
          ElevatedButton(
            onPressed: () async {
              final name = ctrl.text.trim();
              if (name.isEmpty) return;
              Navigator.pop(ctx);
              if (attachToMessage) {
                setState(() => _pendingAttachments.add(name));
              } else {
                await SecretaryFilingService.instance.attachFileToFiling(
                  filingId: filing.id,
                  fileName: name,
                  secretaryName: _secretaryName,
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF062AAE),
              foregroundColor: Colors.white,
            ),
            child: Text('Attach', style: GoogleFonts.poppins()),
          ),
        ],
      ),
    );
  }

  void _showRequestApprovalDialog(SsmFiling filing) {
    final draftCtrl = TextEditingController(
      text: 'Draft_${filing.filingType.replaceAll(' ', '_')}.pdf',
    );
    final noteCtrl = TextEditingController(
      text:
          'Prepared statutory draft for Director review and digital sign-off.',
    );

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Send Draft for Client Approval',
          style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: draftCtrl,
              style: GoogleFonts.poppins(fontSize: 13),
              decoration: InputDecoration(
                labelText: 'Draft Document Name',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: noteCtrl,
              maxLines: 3,
              style: GoogleFonts.poppins(fontSize: 13),
              decoration: InputDecoration(
                labelText: 'Note to Director',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel', style: GoogleFonts.poppins()),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await SecretaryFilingService.instance.requestClientApproval(
                filingId: filing.id,
                secretaryName: _secretaryName,
                draftFileName: draftCtrl.text.trim(),
                note: noteCtrl.text.trim(),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2563EB),
              foregroundColor: Colors.white,
            ),
            child: Text('Send for Approval', style: GoogleFonts.poppins()),
          ),
        ],
      ),
    );
  }

  void _showLodgeSsmDialog(SsmFiling filing) {
    final mbrsCtrl = TextEditingController(
      text: 'MBRS-${DateTime.now().year}-${DateTime.now().millisecondsSinceEpoch % 100000}',
    );
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Mark Lodged to SSM MBRS',
          style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        content: SizedBox(
          width: 420,
          child: TextField(
            controller: mbrsCtrl,
            style: GoogleFonts.poppins(fontSize: 13),
            decoration: InputDecoration(
              labelText: 'SSM MBRS Reference Number',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel', style: GoogleFonts.poppins()),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await SecretaryFilingService.instance.markLodgedToSsm(
                filingId: filing.id,
                secretaryName: _secretaryName,
                mbrsRef: mbrsCtrl.text.trim(),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF7C3AED),
              foregroundColor: Colors.white,
            ),
            child: Text('Confirm Lodged', style: GoogleFonts.poppins()),
          ),
        ],
      ),
    );
  }

  void _showCompleteDialog(SsmFiling filing) {
    final receiptCtrl = TextEditingController(
      text: 'SSM_Official_Receipt_${filing.referenceNo.replaceAll('/', '_')}.pdf',
    );
    String? pickedFileLabel;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: Colors.white,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text(
            'Complete Filing & Upload SSM Receipt',
            style:
                GoogleFonts.poppins(fontSize: 15.5, fontWeight: FontWeight.bold),
          ),
          content: SizedBox(
            width: 420,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                OutlinedButton.icon(
                  onPressed: () async {
                    final result = await FilePicker.pickFiles(
                      type: FileType.custom,
                      allowedExtensions: ['pdf', 'png', 'jpg', 'jpeg'],
                    );
                    if (result.isNotEmpty) {
                      final file = result.first;
                      final formatted = file.name;
                      setDialogState(() {
                        pickedFileLabel = formatted;
                        receiptCtrl.text = formatted;
                      });
                    }
                  },
                  icon: const Icon(Icons.upload_file_rounded, size: 18),
                  label: Text(
                    pickedFileLabel == null
                        ? 'Upload SSM Receipt (PDF / Image)'
                        : 'Change Uploaded Receipt',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF062AAE),
                    side: const BorderSide(color: Color(0xFFBFDBFE)),
                    minimumSize: const Size(double.infinity, 44),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                if (pickedFileLabel != null) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFECFDF5),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFFA7F3D0)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.check_circle_rounded,
                            size: 16, color: Color(0xFF059669)),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            pickedFileLabel!,
                            style: GoogleFonts.poppins(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF065F46),
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                TextField(
                  controller: receiptCtrl,
                  style: GoogleFonts.poppins(fontSize: 12.5),
                  decoration: InputDecoration(
                    labelText: 'SSM Receipt File Name',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text('Cancel', style: GoogleFonts.poppins()),
            ),
            ElevatedButton(
              onPressed: () async {
                final fileName = receiptCtrl.text.trim();
                if (fileName.isEmpty) return;
                Navigator.pop(ctx);
                await SecretaryFilingService.instance.markCompleted(
                  filingId: filing.id,
                  secretaryName: _secretaryName,
                  receiptFileName: fileName,
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF059669),
                foregroundColor: Colors.white,
              ),
              child: Text('Upload & Complete', style: GoogleFonts.poppins()),
            ),
          ],
        ),
      ),
    );
  }

  void _showEndorseStampingDialog(SsmFiling filing) {
    final certCtrl = TextEditingController(
      text: filing.stampingCertNo ??
          'LHDN-STMP-${DateTime.now().year}-${DateTime.now().millisecondsSinceEpoch % 100000}',
    );
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Endorse LHDN Stamping',
          style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        content: TextField(
          controller: certCtrl,
          style: GoogleFonts.poppins(fontSize: 13),
          decoration: InputDecoration(
            labelText: 'LHDN Stamp Certificate Number',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel', style: GoogleFonts.poppins()),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await SecretaryFilingService.instance.updateStampingStatus(
                filingId: filing.id,
                secretaryName: _secretaryName,
                status: 'Stamped & Endorsed',
                certNo: certCtrl.text.trim(),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF062AAE),
              foregroundColor: Colors.white,
            ),
            child: Text('Endorse Certificate', style: GoogleFonts.poppins()),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: SecretaryFilingService.instance,
      builder: (context, _) {
        final filing =
            SecretaryFilingService.instance.getFilingById(widget.filingId);
        if (filing == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Filing Not Found')),
            body: const Center(child: Text('This filing could not be found.')),
          );
        }

        final isDesktop = MediaQuery.of(context).size.width >= 850;

        if (widget.chatFirst) {
          return Scaffold(
            backgroundColor: Colors.white,
            body: SafeArea(
              top: true,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 12, 16, 12),
                    child: Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.arrow_back, color: Colors.black),
                          onPressed: () => Navigator.pop(context),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: InkWell(
                            borderRadius: BorderRadius.circular(10),
                            onTap: () => _showTaskDocumentsSheet(filing),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                                vertical: 2,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Flexible(
                                        child: Text(
                                          (widget.focusDocumentName != null &&
                                                  widget.focusDocumentName!
                                                      .isNotEmpty)
                                              ? widget.focusDocumentName!
                                              : filing.title,
                                          style: GoogleFonts.poppins(
                                            color: Colors.black,
                                            fontSize: 17,
                                            fontWeight: FontWeight.bold,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      const Icon(
                                        Icons.keyboard_arrow_down_rounded,
                                        size: 20,
                                        color: Color(0xFF062AAE),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 2),
                                  Row(
                                    children: [
                                      Container(
                                        width: 6,
                                        height: 6,
                                        decoration: const BoxDecoration(
                                          color: Color(0xFF10B981),
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      const SizedBox(width: 5),
                                      Flexible(
                                        child: Text(
                                          '${filing.companyName} • ${filing.referenceNo}',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: GoogleFonts.poppins(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w500,
                                            color: Colors.grey.shade600,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: filing.messages.isEmpty
                        ? Center(
                            child: Text(
                              'No messages yet. Say hello to start the conversation.',
                              style: GoogleFonts.poppins(
                                fontSize: 12.5,
                                color: Colors.grey.shade500,
                              ),
                            ),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.all(16),
                            itemCount: filing.messages.length,
                            itemBuilder: (context, index) =>
                                _buildMySectChatBubble(filing.messages[index]),
                          ),
                  ),
                  _buildMySectMessageInput(filing),
                ],
              ),
            ),
          );
        }

        return Scaffold(
          backgroundColor: const Color(0xFFF8FAFC),
          body: SafeArea(
            top: !isDesktop,
            child: Column(
              children: [
                if (isDesktop)
                  SecretaryDesktopTopBar(
                    leading: IconButton(
                      icon: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        size: 16,
                        color: Color(0xFF0F172A),
                      ),
                      onPressed: () => Navigator.pop(context),
                    ),
                    title: 'Submission & Client Reply',
                    badgeText: filing.referenceNo,
                    isSyncing: SecretaryFilingService.instance.isSyncing,
                    onSync: () =>
                        SecretaryFilingService.instance.syncFromBackend(),
                  )
                else
                  Container(
                    padding: const EdgeInsets.fromLTRB(8, 8, 16, 10),
                    color: Colors.white,
                    child: Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.arrow_back_ios_new_rounded,
                              size: 18),
                          onPressed: () => Navigator.pop(context),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.focusDocumentName?.isNotEmpty == true
                                    ? widget.focusDocumentName!
                                    : filing.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.poppins(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                widget.focusDocumentName?.isNotEmpty == true
                                    ? '${filing.title} • ${filing.referenceNo}'
                                    : '${filing.referenceNo} • ${filing.companyName}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.poppins(
                                  fontSize: 11,
                                  color: const Color(0xFF64748B),
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (widget.chatFirst)
                          TextButton.icon(
                            onPressed: () => _showStatutoryActionsSheet(filing),
                            icon: const Icon(Icons.assignment_turned_in_outlined,
                                size: 17),
                            label: Text(
                              'Actions',
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.all(isDesktop ? 24 : 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (!widget.chatFirst) ...[
                          _buildSummaryCard(filing),
                          const SizedBox(height: 16),
                          _buildLifecycleActionsCard(filing),
                          if (filing.hasStamping) ...[
                            const SizedBox(height: 16),
                            _buildStampingCard(filing),
                          ],
                          const SizedBox(height: 16),
                          _buildAttachmentsCard(filing),
                          const SizedBox(height: 16),
                          _buildTimelineCard(filing),
                          const SizedBox(height: 16),
                        ],
                        if (widget.focusDocumentName?.isNotEmpty == true) ...[
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 10),
                            margin: const EdgeInsets.only(bottom: 12),
                            decoration: BoxDecoration(
                              color: const Color(0xFF062AAE)
                                  .withValues(alpha: 0.06),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: const Color(0xFF062AAE)
                                    .withValues(alpha: 0.16),
                              ),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.description_outlined,
                                  size: 18,
                                  color: Color(0xFF062AAE),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        widget.focusDocumentName!,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: GoogleFonts.poppins(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w600,
                                          color: const Color(0xFF0F172A),
                                        ),
                                      ),
                                      Text(
                                        'Filing thread: ${filing.title} (${filing.referenceNo})',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: GoogleFonts.poppins(
                                          fontSize: 11,
                                          color: const Color(0xFF64748B),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showStatutoryActionsSheet(SsmFiling filing) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFFF8FAFC),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.78,
        maxChildSize: 0.92,
        builder: (ctx, scrollCtrl) => SingleChildScrollView(
          controller: scrollCtrl,
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSummaryCard(filing),
              const SizedBox(height: 14),
              _buildLifecycleActionsCard(filing),
              if (filing.hasStamping) ...[
                const SizedBox(height: 14),
                _buildStampingCard(filing),
              ],
              const SizedBox(height: 14),
              _buildAttachmentsCard(filing),
              const SizedBox(height: 14),
              _buildTimelineCard(filing),
            ],
          ),
        ),
      ),
    );
  }

  void _showTaskDocumentsSheet(SsmFiling filing) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      filing.title,
                      style: GoogleFonts.poppins(
                        fontSize: 15.5,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF0F172A),
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded, size: 20),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              Text(
                '${filing.companyName} • ${filing.referenceNo}',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: const Color(0xFF64748B),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${filing.filingType} • Due ${filing.deadline}',
                style: GoogleFonts.poppins(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF062AAE),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Documents in this Task (${filing.attachedFiles.length})',
                style: GoogleFonts.poppins(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 8),
              if (filing.attachedFiles.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    'No documents attached to this task yet.',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: const Color(0xFF64748B),
                    ),
                  ),
                )
              else
                ...filing.attachedFiles.map(
                  (file) => Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.description_rounded,
                          size: 18,
                          color: Color(0xFF062AAE),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            file,
                            style: GoogleFonts.poppins(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w500,
                              color: const Color(0xFF0F172A),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.pop(ctx);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => SecretaryFilingDetailPage(
                          filingId: filing.id,
                          chatFirst: false,
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.open_in_new_rounded, size: 16),
                  label: Text(
                    'Open Full Task Details',
                    style: GoogleFonts.poppins(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF062AAE),
                    side: const BorderSide(color: Color(0xFFBFDBFE)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMySectChatBubble(SsmMessage message) {
    final isMe = message.isFromSecretary;
    final maxBubbleWidth = MediaQuery.of(context).size.width * 0.78;
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(maxWidth: maxBubbleWidth),
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isMe ? const Color(0xFF062AAE) : Colors.grey[200],
          borderRadius: BorderRadius.circular(16).copyWith(
            bottomRight: isMe ? const Radius.circular(0) : const Radius.circular(16),
            bottomLeft: isMe ? const Radius.circular(16) : const Radius.circular(0),
          ),
        ),
        child: Column(
          crossAxisAlignment:
              isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            if (message.attachments.isNotEmpty)
              Padding(
                padding: EdgeInsets.only(bottom: message.text.isNotEmpty ? 6 : 0),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.insert_drive_file,
                      color: isMe ? Colors.white : Colors.black,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        message.attachments.first,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          color: isMe ? Colors.white : Colors.black,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            if (message.text.isNotEmpty)
              Text(
                message.text,
                style: GoogleFonts.poppins(
                  color: isMe ? Colors.white : Colors.black,
                  fontSize: 14,
                ),
              ),
            const SizedBox(height: 4),
            Text(
              message.time,
              style: GoogleFonts.poppins(
                color: isMe ? Colors.white70 : Colors.black54,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMySectMessageInput(SsmFiling filing) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            offset: const Offset(0, -2),
            blurRadius: 10,
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_pendingAttachments.isNotEmpty)
              Container(
                margin: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFBFDBFE)),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.insert_drive_file_rounded,
                      size: 16,
                      color: Color(0xFF062AAE),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _pendingAttachments.join(', '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF062AAE),
                        ),
                      ),
                    ),
                    InkWell(
                      onTap: () => setState(() => _pendingAttachments.clear()),
                      child: const Icon(Icons.close,
                          size: 16, color: Color(0xFF062AAE)),
                    ),
                  ],
                ),
              ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.attach_file, color: Colors.grey),
                    onPressed: () =>
                        _showAddAttachmentDialog(filing, attachToMessage: true),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _replyController,
                      onSubmitted: (_) => _sendReply(filing),
                      decoration: InputDecoration(
                        hintText: _pendingAttachments.isNotEmpty
                            ? 'Add a message about this file...'
                            : 'Type a message...',
                        hintStyle: GoogleFonts.poppins(color: Colors.grey),
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(vertical: 8),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  InkWell(
                    onTap: _isSending ? null : () => _sendReply(filing),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: const BoxDecoration(
                        color: Color(0xFF062AAE),
                        shape: BoxShape.circle,
                      ),
                      child:
                          const Icon(Icons.send, color: Colors.white, size: 20),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCard(SsmFiling filing) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: filing.status.bgColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(filing.status.icon,
                        size: 14, color: filing.status.color),
                    const SizedBox(width: 6),
                    Text(
                      filing.status.label,
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: filing.status.color,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  filing.filingType,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF062AAE),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            filing.title,
            style: GoogleFonts.poppins(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${filing.companyName} • SSM ${filing.companySsmNo}',
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF475569),
            ),
          ),
          if (filing.description.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              filing.description,
              style: GoogleFonts.poppins(
                fontSize: 12.5,
                color: const Color(0xFF64748B),
                height: 1.45,
              ),
            ),
          ],
          const SizedBox(height: 12),
          Wrap(
            spacing: 16,
            runSpacing: 6,
            children: [
              _metaChip(Icons.tag_rounded, 'Ref: ${filing.referenceNo}'),
              _metaChip(Icons.event_rounded, 'Deadline: ${filing.deadline}'),
              _metaChip(
                Icons.schedule_rounded,
                'Submitted: ${DateFormat('dd MMM yyyy').format(filing.submittedDate)}',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _metaChip(IconData icon, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: const Color(0xFF64748B)),
        const SizedBox(width: 5),
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 11.5,
            color: const Color(0xFF475569),
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildLifecycleActionsCard(SsmFiling filing) {
    final isCompleted = filing.status == SsmFilingStatus.completed;
    final nextStep = switch (filing.status) {
      SsmFilingStatus.waitingSecretaryReview ||
      SsmFilingStatus.secretaryReplied =>
        0,
      SsmFilingStatus.waitingClientApproval => 1,
      SsmFilingStatus.lodgedToSsm => 2,
      SsmFilingStatus.completed => -1,
    };

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Actions',
            style: GoogleFonts.poppins(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 12),
          _buildActionOptionRow(
            icon: Icons.draw_rounded,
            title: 'Send Draft for Approval',
            subtitle: 'Send statutory draft to client for sign-off',
            isPrimary: nextStep == 0,
            enabled: !isCompleted,
            onTap: () => _showRequestApprovalDialog(filing),
          ),
          const SizedBox(height: 8),
          _buildActionOptionRow(
            icon: Icons.account_balance_rounded,
            title: 'Mark Lodged to SSM',
            subtitle: 'Record submission to SSM MBRS portal',
            isPrimary: nextStep == 1,
            enabled: !isCompleted,
            onTap: () => _showLodgeSsmDialog(filing),
          ),
          const SizedBox(height: 8),
          _buildActionOptionRow(
            icon: Icons.check_circle_rounded,
            title: 'Complete & Issue Receipt',
            subtitle: 'Close task and issue official SSM receipt',
            isPrimary: nextStep == 2,
            accentColor: const Color(0xFF059669),
            enabled: !isCompleted,
            onTap: () => _showCompleteDialog(filing),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(height: 1, color: Color(0xFFE2E8F0)),
          ),
          Text(
            'Client Follow-up',
            style: GoogleFonts.poppins(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF64748B),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed:
                      isCompleted ? null : () => _showAskDetailsDialog(filing),
                  icon: const Icon(Icons.help_outline_rounded, size: 16),
                  label: Text(
                    'Ask Details',
                    style: GoogleFonts.poppins(
                        fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF062AAE),
                    side: const BorderSide(color: Color(0xFFBFDBFE)),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed:
                      isCompleted ? null : () => _sendDeadlineReminder(filing),
                  icon: const Icon(Icons.notifications_active_outlined,
                      size: 16),
                  label: Text(
                    'Remind',
                    style: GoogleFonts.poppins(
                        fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFFD97706),
                    side: const BorderSide(color: Color(0xFFFDE68A)),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionOptionRow({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    bool isPrimary = false,
    bool enabled = true,
    Color accentColor = const Color(0xFF062AAE),
  }) {
    final bgColor = !enabled
        ? const Color(0xFFF8FAFC)
        : (isPrimary ? accentColor.withValues(alpha: 0.08) : Colors.white);
    final borderColor = !enabled
        ? const Color(0xFFE2E8F0)
        : (isPrimary
            ? accentColor.withValues(alpha: 0.35)
            : const Color(0xFFE2E8F0));

    return Material(
      color: bgColor,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: borderColor),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: enabled
                      ? accentColor.withValues(alpha: 0.12)
                      : const Color(0xFFE2E8F0),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(
                  icon,
                  size: 18,
                  color: enabled ? accentColor : const Color(0xFF94A3B8),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.poppins(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: enabled
                            ? const Color(0xFF0F172A)
                            : const Color(0xFF94A3B8),
                      ),
                    ),
                    Text(
                      subtitle,
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        color: const Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: enabled ? accentColor : const Color(0xFFCBD5E1),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStampingCard(SsmFiling filing) {
    final isEndorsed =
        (filing.stampingStatus ?? '').toLowerCase().contains('endorsed');
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isEndorsed ? const Color(0xFFECFDF5) : const Color(0xFFFFFBEB),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isEndorsed ? const Color(0xFFA7F3D0) : const Color(0xFFFDE68A),
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.verified_outlined,
            color:
                isEndorsed ? const Color(0xFF059669) : const Color(0xFFD97706),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'LHDN Document Stamping • ${filing.stampingCategory ?? 'Standard'}',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Status: ${filing.stampingStatus ?? 'Pending'} • Fee: RM ${filing.stampingFee.toStringAsFixed(2)} (${filing.stampingPaymentStatus ?? 'Paid'})'
                  '${filing.stampingCertNo != null ? ' • Cert: ${filing.stampingCertNo}' : ''}',
                  style: GoogleFonts.poppins(
                    fontSize: 11.5,
                    color: const Color(0xFF475569),
                  ),
                ),
              ],
            ),
          ),
          if (!isEndorsed) ...[
            const SizedBox(width: 8),
            ElevatedButton(
              onPressed: () => _showEndorseStampingDialog(filing),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF062AAE),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
              child: Text(
                'Endorse Stamp',
                style: GoogleFonts.poppins(
                    fontSize: 11.5, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildAttachmentsCard(SsmFiling filing) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Attached Documents (${filing.attachedFiles.length})',
                style: GoogleFonts.poppins(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF0F172A),
                ),
              ),
              TextButton.icon(
                onPressed: () => _showAddAttachmentDialog(filing),
                icon: const Icon(Icons.upload_file_rounded, size: 16),
                label: Text(
                  'Attach File',
                  style: GoogleFonts.poppins(
                      fontSize: 12, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          if (filing.attachedFiles.isEmpty)
            Text(
              'No files attached yet.',
              style: GoogleFonts.poppins(
                  fontSize: 12, color: const Color(0xFF64748B)),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: filing.attachedFiles
                  .map(
                    (f) => Chip(
                      avatar: const Icon(Icons.picture_as_pdf_rounded,
                          size: 16, color: Color(0xFF062AAE)),
                      label: Text(
                        f,
                        style: GoogleFonts.poppins(fontSize: 11.5),
                      ),
                      backgroundColor: const Color(0xFFF8FAFC),
                      side: const BorderSide(color: Color(0xFFE2E8F0)),
                    ),
                  )
                  .toList(),
            ),
        ],
      ),
    );
  }

  Widget _buildTimelineCard(SsmFiling filing) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'SSM Statutory Timeline',
            style: GoogleFonts.poppins(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 12),
          ...filing.timeline.map(
            (step) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    step.isCompleted
                        ? Icons.check_circle_rounded
                        : step.isCurrent
                            ? Icons.radio_button_checked_rounded
                            : Icons.radio_button_unchecked_rounded,
                    size: 18,
                    color: step.isCompleted
                        ? const Color(0xFF059669)
                        : step.isCurrent
                            ? const Color(0xFF062AAE)
                            : const Color(0xFFCBD5E1),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                step.title,
                                style: GoogleFonts.poppins(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF0F172A),
                                ),
                              ),
                            ),
                            Text(
                              step.timestamp,
                              style: GoogleFonts.poppins(
                                fontSize: 10.5,
                                color: const Color(0xFF64748B),
                              ),
                            ),
                          ],
                        ),
                        if (step.description.isNotEmpty)
                          Text(
                            step.description,
                            style: GoogleFonts.poppins(
                              fontSize: 11.5,
                              color: const Color(0xFF64748B),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

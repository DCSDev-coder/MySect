import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../models/ssm_filing_model.dart';
import '../../services/secretary_document_service.dart';
import '../../services/secretary_filing_service.dart';
import 'secretary_filing_detail_page.dart';

class SecretarySubmissionsTab extends StatefulWidget {
  const SecretarySubmissionsTab({super.key});

  @override
  State<SecretarySubmissionsTab> createState() =>
      _SecretarySubmissionsTabState();
}

class _SecretarySubmissionsTabState extends State<SecretarySubmissionsTab> {
  String _searchQuery = '';
  final Set<String> _pinnedFilingIds = {};

  static const List<String> _filingTypes = [
    'General Submission & Inquiry',
    'Section 68 Annual Return',
    'Section 58 Notice of Director Change',
    'Section 46 Change of Registered Address',
    'Section 78 Return of Allotment of Shares',
    'Section 32 Alteration of Constitution',
    'LHDN Document Stamping',
  ];

  void _showNewChatDialog() {
    final companies = SecretaryDocumentService.instance.clientCompanies;
    String selectedCompany = companies.isNotEmpty
        ? companies.first
        : 'Data Center Specialists Sdn Bhd (M)';
    String selectedTopic = _filingTypes.first;
    final subjectCtrl = TextEditingController();
    final messageCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: Colors.white,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          title: Text(
            'New Client Chat',
            style:
                GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          content: SizedBox(
            width: 440,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<String>(
                    initialValue: selectedCompany,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: 'Client Company',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    items: companies
                        .map((c) => DropdownMenuItem(
                              value: c,
                              child: Text(
                                c,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.poppins(fontSize: 13),
                              ),
                            ))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setDialogState(() => selectedCompany = v);
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: selectedTopic,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: 'Topic / Statutory Matter',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    items: _filingTypes
                        .map((t) => DropdownMenuItem(
                              value: t,
                              child: Text(
                                t,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.poppins(fontSize: 13),
                              ),
                            ))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setDialogState(() => selectedTopic = v);
                    },
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: subjectCtrl,
                    style: GoogleFonts.poppins(fontSize: 13),
                    decoration: InputDecoration(
                      labelText: 'Subject',
                      hintText: 'e.g. Board Resolution Follow-up',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: messageCtrl,
                    maxLines: 3,
                    style: GoogleFonts.poppins(fontSize: 13),
                    decoration: InputDecoration(
                      labelText: 'Message to Client',
                      hintText: 'Type your message...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ],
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
                final title = subjectCtrl.text.trim().isEmpty
                    ? selectedTopic
                    : subjectCtrl.text.trim();
                final msg = messageCtrl.text.trim();
                final profile = SecretaryDocumentService.instance.profile;
                Navigator.pop(ctx);
                final created =
                    await SecretaryFilingService.instance.createSubmissionForClient(
                  companyName: selectedCompany,
                  companySsmNo: '202101039281 (1429581-X)',
                  filingType: selectedTopic,
                  title: title,
                  description: msg,
                  deadline: DateFormat('yyyy-MM-dd')
                      .format(DateTime.now().add(const Duration(days: 14))),
                  secretaryName:
                      '${profile.name} (${profile.licenseNo.split(' /').first})',
                  firmName: profile.firmName,
                );
                if (msg.isNotEmpty) {
                  await SecretaryFilingService.instance.sendSecretaryReply(
                    filingId: created.id,
                    messageText: msg,
                    secretaryName:
                        '${profile.name} (${profile.licenseNo.split(' /').first})',
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF062AAE),
                foregroundColor: Colors.white,
              ),
              child: Text('Start Chat', style: GoogleFonts.poppins()),
            ),
          ],
        ),
      ),
    );
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((e) => e.isNotEmpty);
    return parts.take(2).map((e) => e[0].toUpperCase()).join();
  }

  @override
  Widget build(BuildContext context) {
    final filingService = SecretaryFilingService.instance;
    final isDesktop = MediaQuery.of(context).size.width >= 800;

    return AnimatedBuilder(
      animation: filingService,
      builder: (context, _) {
        final filtered = filingService.filings.where((f) {
          if (f.messages.isEmpty) return false;
          if (_searchQuery.isEmpty) return true;
          final q = _searchQuery.toLowerCase();
          final lastText = f.messages.last.text.toLowerCase();
          return f.companyName.toLowerCase().contains(q) ||
              f.title.toLowerCase().contains(q) ||
              lastText.contains(q);
        }).toList();
        final chats = [
          ...filtered.where((f) => _pinnedFilingIds.contains(f.id)),
          ...filtered.where((f) => !_pinnedFilingIds.contains(f.id)),
        ];

        return Scaffold(
          backgroundColor: isDesktop ? const Color(0xFFF8FAFC) : Colors.white,
          floatingActionButton: FloatingActionButton(
            heroTag: 'new_submission_fab',
            onPressed: _showNewChatDialog,
            backgroundColor: const Color(0xFF062AAE),
            foregroundColor: Colors.white,
            shape: const CircleBorder(),
            tooltip: 'New Chat',
            child: const Icon(Icons.add_comment_rounded, size: 22),
          ),
          body: RefreshIndicator(
            onRefresh: () => filingService.syncFromBackend(),
            color: const Color(0xFF062AAE),
            child: ListView(
              padding: EdgeInsets.fromLTRB(
                isDesktop ? 24 : 20,
                10,
                isDesktop ? 24 : 20,
                96,
              ),
              children: [
                // Clean Search Bar (matching Chats)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: TextField(
                    onChanged: (v) => setState(() => _searchQuery = v.trim()),
                    style: GoogleFonts.poppins(fontSize: 13),
                    decoration: InputDecoration(
                      icon: const Icon(Icons.search,
                          color: Colors.grey, size: 20),
                      hintText: 'Search message or client...',
                      hintStyle: GoogleFonts.poppins(
                          fontSize: 13, color: Colors.grey),
                      border: InputBorder.none,
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                if (chats.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 48),
                    child: Column(
                      children: [
                        Icon(Icons.chat_bubble_outline_rounded,
                            size: 46, color: Colors.grey.shade400),
                        const SizedBox(height: 12),
                        Text(
                          'No client chats found',
                          style: GoogleFonts.poppins(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF0F172A),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Tap + to start a new conversation with a client.',
                          style: GoogleFonts.poppins(
                              fontSize: 12, color: const Color(0xFF64748B)),
                        ),
                      ],
                    ),
                  )
                else
                  ...chats.map((filing) => _buildChatRow(filing)),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildChatRow(SsmFiling filing) {
    final isPinned = _pinnedFilingIds.contains(filing.id);
    final lastMsg = filing.messages.isNotEmpty ? filing.messages.last : null;
    final needsReply =
        filing.status == SsmFilingStatus.waitingSecretaryReview &&
            lastMsg != null &&
            !lastMsg.isFromSecretary;
    final timeLabel = lastMsg != null
        ? lastMsg.time
        : DateFormat('dd MMM').format(filing.submittedDate);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: isPinned
            ? Border.all(color: const Color(0xFFBFDBFE), width: 1.2)
            : null,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onLongPress: () {
            setState(() {
              if (isPinned) {
                _pinnedFilingIds.remove(filing.id);
              } else {
                _pinnedFilingIds.add(filing.id);
              }
            });
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                dismissDirection: DismissDirection.down,
                content: Text(
                  isPinned
                      ? 'Unpinned "${filing.companyName}"'
                      : 'Pinned "${filing.companyName}" to top',
                  style: GoogleFonts.poppins(fontSize: 12),
                ),
                backgroundColor: const Color(0xFF062AAE),
                duration: const Duration(seconds: 3),
              ),
            );
          },
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => SecretaryFilingDetailPage(
                  filingId: filing.id,
                  chatFirst: true,
                ),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF6FF),
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0xFFDBEAFE)),
                  ),
                  child: Center(
                    child: Text(
                      _initials(filing.companyName),
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF062AAE),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          if (isPinned) ...[
                            const Icon(
                              Icons.push_pin_rounded,
                              size: 14,
                              color: Color(0xFF062AAE),
                            ),
                            const SizedBox(width: 4),
                          ],
                          Expanded(
                            child: Text(
                              filing.companyName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Colors.black,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            timeLabel,
                            style: GoogleFonts.poppins(
                              fontSize: 11.5,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        filing.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF062AAE),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              lastMsg != null
                                  ? '${lastMsg.isFromSecretary ? 'You' : lastMsg.senderName}: ${lastMsg.text}'
                                  : 'No messages yet — tap to start chat',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.poppins(
                                fontSize: 12.5,
                                color: Colors.grey[600],
                              ),
                            ),
                          ),
                          if (needsReply) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 3,
                              ),
                              decoration: const BoxDecoration(
                                color: Color(0xFFDC2626),
                                shape: BoxShape.circle,
                              ),
                              child: Text(
                                '1',
                                style: GoogleFonts.poppins(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

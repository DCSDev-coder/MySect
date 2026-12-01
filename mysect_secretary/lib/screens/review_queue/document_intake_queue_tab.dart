import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../models/client_document_model.dart';
import '../../models/ssm_filing_model.dart';
import '../../services/secretary_compliance_service.dart';
import '../../services/secretary_document_service.dart';
import '../../services/secretary_filing_service.dart';
import '../submissions/secretary_filing_detail_page.dart';
import 'document_review_detail_page.dart';

class DocumentIntakeQueueTab extends StatefulWidget {
  const DocumentIntakeQueueTab({super.key});

  @override
  State<DocumentIntakeQueueTab> createState() => _DocumentIntakeQueueTabState();
}

class _DocumentIntakeQueueTabState extends State<DocumentIntakeQueueTab> {
  final SecretaryDocumentService _service = SecretaryDocumentService.instance;
  final ScrollController _scrollController = ScrollController();

  String _searchQuery = '';
  bool _showScrollToTop = false;
  int _activeSegment = 0; // 0 = Documents, 1 = SSM Filings & Tasks
  String _taskFilter = 'All'; // All, Stamping, Signature, Review, Queries

  String get _secretaryName {
    final p = _service.profile;
    return '${p.name} (${p.licenseNo.split(' /').first})';
  }

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    final shouldShow = _scrollController.hasClients && _scrollController.offset > 160;
    if (shouldShow != _showScrollToTop) {
      setState(() => _showScrollToTop = shouldShow);
    }
  }

  void _scrollToTop() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
      );
    }
  }

  Color _getStatusColor(DocumentReviewStatus status) {
    switch (status) {
      case DocumentReviewStatus.pendingReview:
        return const Color(0xFFDC2626);
      case DocumentReviewStatus.approved:
        return const Color(0xFF059669);
      case DocumentReviewStatus.rejected:
        return const Color(0xFFDC2626);
      case DocumentReviewStatus.moreDetailsNeeded:
        return const Color(0xFF2563EB);
    }
  }

  Color _getStatusBg(DocumentReviewStatus status) {
    switch (status) {
      case DocumentReviewStatus.pendingReview:
        return const Color(0xFFFEE2E2);
      case DocumentReviewStatus.approved:
        return const Color(0xFFECFDF5);
      case DocumentReviewStatus.rejected:
        return const Color(0xFFFEE2E2);
      case DocumentReviewStatus.moreDetailsNeeded:
        return const Color(0xFFEFF6FF);
    }
  }

  @override
  Widget build(BuildContext context) {
    final filingService = SecretaryFilingService.instance;
    return AnimatedBuilder(
      animation: Listenable.merge([_service, filingService]),
      builder: (context, _) {
        final allDocs = _service.documents;
        final allFilings = filingService.filings;

        final filteredDocs = allDocs.where((doc) {
          final query = _searchQuery.trim().toLowerCase();
          if (query.isEmpty) return true;
          return doc.title.toLowerCase().contains(query) ||
              doc.companyName.toLowerCase().contains(query) ||
              doc.category.toLowerCase().contains(query);
        }).toList();

        final Map<String, List<ClientDocument>> groupedByCompany = {};
        for (final doc in filteredDocs) {
          groupedByCompany.putIfAbsent(doc.companyName, () => []).add(doc);
        }
        final companyEntries = groupedByCompany.entries.toList();

        return Scaffold(
          backgroundColor: Colors.white,
          floatingActionButton: _showScrollToTop
              ? FloatingActionButton.small(
                  heroTag: 'review_queue_scroll_top',
                  onPressed: _scrollToTop,
                  backgroundColor: const Color(0xFF062AAE),
                  foregroundColor: Colors.white,
                  elevation: 3,
                  tooltip: 'Scroll to top',
                  child: const Icon(Icons.arrow_upward_rounded, size: 20),
                )
              : null,
          body: LayoutBuilder(
            builder: (context, constraints) {
              final isDesktop = constraints.maxWidth >= 768;

              return RefreshIndicator(
                onRefresh: () => _service.syncFromBackend(),
                color: const Color(0xFF062AAE),
                child: CustomScrollView(
                  controller: _scrollController,
                  slivers: [
                    // Search Header Section
                    SliverToBoxAdapter(
                      child: Container(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                        color: Colors.white,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: Colors.grey.shade300),
                          ),
                          child: TextField(
                            textAlignVertical: TextAlignVertical.center,
                            onChanged: (val) => setState(() => _searchQuery = val),
                            style: GoogleFonts.poppins(fontSize: 13),
                            decoration: InputDecoration(
                              isDense: true,
                              icon: const Icon(Icons.search, color: Colors.grey, size: 20),
                              hintText: 'Search file name or company...',
                              hintStyle: GoogleFonts.poppins(fontSize: 12, color: Colors.grey.shade500),
                              border: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                          ),
                        ),
                      ),
                    ),

                    // Segmented Switcher: Documents vs SSM Filings & Tasks
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
                        child: Row(
                          children: [
                            Expanded(
                              child: ChoiceChip(
                                showCheckmark: false,
                                label: Center(
                                  child: Text(
                                    'Documents (${allDocs.length})',
                                    style: GoogleFonts.poppins(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: _activeSegment == 0
                                          ? Colors.white
                                          : const Color(0xFF475569),
                                    ),
                                  ),
                                ),
                                selected: _activeSegment == 0,
                                selectedColor: const Color(0xFF062AAE),
                                backgroundColor: const Color(0xFFF8FAFC),
                                onSelected: (_) =>
                                    setState(() => _activeSegment = 0),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: ChoiceChip(
                                showCheckmark: false,
                                label: Center(
                                  child: Text(
                                    'SSM Tasks (${allFilings.length})',
                                    style: GoogleFonts.poppins(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: _activeSegment == 1
                                          ? Colors.white
                                          : const Color(0xFF475569),
                                    ),
                                  ),
                                ),
                                selected: _activeSegment == 1,
                                selectedColor: const Color(0xFF062AAE),
                                backgroundColor: const Color(0xFFF8FAFC),
                                onSelected: (_) =>
                                    setState(() => _activeSegment = 1),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    if (_activeSegment == 1) ...[
                      SliverToBoxAdapter(
                        child: _buildSsmTasksToolbar(),
                      ),
                      ..._buildGroupedSsmTaskSlivers(allFilings, isDesktop),
                    ]
                    else ...[
                    // Received Documents Grouped by Company
                    if (companyEntries.isEmpty)
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.folder_open_outlined, size: 48, color: Colors.grey.shade400),
                              const SizedBox(height: 12),
                              Text(
                                'No received documents found',
                                style: GoogleFonts.poppins(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Try a different search or pull to refresh',
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                        sliver: SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              final entry = companyEntries[index];
                              return _buildCompanyGroup(
                                companyName: entry.key,
                                docs: entry.value,
                                isDesktop: isDesktop,
                              );
                            },
                            childCount: companyEntries.length,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildSsmTasksToolbar() {
    const filters = ['All', 'Stamping', 'Signature', 'Review', 'Queries'];
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            ElevatedButton.icon(
              onPressed: _showSendTaskDialog,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF062AAE),
                foregroundColor: Colors.white,
                elevation: 0,
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                minimumSize: const Size(0, 36),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              icon: const Icon(Icons.add_task_rounded, size: 15),
              label: Text(
                'Send Task',
                style: GoogleFonts.poppins(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: 8),
            ...filters.map((label) {
              final selected = _taskFilter == label;
              return Padding(
                padding: const EdgeInsets.only(right: 6),
                child: ChoiceChip(
                  showCheckmark: false,
                  label: Text(
                    label,
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color:
                          selected ? Colors.white : const Color(0xFF475569),
                    ),
                  ),
                  selected: selected,
                  selectedColor: const Color(0xFF062AAE),
                  backgroundColor: const Color(0xFFF8FAFC),
                  side: BorderSide(
                    color: selected
                        ? const Color(0xFF062AAE)
                        : const Color(0xFFE2E8F0),
                  ),
                  onSelected: (_) => setState(() => _taskFilter = label),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildGroupedSsmTaskSlivers(
    List<SsmFiling> allFilings,
    bool isDesktop,
  ) {
    final q = _searchQuery.trim().toLowerCase();
    final filtered = allFilings.where((f) {
      if (q.isNotEmpty) {
        final matchesQuery = f.title.toLowerCase().contains(q) ||
            f.companyName.toLowerCase().contains(q) ||
            f.referenceNo.toLowerCase().contains(q) ||
            f.filingType.toLowerCase().contains(q);
        if (!matchesQuery) return false;
      }
      switch (_taskFilter) {
        case 'Stamping':
          return f.hasStamping ||
              f.filingType.toLowerCase().contains('stamp');
        case 'Signature':
          return f.status == SsmFilingStatus.waitingClientApproval ||
              f.title.toLowerCase().contains('signature');
        case 'Review':
          return f.status == SsmFilingStatus.waitingSecretaryReview;
        case 'Queries':
          return f.status == SsmFilingStatus.secretaryReplied;
        default:
          return true;
      }
    }).toList();

    if (filtered.isEmpty) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.assignment_turned_in_outlined,
                    size: 48, color: Colors.grey.shade400),
                const SizedBox(height: 12),
                Text(
                  'No matching SSM tasks',
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Try another filter or send a new task to a client',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ];
    }

    final Map<String, List<SsmFiling>> grouped = {};
    for (final f in filtered) {
      grouped.putIfAbsent(f.companyName, () => []).add(f);
    }
    final entries = grouped.entries.toList();

    return [
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
        sliver: SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              final entry = entries[index];
              final tasks = entry.value;
              final taskLabel =
                  tasks.length == 1 ? '1 task' : '${tasks.length} tasks';
              return Padding(
                padding: const EdgeInsets.only(bottom: 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        children: [
                          Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              color: const Color(0xFFEFF6FF),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Center(
                              child: Icon(
                                Icons.apartment_rounded,
                                size: 16,
                                color: Color(0xFF062AAE),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              entry.key,
                              style: GoogleFonts.poppins(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF0F172A),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF1F5F9),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              taskLabel,
                              style: GoogleFonts.poppins(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF475569),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    ...tasks.map(_buildFilingTaskCard),
                  ],
                ),
              );
            },
            childCount: entries.length,
          ),
        ),
      ),
    ];
  }

  Future<void> _pickAndSetDeadline(SsmFiling filing) async {
    final parsed = DateTime.tryParse(filing.deadline);
    final initial = parsed ?? DateTime.now().add(const Duration(days: 7));
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2024),
      lastDate: DateTime(2032),
    );
    if (picked == null) return;
    final formatted = DateFormat('yyyy-MM-dd').format(picked);
    await SecretaryFilingService.instance.updateFilingDeadline(
      filingId: filing.id,
      deadline: formatted,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Deadline updated to $formatted for ${filing.referenceNo}',
          style: GoogleFonts.poppins(fontSize: 12),
        ),
        backgroundColor: const Color(0xFF062AAE),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showAskDetailsDialog(SsmFiling filing) {
    final detailsCtrl = TextEditingController();
    String selectedDeadline = filing.deadline;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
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
                const SizedBox(height: 12),
                InkWell(
                  onTap: () async {
                    final parsed = DateTime.tryParse(selectedDeadline);
                    final picked = await showDatePicker(
                      context: ctx,
                      initialDate:
                          parsed ?? DateTime.now().add(const Duration(days: 7)),
                      firstDate: DateTime(2024),
                      lastDate: DateTime(2032),
                    );
                    if (picked != null) {
                      setDialogState(() {
                        selectedDeadline =
                            DateFormat('yyyy-MM-dd').format(picked);
                      });
                    }
                  },
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.event_rounded,
                            size: 18, color: Color(0xFF062AAE)),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Response Deadline: $selectedDeadline',
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF0F172A),
                            ),
                          ),
                        ),
                        Text(
                          'Change',
                          style: GoogleFonts.poppins(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF062AAE),
                          ),
                        ),
                      ],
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
                if (selectedDeadline != filing.deadline) {
                  await SecretaryFilingService.instance.updateFilingDeadline(
                    filingId: filing.id,
                    deadline: selectedDeadline,
                  );
                }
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
      ),
    );
  }

  void _showSendTaskDialog() {
    final companies = _service.clientCompanies;
    String selectedCompany = companies.isNotEmpty
        ? companies.first
        : 'Data Center Specialists Sdn Bhd (M)';
    const taskTypes = [
      'LHDN Document Stamping',
      'Director Signature / Resolution',
      'Section 68 Annual Return',
      'Section 58 Notice of Director Change',
      'Section 46 Change of Registered Address',
      'General Statutory Task',
    ];
    String selectedType = taskTypes.first;
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    DateTime dueDate = DateTime.now().add(const Duration(days: 7));

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: Colors.white,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          title: Text(
            'Send Task to Client',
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
                    initialValue: selectedType,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: 'Task Category',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    items: taskTypes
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
                      if (v != null) setDialogState(() => selectedType = v);
                    },
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: titleCtrl,
                    style: GoogleFonts.poppins(fontSize: 13),
                    decoration: InputDecoration(
                      labelText: 'Task Title',
                      hintText: 'e.g. Sign Board Resolution & Stamp Form',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: descCtrl,
                    maxLines: 3,
                    style: GoogleFonts.poppins(fontSize: 13),
                    decoration: InputDecoration(
                      labelText: 'Instructions / Details Needed',
                      hintText:
                          'Describe what the client needs to sign, stamp, or upload...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  InkWell(
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: ctx,
                        initialDate: dueDate,
                        firstDate: DateTime(2024),
                        lastDate: DateTime(2032),
                      );
                      if (picked != null) {
                        setDialogState(() => dueDate = picked);
                      }
                    },
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 11),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.event_rounded,
                              size: 18, color: Color(0xFF062AAE)),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Task Deadline: ${DateFormat('yyyy-MM-dd').format(dueDate)}',
                              style: GoogleFonts.poppins(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF0F172A),
                              ),
                            ),
                          ),
                          Text(
                            'Set Date',
                            style: GoogleFonts.poppins(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF062AAE),
                            ),
                          ),
                        ],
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
                final title = titleCtrl.text.trim().isNotEmpty
                    ? titleCtrl.text.trim()
                    : selectedType;
                final desc = descCtrl.text.trim().isNotEmpty
                    ? descCtrl.text.trim()
                    : 'Please complete $selectedType by the due date.';
                final deadlineStr = DateFormat('yyyy-MM-dd').format(dueDate);
                Navigator.pop(ctx);

                final initialStatus = selectedType.contains('Signature')
                    ? SsmFilingStatus.waitingClientApproval
                    : SsmFilingStatus.secretaryReplied;

                await SecretaryFilingService.instance.createSubmissionForClient(
                  companyName: selectedCompany,
                  companySsmNo: 'SSM Registered',
                  filingType: selectedType,
                  title: title,
                  description: desc,
                  deadline: deadlineStr,
                  secretaryName: _secretaryName,
                  firmName: _service.profile.firmName,
                  initialStatus: initialStatus,
                );
                await SecretaryComplianceService.instance.addOrUpdateTask(
                  companyName: selectedCompany,
                  title: title,
                  subtitle: desc,
                  dueDate: dueDate,
                  category: selectedType,
                  instructions: desc,
                );

                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Task sent to $selectedCompany (Due $deadlineStr)',
                      style: GoogleFonts.poppins(fontSize: 12),
                    ),
                    backgroundColor: const Color(0xFF059669),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF062AAE),
                foregroundColor: Colors.white,
              ),
              child: Text('Send Task', style: GoogleFonts.poppins()),
            ),
          ],
        ),
      ),
    );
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

  Widget _buildFilingTaskCard(SsmFiling filing) {
    final isSignature = filing.status == SsmFilingStatus.waitingClientApproval;
    final parsedDue = DateTime.tryParse(filing.deadline);
    final isOpen = filing.status != SsmFilingStatus.completed &&
        filing.status != SsmFilingStatus.lodgedToSsm;
    final daysUntilDue = parsedDue?.difference(DateTime.now()).inDays;
    final isOverdue = isOpen && daysUntilDue != null && daysUntilDue < 0;
    final isDueSoon =
        isOpen && daysUntilDue != null && daysUntilDue >= 0 && daysUntilDue <= 7;

    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) =>
                SecretaryFilingDetailPage(filingId: filing.id),
          ),
        );
      },
      borderRadius: BorderRadius.circular(14),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 6,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: filing.status.bgColor,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    filing.status.shortLabel,
                    style: GoogleFonts.poppins(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: filing.status.color,
                    ),
                  ),
                ),
                if (filing.hasStamping)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5F3FF),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      'LHDN Stamping',
                      style: GoogleFonts.poppins(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF7C3AED),
                      ),
                    ),
                  ),
                if (isSignature)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFF6FF),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      'Signature Needed',
                      style: GoogleFonts.poppins(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF1D4ED8),
                      ),
                    ),
                  ),
                if (isOverdue)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEE2E2),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      'Overdue',
                      style: GoogleFonts.poppins(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFFDC2626),
                      ),
                    ),
                  )
                else if (isDueSoon)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEF3C7),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      'Due Soon',
                      style: GoogleFonts.poppins(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFFD97706),
                      ),
                    ),
                  ),
                Text(
                  filing.referenceNo,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF062AAE),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              filing.title,
              style: GoogleFonts.poppins(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Expanded(
                  child: Text(
                    filing.filingType,
                    style: GoogleFonts.poppins(
                      fontSize: 11.5,
                      color: const Color(0xFF64748B),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                InkWell(
                  onTap: () => _pickAndSetDeadline(filing),
                  borderRadius: BorderRadius.circular(6),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.event_rounded,
                          size: 12,
                          color: Color(0xFF062AAE),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Due ${filing.deadline}',
                          style: GoogleFonts.poppins(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF0F172A),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                OutlinedButton.icon(
                  onPressed: () => _showAskDetailsDialog(filing),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF062AAE),
                    side: const BorderSide(color: Color(0xFFBFDBFE)),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  icon: const Icon(Icons.help_outline_rounded, size: 14),
                  label: Text(
                    'Ask Details',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                OutlinedButton.icon(
                  onPressed: () => _sendDeadlineReminder(filing),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFFD97706),
                    side: const BorderSide(color: Color(0xFFFDE68A)),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  icon:
                      const Icon(Icons.notifications_active_outlined, size: 14),
                  label: Text(
                    'Remind',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCompanyGroup({
    required String companyName,
    required List<ClientDocument> docs,
    required bool isDesktop,
  }) {
    final fileLabel = docs.length == 1 ? '1 file' : '${docs.length} files';

    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.apartment_rounded,
                      size: 16,
                      color: Color(0xFF062AAE),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    companyName,
                    style: GoogleFonts.poppins(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF0F172A),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    fileLabel,
                    style: GoogleFonts.poppins(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF475569),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (isDesktop)
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 460,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                mainAxisExtent: 170,
              ),
              itemCount: docs.length,
              itemBuilder: (context, i) => _buildDocumentCard(docs[i], isGrid: true),
            )
          else
            Column(
              children: [
                for (final doc in docs) _buildDocumentCard(doc, isGrid: false),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildDocumentCard(ClientDocument doc, {bool isGrid = false}) {
    final statusColor = _getStatusColor(doc.status);
    final statusBg = _getStatusBg(doc.status);

    return Container(
      margin: isGrid ? EdgeInsets.zero : const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.grey.shade200,
          width: 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => DocumentReviewDetailPage(document: doc),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Row: Category tag and Status Pill
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        doc.category,
                        style: GoogleFonts.poppins(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey.shade700,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: statusBg,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: statusColor.withValues(alpha: 0.3)),
                    ),
                    child: Text(
                      doc.isSigned ? 'Signed' : doc.status.label,
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: statusColor,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // Title and File info
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFF062AAE).withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.description_outlined,
                      color: Color(0xFF062AAE),
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          doc.title,
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          doc.companyName,
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            color: Colors.grey.shade600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Footer: System source badge (only for MySect Security System) & Date
              Builder(
                builder: (context) {
                  final isSystemNotice = doc.uploadedBy
                      .toLowerCase()
                      .contains('mysect security system');

                  return Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      if (isSystemNotice)
                        Flexible(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFEF2F2),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: const Color(0xFFFECACA),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.security_rounded,
                                  size: 12,
                                  color: Color(0xFFDC2626),
                                ),
                                const SizedBox(width: 4),
                                Flexible(
                                  child: Text(
                                    'MySect Security System',
                                    style: GoogleFonts.poppins(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w600,
                                      color: const Color(0xFFB91C1C),
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      else
                        const SizedBox.shrink(),
                      const SizedBox(width: 8),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.calendar_today_outlined,
                            size: 12,
                            color: Colors.grey.shade500,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            doc.uploadedAt.split(' ').first,
                            style: GoogleFonts.poppins(
                              fontSize: 10.5,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

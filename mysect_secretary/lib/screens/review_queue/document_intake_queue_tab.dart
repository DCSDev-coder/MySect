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
  int _activeSegment = 0; // 0 = SSM Filings & Tasks, 1 = Documents
  String _taskFilter = 'All'; // All, Overdue, Due Soon, Upcoming, Completed
  final Set<String> _expandedCompanies = {};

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
              : (_activeSegment == 0
                  ? FloatingActionButton(
                      heroTag: 'review_queue_send_task',
                      onPressed: _showSendTaskDialog,
                      backgroundColor: const Color(0xFF062AAE),
                      foregroundColor: Colors.white,
                      elevation: 3,
                      tooltip: 'Send Task',
                      child: const Icon(Icons.send_rounded, size: 22),
                    )
                  : null),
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

                    // Segmented Switcher: SSM Tasks vs Documents
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: GestureDetector(
                                  onTap: () =>
                                      setState(() => _activeSegment = 0),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 180),
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 9),
                                    decoration: BoxDecoration(
                                      color: _activeSegment == 0
                                          ? Colors.white
                                          : Colors.transparent,
                                      borderRadius: BorderRadius.circular(9),
                                      boxShadow: _activeSegment == 0
                                          ? [
                                              BoxShadow(
                                                color: Colors.black
                                                    .withValues(alpha: 0.05),
                                                blurRadius: 4,
                                                offset: const Offset(0, 1),
                                              ),
                                            ]
                                          : null,
                                    ),
                                    child: Center(
                                      child: Text(
                                        'SSM Tasks (${allFilings.length})',
                                        style: GoogleFonts.poppins(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: _activeSegment == 0
                                              ? const Color(0xFF062AAE)
                                              : const Color(0xFF64748B),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              Expanded(
                                child: GestureDetector(
                                  onTap: () =>
                                      setState(() => _activeSegment = 1),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 180),
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 9),
                                    decoration: BoxDecoration(
                                      color: _activeSegment == 1
                                          ? Colors.white
                                          : Colors.transparent,
                                      borderRadius: BorderRadius.circular(9),
                                      boxShadow: _activeSegment == 1
                                          ? [
                                              BoxShadow(
                                                color: Colors.black
                                                    .withValues(alpha: 0.05),
                                                blurRadius: 4,
                                                offset: const Offset(0, 1),
                                              ),
                                            ]
                                          : null,
                                    ),
                                    child: Center(
                                      child: Text(
                                        'Documents (${allDocs.length})',
                                        style: GoogleFonts.poppins(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: _activeSegment == 1
                                              ? const Color(0xFF062AAE)
                                              : const Color(0xFF64748B),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    if (_activeSegment == 0) ...[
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
    const filters = ['All', 'Overdue', 'Due Soon', 'Upcoming', 'Completed'];
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 2, 16, 12),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: filters.map((label) {
            final selected = _taskFilter == label;
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                showCheckmark: false,
                label: Text(
                  label,
                  style: GoogleFonts.poppins(
                    fontSize: 11.5,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                    color: selected
                        ? const Color(0xFF062AAE)
                        : const Color(0xFF64748B),
                  ),
                ),
                selected: selected,
                selectedColor: const Color(0xFFEFF6FF),
                backgroundColor: const Color(0xFFF8FAFC),
                side: BorderSide(
                  color: selected
                      ? const Color(0xFFBFDBFE)
                      : Colors.transparent,
                ),
                onSelected: (_) => setState(() => _taskFilter = label),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  int _compareByDueUrgency(SsmFiling a, SsmFiling b) {
    final aOpen = a.status != SsmFilingStatus.completed &&
        a.status != SsmFilingStatus.lodgedToSsm;
    final bOpen = b.status != SsmFilingStatus.completed &&
        b.status != SsmFilingStatus.lodgedToSsm;
    if (aOpen != bOpen) return aOpen ? -1 : 1;

    final aDate = DateTime.tryParse(a.deadline) ?? DateTime(2099);
    final bDate = DateTime.tryParse(b.deadline) ?? DateTime(2099);
    return aDate.compareTo(bDate);
  }

  List<Widget> _buildGroupedSsmTaskSlivers(
    List<SsmFiling> allFilings,
    bool isDesktop,
  ) {
    final now = DateTime.now();
    final q = _searchQuery.trim().toLowerCase();
    final filtered = allFilings.where((f) {
      if (q.isNotEmpty) {
        final matchesQuery = f.title.toLowerCase().contains(q) ||
            f.companyName.toLowerCase().contains(q) ||
            f.referenceNo.toLowerCase().contains(q) ||
            f.filingType.toLowerCase().contains(q);
        if (!matchesQuery) return false;
      }
      final isOpen = f.status != SsmFilingStatus.completed &&
          f.status != SsmFilingStatus.lodgedToSsm;
      final daysUntilDue = DateTime.tryParse(f.deadline)?.difference(now).inDays;

      switch (_taskFilter) {
        case 'Overdue':
          return isOpen && daysUntilDue != null && daysUntilDue < 0;
        case 'Due Soon':
          return isOpen &&
              daysUntilDue != null &&
              daysUntilDue >= 0 &&
              daysUntilDue <= 7;
        case 'Upcoming':
          return isOpen && (daysUntilDue == null || daysUntilDue > 7);
        case 'Completed':
          return !isOpen;
        default:
          return true;
      }
    }).toList()
      ..sort(_compareByDueUrgency);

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
    final entries = grouped.entries.toList()
      ..sort((a, b) => _compareByDueUrgency(a.value.first, b.value.first));

    return [
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
        sliver: SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              final entry = entries[index];
              final companyName = entry.key;
              final tasks = entry.value;
              final isExpanded = _expandedCompanies.contains(companyName);
              final nearestDue = tasks.isNotEmpty ? tasks.first.deadline : '-';

              int overdueCount = 0;
              int dueSoonCount = 0;
              int upcomingCount = 0;
              for (final t in tasks) {
                final isOpen = t.status != SsmFilingStatus.completed &&
                    t.status != SsmFilingStatus.lodgedToSsm;
                if (!isOpen) continue;
                final daysUntil = DateTime.tryParse(t.deadline)?.difference(now).inDays;
                if (daysUntil != null && daysUntil < 0) {
                  overdueCount++;
                } else if (daysUntil != null && daysUntil >= 0 && daysUntil <= 7) {
                  dueSoonCount++;
                } else {
                  upcomingCount++;
                }
              }

              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Material(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () {
                          setState(() {
                            if (isExpanded) {
                              _expandedCompanies.remove(companyName);
                            } else {
                              _expandedCompanies.add(companyName);
                            }
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isExpanded
                                  ? const Color(0xFF062AAE).withValues(alpha: 0.35)
                                  : const Color(0xFFE2E8F0),
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 32,
                                height: 32,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFEFF6FF),
                                  borderRadius: BorderRadius.circular(9),
                                ),
                                child: const Center(
                                  child: Icon(
                                    Icons.apartment_rounded,
                                    size: 17,
                                    color: Color(0xFF062AAE),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      companyName,
                                      style: GoogleFonts.poppins(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w600,
                                        color: const Color(0xFF0F172A),
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 2),
                                    Text.rich(
                                      TextSpan(
                                        style: GoogleFonts.poppins(
                                          fontSize: 11,
                                          color: const Color(0xFF64748B),
                                        ),
                                        children: [
                                          TextSpan(text: 'Due $nearestDue'),
                                          if (overdueCount > 0) ...[
                                            const TextSpan(text: '  •  '),
                                            TextSpan(
                                              text: '$overdueCount Overdue',
                                              style: const TextStyle(
                                                color: Color(0xFFDC2626),
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ],
                                          if (dueSoonCount > 0) ...[
                                            const TextSpan(text: '  •  '),
                                            TextSpan(
                                              text: '$dueSoonCount Due Soon',
                                              style: const TextStyle(
                                                color: Color(0xFFD97706),
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ],
                                          if (upcomingCount > 0) ...[
                                            const TextSpan(text: '  •  '),
                                            TextSpan(
                                              text: '$upcomingCount Upcoming',
                                              style: const TextStyle(
                                                color: Color(0xFF062AAE),
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ],
                                          if (overdueCount == 0 &&
                                              dueSoonCount == 0 &&
                                              upcomingCount == 0)
                                            const TextSpan(
                                              text: '  •  All Completed',
                                              style: TextStyle(
                                                color: Color(0xFF059669),
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                        ],
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Icon(
                                isExpanded
                                    ? Icons.keyboard_arrow_up_rounded
                                    : Icons.keyboard_arrow_down_rounded,
                                size: 22,
                                color: const Color(0xFF64748B),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    if (isExpanded) ...[
                      const SizedBox(height: 10),
                      ...tasks.map(_buildFilingTaskCard),
                    ],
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

  Widget _buildFilingTaskCard(SsmFiling filing) {
    final parsedDue = DateTime.tryParse(filing.deadline);
    final isOpen = filing.status != SsmFilingStatus.completed &&
        filing.status != SsmFilingStatus.lodgedToSsm;
    final daysUntilDue = parsedDue?.difference(DateTime.now()).inDays;
    final isOverdue = isOpen && daysUntilDue != null && daysUntilDue < 0;
    final isDueSoon =
        isOpen && daysUntilDue != null && daysUntilDue >= 0 && daysUntilDue <= 7;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                    SecretaryFilingDetailPage(filingId: filing.id),
              ),
            );
          },
          borderRadius: BorderRadius.circular(16),
          hoverColor: Colors.transparent,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      filing.referenceNo,
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF64748B),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: isOverdue
                            ? const Color(0xFFFEE2E2)
                            : isDueSoon
                                ? const Color(0xFFFEF3C7)
                                : filing.status.bgColor,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        isOverdue
                            ? 'Overdue'
                            : isDueSoon
                                ? 'Due Soon'
                                : filing.status.shortLabel,
                        style: GoogleFonts.poppins(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                          color: isOverdue
                              ? const Color(0xFFDC2626)
                              : isDueSoon
                                  ? const Color(0xFFD97706)
                                  : filing.status.color,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  filing.title,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        filing.status.shortLabel,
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
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 4, vertical: 2),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.event_rounded,
                              size: 13,
                              color: isOverdue
                                  ? const Color(0xFFDC2626)
                                  : const Color(0xFF64748B),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Due ${filing.deadline}',
                              style: GoogleFonts.poppins(
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: isOverdue
                                    ? const Color(0xFFDC2626)
                                    : const Color(0xFF475569),
                              ),
                            ),
                          ],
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
    );
  }

  Widget _buildCompanyGroup({
    required String companyName,
    required List<ClientDocument> docs,
    required bool isDesktop,
  }) {
    final docKey = 'doc::$companyName';
    final isExpanded = _expandedCompanies.contains(docKey);
    final rawDate = docs.isNotEmpty ? docs.first.uploadedAt.trim() : '-';
    final dueDateOnly = rawDate.contains(' ') ? rawDate.split(' ').first : rawDate;
    final pendingCount = docs.where((d) => d.status == DocumentReviewStatus.pendingReview).length;
    final rejectedCount = docs.where((d) => d.status == DocumentReviewStatus.rejected).length;
    final queryCount = docs.where((d) => d.status == DocumentReviewStatus.moreDetailsNeeded).length;

    final statusSpans = <InlineSpan>[
      TextSpan(text: 'Due $dueDateOnly'),
    ];
    void addStatusSpan(String text, Color color, FontWeight weight) {
      statusSpans.add(const TextSpan(text: '  •  '));
      statusSpans.add(TextSpan(
        text: text,
        style: TextStyle(color: color, fontWeight: weight),
      ));
    }

    if (rejectedCount > 0) {
      addStatusSpan('$rejectedCount Rejected', const Color(0xFFDC2626), FontWeight.w600);
    }
    if (pendingCount > 0) {
      addStatusSpan('$pendingCount Pending', const Color(0xFFD97706), FontWeight.w600);
    }
    if (queryCount > 0) {
      addStatusSpan('$queryCount Queries', const Color(0xFF062AAE), FontWeight.w600);
    }
    if (rejectedCount == 0 && pendingCount == 0 && queryCount == 0) {
      addStatusSpan('All Approved', const Color(0xFF059669), FontWeight.w500);
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () {
                setState(() {
                  if (isExpanded) {
                    _expandedCompanies.remove(docKey);
                  } else {
                    _expandedCompanies.add(docKey);
                  }
                });
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isExpanded
                        ? const Color(0xFF062AAE).withValues(alpha: 0.35)
                        : const Color(0xFFE2E8F0),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFF6FF),
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.apartment_rounded,
                          size: 17,
                          color: Color(0xFF062AAE),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            companyName,
                            style: GoogleFonts.poppins(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF0F172A),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text.rich(
                            TextSpan(
                              style: GoogleFonts.poppins(
                                fontSize: 11,
                                color: const Color(0xFF64748B),
                              ),
                              children: statusSpans,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(
                      isExpanded
                          ? Icons.keyboard_arrow_up_rounded
                          : Icons.keyboard_arrow_down_rounded,
                      size: 22,
                      color: const Color(0xFF64748B),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (isExpanded) ...[
            const SizedBox(height: 10),
            if (isDesktop)
              LayoutBuilder(
                builder: (context, gridConstraints) {
                  final cols = (gridConstraints.maxWidth / 460).ceil().clamp(1, 3);
                  final itemWidth =
                      (gridConstraints.maxWidth - (cols - 1) * 12) / cols;
                  return Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      for (final doc in docs)
                        SizedBox(
                          width: itemWidth,
                          child: _buildDocumentCard(doc, isGrid: true),
                        ),
                    ],
                  );
                },
              )
            else
              Column(
                children: [
                  for (final doc in docs) _buildDocumentCard(doc, isGrid: false),
                ],
              ),
          ],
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

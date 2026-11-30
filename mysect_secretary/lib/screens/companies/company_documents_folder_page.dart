import '../../widgets/secretary_sidebar.dart';
import '../shell/main_navigation_shell.dart';
import '../../widgets/secretary_desktop_top_bar.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../models/client_document_model.dart';
import '../../services/secretary_compliance_service.dart';
import '../../services/secretary_document_service.dart';
import '../../models/secretary_subscription_model.dart';
import '../review_queue/document_review_detail_page.dart';

class CompanyDocumentsFolderPage extends StatefulWidget {
  final String companyName;

  const CompanyDocumentsFolderPage({
    super.key,
    required this.companyName,
  });

  @override
  State<CompanyDocumentsFolderPage> createState() =>
      _CompanyDocumentsFolderPageState();
}

class _CompanyDocumentsFolderPageState
    extends State<CompanyDocumentsFolderPage>
    with SingleTickerProviderStateMixin {
  final SecretaryDocumentService _docService =
      SecretaryDocumentService.instance;
  final SecretaryComplianceService _compService =
      SecretaryComplianceService.instance;
  late final AnimationController _syncController;
  bool _isSyncing = false;

  @override
  void initState() {
    super.initState();
    _syncController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
  }

  @override
  void dispose() {
    _syncController.dispose();
    super.dispose();
  }

  String _selectedCategory = 'All';
  String _searchQuery = '';

  Color _getStatusColor(DocumentReviewStatus status) {
    switch (status) {
      case DocumentReviewStatus.pendingReview:
        return const Color(0xFFD97706);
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
        return const Color(0xFFFEF3C7);
      case DocumentReviewStatus.approved:
        return const Color(0xFFECFDF5);
      case DocumentReviewStatus.rejected:
        return const Color(0xFFFEE2E2);
      case DocumentReviewStatus.moreDetailsNeeded:
        return const Color(0xFFEFF6FF);
    }
  }

  String _getStatusText(DocumentReviewStatus status) {
    switch (status) {
      case DocumentReviewStatus.pendingReview:
        return 'Pending Review';
      case DocumentReviewStatus.approved:
        return 'Approved';
      case DocumentReviewStatus.rejected:
        return 'Rejected';
      case DocumentReviewStatus.moreDetailsNeeded:
        return 'Queries Sent';
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_docService, _compService]),
      builder: (context, _) {
        final allCompanyDocs = _docService.documents
            .where((d) => d.companyName == widget.companyName)
            .toList();
        final billingCo = _docService.billingCompanies.firstWhere(
          (c) => c.name.toLowerCase().trim() == widget.companyName.toLowerCase().trim(),
          orElse: () => SsmBillingCompany(
            id: '',
            name: widget.companyName,
            registrationNo: '',
            entityType: 'Sdn. Bhd.',
            onboardedDate: '15 Jan 2024',
            nextFilingDate: '30 Jun 2026',
            isPaidForMonth: true,
          ),
        );

        final ssmNo = allCompanyDocs.isNotEmpty
            ? allCompanyDocs.first.companySsmNo
            : 'SSM Registered Sdn Bhd';

        final companyTasks =
            _compService.getTasksForCompany(widget.companyName);

        final pendingCount = allCompanyDocs
            .where((d) => d.status == DocumentReviewStatus.pendingReview)
            .length;
        final approvedCount = allCompanyDocs
            .where((d) => d.status == DocumentReviewStatus.approved)
            .length;
        final queryCount = allCompanyDocs
            .where((d) => d.status == DocumentReviewStatus.moreDetailsNeeded)
            .length;

        // Folder categories matching MySect client vault
        final customFolders = _docService.getCustomFolderNames(
          companyName: widget.companyName,
        );
        final categories = <String>[
          'All',
          'Attention',
          'Unsorted',
          'Accounting',
          'Corporate',
          'Personal',
          'Other',
          ...customFolders,
        ];

        // Filtered docs by folder & search
        final filteredDocs = allCompanyDocs.where((doc) {
          bool matchesCategory = true;
          if (_selectedCategory == 'Attention') {
            matchesCategory = doc.status == DocumentReviewStatus.moreDetailsNeeded ||
                doc.status == DocumentReviewStatus.rejected;
          } else if (_selectedCategory == 'Unsorted') {
            matchesCategory = doc.folder == 'Unsorted' ||
                (doc.folder == null && doc.effectiveFolder == 'Other');
          } else if (_selectedCategory != 'All') {
            matchesCategory = doc.effectiveFolder.toLowerCase() ==
                _selectedCategory.toLowerCase();
          }

          final matchesSearch = _searchQuery.isEmpty ||
              doc.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
              doc.category.toLowerCase().contains(_searchQuery.toLowerCase()) ||
              doc.uploadedBy.toLowerCase().contains(_searchQuery.toLowerCase());
          return matchesCategory && matchesSearch;
        }).toList();

        return LayoutBuilder(
          builder: (context, constraints) {
            final isDesktop = constraints.maxWidth >= 800;

            final mainContent = Column(
              children: [
                if (isDesktop)
                  SecretaryDesktopTopBar(
                    leading: IconButton(
                      icon: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        size: 16,
                        color: Color(0xFF0F172A),
                      ),
                      tooltip: 'Back to Companies',
                      onPressed: () => Navigator.pop(context),
                    ),
                    title: 'Company Document Vault',
                    badgeText: 'SSM LICENSED',
                    isSyncing: _docService.isSyncing,
                    onSync: () => _docService.syncFromBackend(),
                  )
                else
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.fromLTRB(
                      16,
                      MediaQuery.of(context).padding.top + 10,
                      16,
                      10,
                    ),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      border: Border(
                        bottom: BorderSide(color: Color(0xFFE2E8F0), width: 1),
                      ),
                    ),
                    child: Row(
                      children: [
                        IconButton(
                          icon: const Icon(
                            Icons.arrow_back_ios_new_rounded,
                            size: 18,
                            color: Color(0xFF0F172A),
                          ),
                          onPressed: () => Navigator.pop(context),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Back to Companies',
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF0F172A),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const SizedBox(width: 8),
                        ElevatedButton.icon(
                          onPressed: () => _showAddFolderSlotDialog(context),
                          icon: const Icon(Icons.create_new_folder_outlined, size: 16),
                          label: Text(
                            'Set Folder File',
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF062AAE),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        IconButton(
                          icon: RotationTransition(
                            turns: _syncController,
                            child: const Icon(
                              Icons.sync_rounded,
                              size: 20,
                              color: Color(0xFF062AAE),
                            ),
                          ),
                          tooltip: 'Sync Company Vault',
                          onPressed: _isSyncing
                              ? null
                              : () async {
                                  setState(() => _isSyncing = true);
                                  _syncController.repeat();
                                  try {
                                    await _docService.syncFromBackend();
                                    await _docService
                                        .syncFolderSlotsFromBackend();
                                  } finally {
                                    if (mounted) {
                                      _syncController.stop();
                                      _syncController.reset();
                                      setState(() => _isSyncing = false);
                                    }
                                  }
                                },
                        ),
                      ],
                    ),
                  ),

                // Scrollable Document Content
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Corporate Company Dossier Header Card
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.025),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 46,
                                  height: 46,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF8FAFC),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: const Color(0xFFE2E8F0)),
                                  ),
                                  child: const Center(
                                    child: Icon(
                                      Icons.account_balance_rounded,
                                      color: Color(0xFF062AAE),
                                      size: 22,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        widget.companyName,
                                        style: GoogleFonts.poppins(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w700,
                                          color: const Color(0xFF0F172A),
                                        ),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        'Co. Reg: $ssmNo',
                                        style: GoogleFonts.poppins(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w500,
                                          color: const Color(0xFF64748B),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFECFDF5),
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(color: const Color(0xFFA7F3D0)),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.verified_rounded, size: 12, color: Color(0xFF059669)),
                                      const SizedBox(width: 4),
                                      Text(
                                        'SSM ACTIVE REGISTRY',
                                        style: GoogleFonts.poppins(
                                          fontSize: 9.5,
                                          fontWeight: FontWeight.bold,
                                          color: const Color(0xFF047857),
                                          letterSpacing: 0.3,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF8FAFC),
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(color: const Color(0xFFE2E8F0)),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.cloud_done_rounded, size: 12, color: Color(0xFF64748B)),
                                      const SizedBox(width: 4),
                                      Text(
                                        'Secure Encrypted Repository',
                                        style: GoogleFonts.poppins(
                                          fontSize: 9.5,
                                          fontWeight: FontWeight.w500,
                                          color: const Color(0xFF475569),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: billingCo.isPaidForMonth
                                        ? const Color(0xFFECFDF5)
                                        : const Color(0xFFFFFBEB),
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(
                                      color: billingCo.isPaidForMonth
                                          ? const Color(0xFFA7F3D0)
                                          : const Color(0xFFFDE68A),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        billingCo.isPaidForMonth
                                            ? Icons.check_circle_rounded
                                            : Icons.warning_amber_rounded,
                                        size: 11,
                                        color: billingCo.isPaidForMonth
                                            ? const Color(0xFF059669)
                                            : const Color(0xFFD97706),
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        billingCo.isPaidForMonth
                                            ? 'May Plan: Paid (RM 50)'
                                            : 'May Plan: RM 50 Due',
                                        style: GoogleFonts.poppins(
                                          fontSize: 9.5,
                                          fontWeight: FontWeight.bold,
                                          color: billingCo.isPaidForMonth
                                              ? const Color(0xFF065F46)
                                              : const Color(0xFF92400E),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                        decoration: const BoxDecoration(
                          color: Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.vertical(bottom: Radius.circular(16)),
                          border: Border(
                            top: BorderSide(color: Color(0xFFE2E8F0), width: 1),
                          ),
                        ),
                        child: Row(
                          children: [
                            _buildCorporateMetric(
                              label: 'Total Files',
                              value: '${allCompanyDocs.length}',
                              valueColor: const Color(0xFF0F172A),
                            ),
                            Container(width: 1, height: 26, color: const Color(0xFFE2E8F0)),
                            _buildCorporateMetric(
                              label: 'Pending',
                              value: '$pendingCount',
                              valueColor: pendingCount > 0 ? const Color(0xFFD97706) : const Color(0xFF64748B),
                            ),
                            Container(width: 1, height: 26, color: const Color(0xFFE2E8F0)),
                            _buildCorporateMetric(
                              label: 'Approved',
                              value: '$approvedCount',
                              valueColor: const Color(0xFF059669),
                            ),
                            Container(width: 1, height: 26, color: const Color(0xFFE2E8F0)),
                            _buildCorporateMetric(
                              label: 'Queries',
                              value: '$queryCount',
                              valueColor: queryCount > 0 ? const Color(0xFF2563EB) : const Color(0xFF64748B),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Secretary-configured Client Folder Slots
                _buildFolderSlotsSection(
                  context,
                  _docService.folderSlotsForCompany(widget.companyName),
                ),

                // Upcoming Statutory Return for this company
                if (companyTasks.isNotEmpty) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEFF6FF),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.calendar_month_rounded,
                            color: Color(0xFF062AAE),
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Upcoming Statutory Lodgement',
                                style: GoogleFonts.poppins(
                                  fontSize: 11,
                                  color: const Color(0xFF64748B),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              Text(
                                companyTasks.first.title,
                                style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: const Color(0xFF0F172A),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: companyTasks.first.pillBgColor,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'Due: ${DateFormat('dd MMM yyyy').format(companyTasks.first.dueDate)}',
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: companyTasks.first.pillTextColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                ],

                // Search & Filter Bar
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: 42,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: Center(
                          child: TextField(
                            textAlignVertical: TextAlignVertical.center,
                            onChanged: (val) =>
                                setState(() => _searchQuery = val),
                            style: GoogleFonts.poppins(fontSize: 12),
                            decoration: InputDecoration(
                              isDense: true,
                              hintText: 'Search documents in this folder...',
                              hintStyle: GoogleFonts.poppins(
                                fontSize: 12,
                                color: const Color(0xFF94A3B8),
                              ),
                              prefixIcon: const Icon(
                                Icons.search_rounded,
                                size: 18,
                                color: Color(0xFF64748B),
                              ),
                              prefixIconConstraints: const BoxConstraints(minWidth: 40, minHeight: 42),
                              border: InputBorder.none,
                              contentPadding:
                                  const EdgeInsets.symmetric(horizontal: 12),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                // Category Filter Pills
                if (categories.length > 1)
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: categories.map((cat) {
                        final isSelected = _selectedCategory == cat;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            showCheckmark: false,
                            label: Text(cat),
                            selected: isSelected,
                            onSelected: (selected) {
                              if (selected) {
                                setState(() => _selectedCategory = cat);
                              }
                            },
                            labelStyle: GoogleFonts.poppins(
                              fontSize: 11.5,
                              fontWeight: isSelected
                                  ? FontWeight.w600
                                  : FontWeight.w500,
                              color: isSelected
                                  ? Colors.white
                                  : const Color(0xFF475569),
                            ),
                            selectedColor: const Color(0xFF062AAE),
                            backgroundColor: Colors.white,
                            side: BorderSide(
                              color: isSelected
                                  ? const Color(0xFF062AAE)
                                  : const Color(0xFFE2E8F0),
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),

                const SizedBox(height: 16),

                // Documents List Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Folder Documents (${filteredDocs.length})',
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF0F172A),
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () => _showIssueDocumentDialog(ssmNo),
                      icon: const Icon(Icons.upload_file_rounded, size: 16),
                      label: Text(
                        'Issue / Upload File',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Document Cards or Empty State
                if (filteredDocs.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 40,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F5F9),
                            shape: BoxShape.circle,
                          ),
                          child: const Center(
                            child: Icon(
                              Icons.folder_open_rounded,
                              color: Color(0xFF94A3B8),
                              size: 28,
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          'No documents in this company folder yet',
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF1E293B),
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'When the client uploads Section 68 returns, director appointments, or statutory filings via the MySect app, they will automatically be filed in this company vault.',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: const Color(0xFF64748B),
                            height: 1.45,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  )
                else
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: 480,
                      mainAxisExtent: 104,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                    ),
                    itemCount: filteredDocs.length,
                    itemBuilder: (context, index) {
                      return _buildDocumentCard(context, filteredDocs[index]);
                    },
                  ),

                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ],
    );

    if (isDesktop) {
      return Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        body: Row(
          children: [
            SecretarySidebar(
              currentIndex: 2,
              onSelectTab: (idx) {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(
                    builder: (_) => MainNavigationShell(initialIndex: idx),
                  ),
                  (route) => false,
                );
              },
            ),
            const VerticalDivider(width: 1, thickness: 1, color: Color(0xFFE2E8F0)),
            Expanded(child: mainContent),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        top: true,
        bottom: false,
        child: mainContent,
      ),
    );
  },
);
      },
    );
  }

  Widget _buildCorporateMetric({
    required String label,
    required String value,
    required Color valueColor,
  }) {
    return Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: valueColor,
              height: 1,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 10,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF64748B),
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildDocumentCard(BuildContext context, ClientDocument doc) {
    final statusColor = _getStatusColor(doc.status);
    final statusBg = _getStatusBg(doc.status);
    final statusText = _getStatusText(doc.status);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => DocumentReviewDetailPage(document: doc),
              ),
            );
          },
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // PDF Icon
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEF2F2),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFFECACA)),
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.picture_as_pdf_rounded,
                      color: Color(0xFFDC2626),
                      size: 22,
                    ),
                  ),
                ),
                const SizedBox(width: 12),

                // Document Metadata (Wider appropriate size for folder name)
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        doc.title,
                        style: GoogleFonts.poppins(
                          fontSize: 12.5,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF0F172A),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Flexible(
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: const Color(0xFFEFF6FF),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                doc.category,
                                style: GoogleFonts.poppins(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF1D4ED8),
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                          if (doc.linkedFilingRef.isNotEmpty) ...[
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                doc.linkedFilingRef,
                                style: GoogleFonts.poppins(
                                  fontSize: 9.5,
                                  color: const Color(0xFF64748B),
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(
                            Icons.person_outline_rounded,
                            size: 11,
                            color: Color(0xFF94A3B8),
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              '${doc.uploadedBy} • ${doc.fileSize}',
                              style: GoogleFonts.poppins(
                                fontSize: 9.5,
                                color: const Color(0xFF64748B),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),

                // Review Status Badge & Document Keeping Menu
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: statusBg,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            statusText,
                            style: GoogleFonts.poppins(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: statusColor,
                            ),
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          doc.effectiveFolder,
                          style: GoogleFonts.poppins(
                            fontSize: 9.5,
                            color: const Color(0xFF64748B),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    PopupMenuButton<String>(
                      icon: const Icon(Icons.more_vert_rounded,
                          size: 18, color: Color(0xFF64748B)),
                      onSelected: (action) {
                        if (action == 'move') {
                          _showMoveFolderDialog(doc);
                        } else if (action == 'rename') {
                          _showRenameDocumentDialog(doc);
                        } else if (action == 'delete') {
                          _docService.deleteDocument(doc.id);
                        }
                      },
                      itemBuilder: (ctx) => [
                        PopupMenuItem(
                          value: 'move',
                          child: Text('Move to Folder',
                              style: GoogleFonts.poppins(fontSize: 12.5)),
                        ),
                        PopupMenuItem(
                          value: 'rename',
                          child: Text('Rename Document',
                              style: GoogleFonts.poppins(fontSize: 12.5)),
                        ),
                        PopupMenuItem(
                          value: 'delete',
                          child: Text('Delete Document',
                              style: GoogleFonts.poppins(
                                  fontSize: 12.5,
                                  color: const Color(0xFFDC2626))),
                        ),
                      ],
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

  void _showIssueDocumentDialog(String ssmNo) {
    final titleCtrl = TextEditingController();
    final catCtrl = TextEditingController(text: 'Board Resolution');
    final notesCtrl = TextEditingController();
    String selectedFolder = 'Corporate';
    const folders = ['Corporate', 'Accounting', 'Personal', 'Other', 'Unsorted'];

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: Colors.white,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text(
            'Issue / Upload Document to Vault',
            style:
                GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          content: SizedBox(
            width: 420,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleCtrl,
                  style: GoogleFonts.poppins(fontSize: 13),
                  decoration: InputDecoration(
                    labelText: 'Document File Name',
                    hintText: 'e.g. Certified_Section_68_Return.pdf',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: selectedFolder,
                  decoration: InputDecoration(
                    labelText: 'Target Vault Folder',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                  items: folders
                      .map((f) => DropdownMenuItem(
                            value: f,
                            child: Text(f,
                                style: GoogleFonts.poppins(fontSize: 13)),
                          ))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setDialogState(() => selectedFolder = v);
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: catCtrl,
                  style: GoogleFonts.poppins(fontSize: 13),
                  decoration: InputDecoration(
                    labelText: 'Category',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: notesCtrl,
                  maxLines: 2,
                  style: GoogleFonts.poppins(fontSize: 13),
                  decoration: InputDecoration(
                    labelText: 'Notes (Optional)',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10)),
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
                final title = titleCtrl.text.trim();
                if (title.isEmpty) return;
                Navigator.pop(ctx);
                await _docService.issueDocumentToCompanyVault(
                  title: title,
                  category: catCtrl.text.trim().isEmpty
                      ? 'Statutory Document'
                      : catCtrl.text.trim(),
                  folder: selectedFolder,
                  companyName: widget.companyName,
                  companySsmNo: ssmNo,
                  notes: notesCtrl.text.trim(),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF062AAE),
                foregroundColor: Colors.white,
              ),
              child: Text('Upload & Issue', style: GoogleFonts.poppins()),
            ),
          ],
        ),
      ),
    );
  }

  void _showMoveFolderDialog(ClientDocument doc) {
    final customCtrl = TextEditingController();
    String selected = doc.effectiveFolder;
    const baseFolders = [
      'Corporate',
      'Accounting',
      'Personal',
      'Other',
      'Unsorted',
    ];
    final options = {
      ...baseFolders,
      ..._docService.getCustomFolderNames(companyName: widget.companyName),
    }.toList();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: Colors.white,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text(
            'Move Document to Folder',
            style:
                GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                initialValue: options.contains(selected) ? selected : options.first,
                decoration: InputDecoration(
                  labelText: 'Select Folder',
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
                items: options
                    .map((f) => DropdownMenuItem(
                          value: f,
                          child:
                              Text(f, style: GoogleFonts.poppins(fontSize: 13)),
                        ))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setDialogState(() => selected = v);
                },
              ),
              const SizedBox(height: 12),
              TextField(
                controller: customCtrl,
                style: GoogleFonts.poppins(fontSize: 13),
                decoration: InputDecoration(
                  labelText: 'Or Create New Custom Folder',
                  hintText: 'e.g. Board Minutes 2026',
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10)),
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
              onPressed: () {
                final target = customCtrl.text.trim().isNotEmpty
                    ? customCtrl.text.trim()
                    : selected;
                Navigator.pop(ctx);
                _docService.moveDocument(doc.id, target);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF062AAE),
                foregroundColor: Colors.white,
              ),
              child: Text('Move', style: GoogleFonts.poppins()),
            ),
          ],
        ),
      ),
    );
  }

  void _showRenameDocumentDialog(ClientDocument doc) {
    final ctrl = TextEditingController(text: doc.title);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Rename Document',
          style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          style: GoogleFonts.poppins(fontSize: 13),
          decoration: InputDecoration(
            labelText: 'New Document Title',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel', style: GoogleFonts.poppins()),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              _docService.renameDocument(doc.id, ctrl.text);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF062AAE),
              foregroundColor: Colors.white,
            ),
            child: Text('Save', style: GoogleFonts.poppins()),
          ),
        ],
      ),
    );
  }

  Widget _buildFolderSlotsSection(
    BuildContext context,
    List<FolderDocumentSlot> slots,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'CLIENT FOLDER FILE SLOTS (${slots.length})',
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF475569),
                letterSpacing: 0.6,
              ),
            ),
            TextButton.icon(
              onPressed: () => _showAddFolderSlotDialog(context),
              icon: const Icon(Icons.add_rounded, size: 16),
              label: Text(
                'Add Slot',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFF062AAE),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (slots.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Text(
              'No folder slots set yet. Tap "Set Folder File" to add one (e.g. Director Personal Information).',
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: const Color(0xFF64748B),
              ),
            ),
          )
        else
          ...slots.map(
            (slot) => Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFF6FF),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      slot.folder,
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF062AAE),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          slot.title,
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF0F172A),
                          ),
                        ),
                        Text(
                          '${slot.subtitle} • ${slot.uploadedFiles.length} ${slot.uploadedFiles.length == 1 ? 'attachment' : 'attachments'}',
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            color: const Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.delete_outline_rounded,
                      size: 18,
                      color: Color(0xFFDC2626),
                    ),
                    tooltip: 'Remove slot',
                    onPressed: () => _docService.deleteFolderSlot(slot.id),
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(height: 16),
      ],
    );
  }

  Future<void> _showAddFolderSlotDialog(BuildContext context) async {
    final titleController = TextEditingController();
    final subtitleController = TextEditingController();
    final customFolderController = TextEditingController();
    String selectedFolder = 'Personal';

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final isCustom = selectedFolder == 'Custom Folder...';
            return AlertDialog(
              scrollable: true,
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              title: Text(
                'Set Client Folder File',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Folder',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    initialValue: selectedFolder,
                    items: [
                      'Accounting',
                      'Corporate',
                      'Personal',
                      'Other',
                      'Custom Folder...',
                    ]
                        .map(
                          (f) => DropdownMenuItem(
                            value: f,
                            child: Text(f, style: GoogleFonts.poppins(fontSize: 13)),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setDialogState(() => selectedFolder = v);
                    },
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                    ),
                  ),
                  if (isCustom) ...[
                    const SizedBox(height: 12),
                    TextField(
                      controller: customFolderController,
                      decoration: InputDecoration(
                        labelText: 'New Folder Name (e.g. Taxation)',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  TextField(
                    controller: titleController,
                    decoration: InputDecoration(
                      labelText: 'Title (e.g. Director Personal Information)',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: subtitleController,
                    decoration: InputDecoration(
                      labelText: 'Description (e.g. NRIC, Passport & Address Proof)',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: Text('Cancel', style: GoogleFonts.poppins()),
                ),
                ElevatedButton(
                  onPressed: () async {
                    final title = titleController.text.trim();
                    if (title.isEmpty) return;
                    final folderName = isCustom
                        ? (customFolderController.text.trim().isEmpty
                            ? 'Other'
                            : customFolderController.text.trim())
                        : selectedFolder;
                    final subtitle = subtitleController.text.trim().isEmpty
                        ? 'Supporting Documents • PDF'
                        : subtitleController.text.trim();
                    Navigator.pop(dialogContext);
                    await _docService.addFolderSlot(
                      folder: folderName,
                      companyName: widget.companyName,
                      title: title,
                      subtitle: subtitle,
                      requiredActions: 1,
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF062AAE),
                    foregroundColor: Colors.white,
                  ),
                  child: Text('Save', style: GoogleFonts.poppins()),
                ),
              ],
            );
          },
        );
      },
    );
    titleController.dispose();
    subtitleController.dispose();
    customFolderController.dispose();
  }
}
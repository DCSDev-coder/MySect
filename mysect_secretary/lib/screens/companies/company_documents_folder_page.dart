import '../../widgets/secretary_sidebar.dart';
import '../shell/main_navigation_shell.dart';
import '../../widgets/secretary_desktop_top_bar.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../models/client_document_model.dart';
import '../../services/secretary_compliance_service.dart';
import '../../services/secretary_document_service.dart';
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

                const SizedBox(height: 16),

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

                if (_selectedCategory == 'All' && _searchQuery.isEmpty) ...[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'CATEGORY FOLDERS (${categories.length - 1})',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF0F172A),
                          letterSpacing: 0.4,
                        ),
                      ),
                      TextButton.icon(
                        onPressed: _showAddVaultCategoryDialog,
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          minimumSize: const Size(0, 36),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        icon: const Icon(
                          Icons.create_new_folder_outlined,
                          size: 16,
                        ),
                        label: Text(
                          'Add Category',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ...categories.where((c) => c != 'All').map((folderName) {
                    final folderDocs = allCompanyDocs.where((doc) {
                      if (folderName == 'Attention') {
                        return doc.status ==
                                DocumentReviewStatus.moreDetailsNeeded ||
                            doc.status == DocumentReviewStatus.rejected;
                      }
                      if (folderName == 'Unsorted') {
                        return doc.folder == 'Unsorted' ||
                            (doc.folder == null &&
                                doc.effectiveFolder == 'Other');
                      }
                      return doc.effectiveFolder.toLowerCase() ==
                          folderName.toLowerCase();
                    }).length;
                    final folderSlots = _docService
                        .folderSlotsForCompany(widget.companyName)
                        .where(
                          (s) =>
                              s.folder.toLowerCase() ==
                              folderName.toLowerCase(),
                        )
                        .length;
                    final isAttention = folderName == 'Attention';
                    final folderColor = isAttention
                        ? const Color(0xFFDC2626)
                        : const Color(0xFF062AAE);

                    return InkWell(
                      onTap: () =>
                          setState(() => _selectedCategory = folderName),
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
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
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: folderColor.withValues(alpha: 0.08),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(
                                isAttention
                                    ? Icons.warning_amber_rounded
                                    : Icons.folder_rounded,
                                color: folderColor,
                                size: 22,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    folderName,
                                    style: GoogleFonts.poppins(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w600,
                                      color: const Color(0xFF0F172A),
                                    ),
                                  ),
                                  Text(
                                    '$folderDocs ${folderDocs == 1 ? 'file' : 'files'}${folderSlots > 0 ? ' • $folderSlots requested' : ''}',
                                    style: GoogleFonts.poppins(
                                      fontSize: 11,
                                      color: const Color(0xFF64748B),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(
                              Icons.chevron_right_rounded,
                              color: Color(0xFF94A3B8),
                              size: 20,
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ] else ...[
                  if (_selectedCategory != 'All')
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        children: [
                          InkWell(
                            onTap: () =>
                                setState(() => _selectedCategory = 'All'),
                            borderRadius: BorderRadius.circular(8),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF1F5F9),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.arrow_back_ios_new_rounded,
                                    size: 13,
                                    color: Color(0xFF062AAE),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'All Folders',
                                    style: GoogleFonts.poppins(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: const Color(0xFF062AAE),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              _selectedCategory,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.poppins(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: const Color(0xFF0F172A),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                  // Documents List Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          'Folder Documents (${filteredDocs.length})',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF0F172A),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      TextButton.icon(
                        onPressed: _showAddVaultCategoryDialog,
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          minimumSize: const Size(0, 36),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        icon: const Icon(
                          Icons.create_new_folder_outlined,
                          size: 16,
                        ),
                        label: Text(
                          'Add Category',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      TextButton.icon(
                        onPressed: () => _showIssueDocumentDialog(ssmNo),
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          minimumSize: const Size(0, 36),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        icon: const Icon(Icons.upload_file_rounded, size: 16),
                        label: Text(
                          'Upload File',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 10),

                // Secretary-Configured Vault Categories / Upload Slots
                Builder(
                  builder: (context) {
                    final allSlots =
                        _docService.folderSlotsForCompany(widget.companyName);
                    final visibleSlots = allSlots.where((s) {
                      if (_selectedCategory == 'All') return true;
                      return s.folder.toLowerCase() ==
                          _selectedCategory.toLowerCase();
                    }).toList();
                    if (visibleSlots.isEmpty) return const SizedBox.shrink();
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Requested Vault Categories (${visibleSlots.length})',
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF334155),
                            ),
                          ),
                          const SizedBox(height: 8),
                          ...visibleSlots.map((slot) => Container(
                                margin: const EdgeInsets.only(bottom: 8),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 10),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF8FAFC),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                      color: const Color(0xFFE2E8F0)),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.folder_special_rounded,
                                      size: 20,
                                      color: Color(0xFF062AAE),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Flexible(
                                                child: Text(
                                                  slot.title,
                                                  style: GoogleFonts.poppins(
                                                    fontSize: 12.5,
                                                    fontWeight: FontWeight.w700,
                                                    color: const Color(
                                                        0xFF0F172A),
                                                  ),
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              ),
                                              const SizedBox(width: 6),
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 6,
                                                        vertical: 2),
                                                decoration: BoxDecoration(
                                                  color:
                                                      const Color(0xFFEFF6FF),
                                                  borderRadius:
                                                      BorderRadius.circular(4),
                                                ),
                                                child: Text(
                                                  slot.folder,
                                                  style: GoogleFonts.poppins(
                                                    fontSize: 9.5,
                                                    fontWeight: FontWeight.w600,
                                                    color: const Color(
                                                        0xFF1D4ED8),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          if (slot.subtitle.isNotEmpty)
                                            Text(
                                              slot.subtitle,
                                              style: GoogleFonts.poppins(
                                                fontSize: 11,
                                                color: const Color(0xFF64748B),
                                              ),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          Text(
                                            '${slot.uploadedFiles.length} client upload(s)',
                                            style: GoogleFonts.poppins(
                                              fontSize: 10.5,
                                              fontWeight: FontWeight.w600,
                                              color: const Color(0xFF059669),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    IconButton(
                                      tooltip: 'Remove category',
                                      onPressed: () =>
                                          _docService.deleteFolderSlot(slot.id),
                                      icon: const Icon(
                                        Icons.delete_outline_rounded,
                                        size: 18,
                                        color: Color(0xFF94A3B8),
                                      ),
                                    ),
                                  ],
                                ),
                              )),
                        ],
                      ),
                    );
                  },
                ),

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
                      padding: EdgeInsets.zero,
                      constraints:
                          const BoxConstraints(minWidth: 28, minHeight: 28),
                      icon: const Icon(Icons.more_vert_rounded,
                          size: 18, color: Color(0xFF64748B)),
                      onSelected: (action) {
                        if (action == 'view') {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  DocumentReviewDetailPage(document: doc),
                            ),
                          );
                        } else if (action == 'reply') {
                          _showQuickReplyDialog(doc);
                        } else if (action == 'move') {
                          _showMoveFolderDialog(doc);
                        } else if (action == 'rename') {
                          _showRenameDocumentDialog(doc);
                        } else if (action == 'delete') {
                          _docService.deleteDocument(doc.id);
                        }
                      },
                      itemBuilder: (ctx) => [
                        PopupMenuItem(
                          value: 'view',
                          child: Text('View & Review Document',
                              style: GoogleFonts.poppins(fontSize: 12.5)),
                        ),
                        PopupMenuItem(
                          value: 'reply',
                          child: Text('Reply / Report Issue',
                              style: GoogleFonts.poppins(
                                  fontSize: 12.5,
                                  color: const Color(0xFF062AAE),
                                  fontWeight: FontWeight.w600)),
                        ),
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

  void _showQuickReplyDialog(ClientDocument doc) {
    final msgCtrl = TextEditingController();
    DocumentReviewStatus selectedDecision =
        DocumentReviewStatus.moreDetailsNeeded;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: Colors.white,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text(
            'Reply on ${doc.title}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style:
                GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.bold),
          ),
          content: SizedBox(
            width: 420,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<DocumentReviewStatus>(
                  initialValue: selectedDecision,
                  decoration: InputDecoration(
                    labelText: 'Action',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                  items: [
                    DropdownMenuItem(
                      value: DocumentReviewStatus.moreDetailsNeeded,
                      child: Text('Request Details / Reply',
                          style: GoogleFonts.poppins(fontSize: 13)),
                    ),
                    DropdownMenuItem(
                      value: DocumentReviewStatus.rejected,
                      child: Text('Reject & Request Replacement',
                          style: GoogleFonts.poppins(fontSize: 13)),
                    ),
                  ],
                  onChanged: (v) {
                    if (v != null) {
                      setDialogState(() => selectedDecision = v);
                    }
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: msgCtrl,
                  maxLines: 3,
                  autofocus: true,
                  style: GoogleFonts.poppins(fontSize: 13),
                  decoration: InputDecoration(
                    labelText: 'Reply / Issue Details to Client',
                    hintText: 'Explain what is missing or needs correction...',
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
                final msg = msgCtrl.text.trim();
                if (msg.isEmpty) return;
                Navigator.pop(ctx);
                await _docService.reviewDocument(
                  doc.id,
                  selectedDecision,
                  requestedDetails:
                      selectedDecision == DocumentReviewStatus.moreDetailsNeeded
                          ? msg
                          : null,
                  rejectionReason:
                      selectedDecision == DocumentReviewStatus.rejected
                          ? msg
                          : null,
                );
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Reply sent to client for ${doc.title}.',
                        style: GoogleFonts.poppins(fontSize: 12),
                      ),
                      backgroundColor: const Color(0xFF062AAE),
                    ),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF062AAE),
                foregroundColor: Colors.white,
              ),
              child: Text('Send Reply', style: GoogleFonts.poppins()),
            ),
          ],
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

  void _showAddVaultCategoryDialog() {
    const parentFolders = ['Personal', 'Corporate', 'Accounting', 'Other'];
    String selectedFolder = parentFolders.contains(_selectedCategory)
        ? _selectedCategory
        : 'Personal';
    final titleCtrl = TextEditingController();
    final subtitleCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: Colors.white,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          title: Text(
            'Add Vault Category',
            style:
                GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          content: SizedBox(
            width: 420,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: selectedFolder,
                  decoration: InputDecoration(
                    labelText: 'Parent Vault Folder',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  items: parentFolders
                      .map((f) => DropdownMenuItem(
                            value: f,
                            child: Text(f, style: GoogleFonts.poppins(fontSize: 13)),
                          ))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setDialogState(() => selectedFolder = v);
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: titleCtrl,
                  autofocus: true,
                  style: GoogleFonts.poppins(fontSize: 13),
                  decoration: InputDecoration(
                    labelText: 'Category / Upload Title',
                    hintText: 'e.g. Personal Information',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: subtitleCtrl,
                  maxLines: 2,
                  style: GoogleFonts.poppins(fontSize: 13),
                  decoration: InputDecoration(
                    labelText: 'Client Upload Instructions (Optional)',
                    hintText: 'e.g. Upload NRIC / Passport copy for director KYC.',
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
                final title = titleCtrl.text.trim();
                if (title.isEmpty) return;
                final subtitle = subtitleCtrl.text.trim().isNotEmpty
                    ? subtitleCtrl.text.trim()
                    : 'Upload required document under $selectedFolder.';
                Navigator.pop(ctx);
                await _docService.addFolderSlot(
                  folder: selectedFolder,
                  companyName: widget.companyName,
                  title: title,
                  subtitle: subtitle,
                  requiredActions: 1,
                );
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Added "$title" under $selectedFolder vault',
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
              child: Text('Add Category', style: GoogleFonts.poppins()),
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
}
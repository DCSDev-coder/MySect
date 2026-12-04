import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../services/company_workspace_service.dart';
import '../../services/secretary_document_service.dart';
import '../../models/secretary_subscription_model.dart';
import '../../services/secretary_compliance_service.dart';
import '../../models/client_document_model.dart';
import 'company_documents_folder_page.dart';
import 'widgets/secretary_documents_vault_view.dart';

class ClientCompaniesTab extends StatefulWidget {
  const ClientCompaniesTab({super.key});

  @override
  State<ClientCompaniesTab> createState() => _ClientCompaniesTabState();
}

class _ClientCompaniesTabState extends State<ClientCompaniesTab> {
  final SecretaryDocumentService _docService = SecretaryDocumentService.instance;
  final SecretaryComplianceService _compService = SecretaryComplianceService.instance;
  final CompanyWorkspaceService _workspaceService = CompanyWorkspaceService.instance;
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedEntityStatus = 'All'; // All | Dormant | Strike Off
  String _selectedFilter = 'All'; // All | Action Needed | Pending | Up to Date
  bool _sortAscending = true; // true: A-Z, false: Z-A
  bool _isCompactView = false;
  bool _showScrollToTop = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _searchController.dispose();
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

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_docService, _compService, _workspaceService]),
      builder: (context, _) {
        final allCompanies = List<String>.from(_docService.clientCompanies)
          ..sort((a, b) {
            final cmp = a.toLowerCase().compareTo(b.toLowerCase());
            return _sortAscending ? cmp : -cmp;
          });

        final filteredCompanies = allCompanies.where((comp) {
          final compDocs = _docService.documents.where((d) => d.companyName == comp).toList();
          final ssmNo = compDocs.isNotEmpty ? compDocs.first.companySsmNo : '';
          final pendingCount = compDocs.where((d) => d.status == DocumentReviewStatus.pendingReview).length;
          final moreDetailsCount = compDocs.where((d) => d.status == DocumentReviewStatus.moreDetailsNeeded).length;
          final rejectedCount = compDocs.where((d) => d.status == DocumentReviewStatus.rejected).length;
          final billingCo = _docService.billingCompanies.firstWhere(
            (c) => c.name.toLowerCase().trim() == comp.toLowerCase().trim(),
            orElse: () => SsmBillingCompany(
              id: '',
              name: comp,
              registrationNo: ssmNo,
              entityType: 'Sdn. Bhd.',
              onboardedDate: '15 Jan 2024',
              nextFilingDate: '30 Jun 2026',
              isPaidForMonth: true,
            ),
          );

          if (_selectedEntityStatus != 'All') {
            if (billingCo.status.toLowerCase() != _selectedEntityStatus.toLowerCase()) {
              return false;
            }
          }

          if (_searchQuery.isNotEmpty) {
            final q = _searchQuery.toLowerCase();
            final matchesName = comp.toLowerCase().contains(q);
            final matchesSsm = ssmNo.toLowerCase().contains(q);
            if (!matchesName && !matchesSsm) return false;
          }

          if (_selectedFilter == 'Action Needed') {
            return moreDetailsCount > 0 || rejectedCount > 0 || !billingCo.isPaidForMonth;
          } else if (_selectedFilter == 'Pending') {
            return pendingCount > 0;
          } else if (_selectedFilter == 'Up to Date') {
            return pendingCount == 0 && moreDetailsCount == 0 && rejectedCount == 0 && billingCo.isPaidForMonth;
          }
          return true;
        }).toList();

        final actionNeededCount = allCompanies.where((comp) {
          final compDocs = _docService.documents.where((d) => d.companyName == comp).toList();
          final billingCo = _docService.billingCompanies.firstWhere(
            (c) => c.name.toLowerCase().trim() == comp.toLowerCase().trim(),
            orElse: () => SsmBillingCompany(
              id: '',
              name: comp,
              registrationNo: '',
              entityType: 'Sdn. Bhd.',
              onboardedDate: '15 Jan 2024',
              nextFilingDate: '30 Jun 2026',
              isPaidForMonth: true,
            ),
          );
          final hasIssues = compDocs.any((d) =>
              d.status == DocumentReviewStatus.moreDetailsNeeded ||
              d.status == DocumentReviewStatus.rejected);
          return hasIssues || !billingCo.isPaidForMonth;
        }).length;

        final pendingCompaniesCount = allCompanies.where((comp) {
          final compDocs = _docService.documents.where((d) => d.companyName == comp).toList();
          return compDocs.any((d) => d.status == DocumentReviewStatus.pendingReview);
        }).length;

        final upToDateCount = allCompanies.where((comp) {
          final compDocs = _docService.documents.where((d) => d.companyName == comp).toList();
          final billingCo = _docService.billingCompanies.firstWhere(
            (c) => c.name.toLowerCase().trim() == comp.toLowerCase().trim(),
            orElse: () => SsmBillingCompany(
              id: '',
              name: comp,
              registrationNo: '',
              entityType: 'Sdn. Bhd.',
              onboardedDate: '15 Jan 2024',
              nextFilingDate: '30 Jun 2026',
              isPaidForMonth: true,
            ),
          );
          final hasPending = compDocs.any((d) => d.status == DocumentReviewStatus.pendingReview);
          final hasIssues = compDocs.any((d) =>
              d.status == DocumentReviewStatus.moreDetailsNeeded ||
              d.status == DocumentReviewStatus.rejected);
          return !hasPending && !hasIssues && billingCo.isPaidForMonth;
        }).length;

        return Scaffold(
          backgroundColor: Colors.white,
          floatingActionButton: _workspaceService.vaultMode == 'New Company'
              ? FloatingActionButton(
                  heroTag: 'new_company_send_link_fab',
                  onPressed: () => _showSendLinkDialog(context),
                  backgroundColor: const Color(0xFF062AAE),
                  foregroundColor: Colors.white,
                  shape: const CircleBorder(),
                  elevation: 3,
                  tooltip: 'Send Link',
                  child: const Icon(Icons.add_rounded, size: 24),
                )
              : (_showScrollToTop
                  ? FloatingActionButton.small(
                      heroTag: 'company_vaults_scroll_top',
                      onPressed: _scrollToTop,
                      backgroundColor: const Color(0xFF062AAE),
                      foregroundColor: Colors.white,
                      elevation: 3,
                      tooltip: 'Scroll to top',
                      child: const Icon(Icons.arrow_upward_rounded, size: 20),
                    )
                  : null),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (_workspaceService.vaultMode == 'New Company')
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Text(
                          'New Company Confirmation',
                          style: GoogleFonts.poppins(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF0F172A),
                          ),
                        ),
                      ),

                    if (_workspaceService.vaultMode == 'Documents') ...[
                    // Search Bar + Single Filter/Sort/View Button
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            height: 42,
                            decoration: BoxDecoration(
                              color: const Color(0xFFF8FAFC),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: const Color(0xFFE2E8F0)),
                            ),
                            child: Center(
                              child: TextField(
                                controller: _searchController,
                                textAlignVertical: TextAlignVertical.center,
                                onChanged: (val) => setState(() => _searchQuery = val.trim()),
                                style: GoogleFonts.poppins(fontSize: 12.5),
                                decoration: InputDecoration(
                                  isDense: true,
                                  hintText: 'Search companies by name or SSM No...',
                                  hintStyle: GoogleFonts.poppins(fontSize: 12, color: const Color(0xFF94A3B8)),
                                  prefixIcon: const Icon(Icons.search_rounded, size: 18, color: Color(0xFF64748B)),
                                  prefixIconConstraints: const BoxConstraints(minWidth: 40, minHeight: 42),
                                  suffixIcon: _searchQuery.isNotEmpty
                                      ? IconButton(
                                          icon: const Icon(Icons.clear_rounded, size: 16),
                                          onPressed: () {
                                            _searchController.clear();
                                            setState(() => _searchQuery = '');
                                          },
                                        )
                                      : null,
                                  suffixIconConstraints: const BoxConstraints(minWidth: 36, minHeight: 42),
                                  border: InputBorder.none,
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Tooltip(
                          message: 'Filter, Sort & View',
                          child: InkWell(
                            onTap: () => _showVaultOptionsSheet(
                              context,
                              totalCount: allCompanies.length,
                              actionNeededCount: actionNeededCount,
                              pendingCount: pendingCompaniesCount,
                              upToDateCount: upToDateCount,
                            ),
                            borderRadius: BorderRadius.circular(12),
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                Container(
                                  height: 42,
                                  width: 42,
                                  decoration: BoxDecoration(
                                    color: (_selectedFilter != 'All' ||
                                            _selectedEntityStatus != 'All')
                                        ? const Color(0xFF062AAE)
                                        : const Color(0xFFF8FAFC),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: (_selectedFilter != 'All' ||
                                              _selectedEntityStatus != 'All')
                                          ? const Color(0xFF062AAE)
                                          : const Color(0xFFE2E8F0),
                                    ),
                                  ),
                                  child: Icon(
                                    Icons.tune_rounded,
                                    size: 20,
                                    color: (_selectedFilter != 'All' ||
                                            _selectedEntityStatus != 'All')
                                        ? Colors.white
                                        : const Color(0xFF0F172A),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    ],
                  ],
                ),
              ),
              if (_workspaceService.vaultMode == 'New Company')
                Expanded(child: _buildNewCompaniesView(context))
              else if (_workspaceService.vaultMode == 'Secretary Documents')
                const Expanded(child: SecretaryDocumentsVaultView())
              else
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final isDesktop = constraints.maxWidth >= 768;

                    if (filteredCompanies.isEmpty) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 52,
                                height: 52,
                                decoration: const BoxDecoration(
                                  color: Color(0xFFF1F5F9),
                                  shape: BoxShape.circle,
                                ),
                                child: const Center(
                                  child: Icon(Icons.search_off_rounded, color: Color(0xFF94A3B8), size: 26),
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'No companies found',
                                style: GoogleFonts.poppins(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: const Color(0xFF0F172A),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'No client companies match "$_searchQuery"',
                                style: GoogleFonts.poppins(fontSize: 12, color: const Color(0xFF64748B)),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 14),
                              TextButton(
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() {
                                    _searchQuery = '';
                                    _selectedFilter = 'All';
                                  });
                                },
                                child: Text(
                                  'Clear Search & Filter',
                                  style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.bold, color: const Color(0xFF062AAE)),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    if (_isCompactView) {
                      return ListView.separated(
                        controller: _scrollController,
                        padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
                        itemCount: filteredCompanies.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 6),
                        itemBuilder: (context, index) {
                          return _buildCompactCompanyRow(
                            context,
                            filteredCompanies[index],
                          );
                        },
                      );
                    }

                    if (isDesktop) {
                      final cols = constraints.maxWidth >= 920 ? 3 : 2;
                      final rowCount = (filteredCompanies.length / cols).ceil();
                      return ListView.builder(
                        controller: _scrollController,
                        padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
                        itemCount: rowCount,
                        itemBuilder: (context, rowIndex) {
                          final start = rowIndex * cols;
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                for (int c = 0; c < cols; c++) ...[
                                  if (c > 0) const SizedBox(width: 16),
                                  Expanded(
                                    child: start + c < filteredCompanies.length
                                        ? _buildCompanyCard(
                                            context,
                                            filteredCompanies[start + c],
                                            isGrid: true,
                                          )
                                        : const SizedBox.shrink(),
                                  ),
                                ],
                              ],
                            ),
                          );
                        },
                      );
                    } else {
                      return ListView.builder(
                        controller: _scrollController,
                        padding: const EdgeInsets.fromLTRB(16, 6, 16, 20),
                        itemCount: filteredCompanies.length,
                        itemBuilder: (context, index) {
                          final compName = filteredCompanies[index];
                          return _buildCompanyCard(context, compName, isGrid: false);
                        },
                      );
                    }
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
  void _showVaultOptionsSheet(
    BuildContext context, {
    required int totalCount,
    required int actionNeededCount,
    required int pendingCount,
    required int upToDateCount,
  }) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            void updateState(VoidCallback fn) {
              setState(fn);
              setSheetState(() {});
            }

            return SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        margin: const EdgeInsets.only(bottom: 14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFCBD5E1),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Filter, Sort & View',
                          style: GoogleFonts.poppins(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF0F172A),
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            updateState(() {
                              _selectedEntityStatus = 'All';
                              _selectedFilter = 'All';
                              _sortAscending = true;
                              _isCompactView = false;
                            });
                          },
                          child: Text(
                            'Reset All',
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF062AAE),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'View',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF475569),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        _buildOptionPill(
                          label: 'Cards',
                          icon: Icons.grid_view_rounded,
                          selected: !_isCompactView,
                          onTap: () => updateState(() => _isCompactView = false),
                        ),
                        const SizedBox(width: 8),
                        _buildOptionPill(
                          label: 'List',
                          icon: Icons.view_list_rounded,
                          selected: _isCompactView,
                          onTap: () => updateState(() => _isCompactView = true),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Sort By',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF475569),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        _buildOptionPill(
                          label: 'A–Z',
                          icon: Icons.sort_by_alpha_rounded,
                          selected: _sortAscending,
                          onTap: () => updateState(() => _sortAscending = true),
                        ),
                        const SizedBox(width: 8),
                        _buildOptionPill(
                          label: 'Z–A',
                          icon: Icons.sort_by_alpha_rounded,
                          selected: !_sortAscending,
                          onTap: () => updateState(() => _sortAscending = false),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Company Status',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF475569),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final status in const ['All', 'Dormant', 'Strike Off'])
                          _buildOptionPill(
                            label: status,
                            selected: _selectedEntityStatus == status,
                            onTap: () => updateState(() => _selectedEntityStatus = status),
                          ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Document & Compliance Status',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF475569),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _buildOptionPill(
                          label: 'All ($totalCount)',
                          selected: _selectedFilter == 'All',
                          onTap: () => updateState(() => _selectedFilter = 'All'),
                        ),
                        _buildOptionPill(
                          label: 'Action Needed ($actionNeededCount)',
                          selected: _selectedFilter == 'Action Needed',
                          onTap: () => updateState(() => _selectedFilter = 'Action Needed'),
                        ),
                        _buildOptionPill(
                          label: 'Pending ($pendingCount)',
                          selected: _selectedFilter == 'Pending',
                          onTap: () => updateState(() => _selectedFilter = 'Pending'),
                        ),
                        _buildOptionPill(
                          label: 'Up to Date ($upToDateCount)',
                          selected: _selectedFilter == 'Up to Date',
                          onTap: () => updateState(() => _selectedFilter = 'Up to Date'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(sheetCtx),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF062AAE),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: Text(
                          'Done',
                          style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildOptionPill({
    required String label,
    IconData? icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF062AAE) : const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? const Color(0xFF062AAE) : const Color(0xFFE2E8F0),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 15, color: selected ? Colors.white : const Color(0xFF475569)),
              const SizedBox(width: 5),
            ],
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: selected ? Colors.white : const Color(0xFF475569),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showSendLinkDialog(BuildContext context) {
    final nameCtrl = TextEditingController();
    final emailCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogCtx) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text(
            'Send Temporary Registration Link',
            style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w700),
          ),
          content: SizedBox(
            width: 400,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  style: GoogleFonts.poppins(fontSize: 12.5),
                  decoration: InputDecoration(
                    labelText: 'Proposed / New Company Name',
                    labelStyle: GoogleFonts.poppins(fontSize: 12),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  style: GoogleFonts.poppins(fontSize: 12.5),
                  decoration: InputDecoration(
                    labelText: 'Director / Client Email',
                    labelStyle: GoogleFonts.poppins(fontSize: 12),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogCtx),
              child: Text('Cancel', style: GoogleFonts.poppins(fontSize: 12)),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF062AAE),
                foregroundColor: Colors.white,
              ),
              icon: const Icon(Icons.send_rounded, size: 15),
              label: Text('Send & Copy Link', style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600)),
              onPressed: () {
                if (nameCtrl.text.trim().isEmpty || emailCtrl.text.trim().isEmpty) {
                  return;
                }
                final reg = _workspaceService.sendNewCompanyRegistrationLink(
                  proposedName: nameCtrl.text.trim(),
                  directorEmail: emailCtrl.text.trim(),
                );
                Clipboard.setData(ClipboardData(text: reg.registrationLink));
                Navigator.pop(dialogCtx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Temporary link sent & copied: ${reg.registrationLink}',
                      style: GoogleFonts.poppins(fontSize: 12),
                    ),
                    backgroundColor: const Color(0xFF059669),
                  ),
                );
              },
            ),
          ],
        );
      },
    );
  }

  Widget _buildNewCompaniesView(BuildContext context) {
    final regs = _workspaceService.newCompanyRegistrations;
    if (regs.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: const BoxDecoration(
                  color: Color(0xFFEFF6FF),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.add_business_rounded, color: Color(0xFF062AAE), size: 28),
              ),
              const SizedBox(height: 12),
              Text(
                'No New Company Confirmations Yet',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Tap the + button below to email a temporary registration link to a new company.',
                style: GoogleFonts.poppins(fontSize: 12, color: const Color(0xFF64748B)),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
      itemCount: regs.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final reg = regs[index];
        final isApproved = reg.status == 'Approved';
        final isRejected = reg.status == 'Rejected';
        final Color statusColor = isApproved
            ? const Color(0xFF059669)
            : (isRejected
                ? const Color(0xFFDC2626)
                : const Color(0xFFD97706));
        final Color statusBg = isApproved
            ? const Color(0xFFECFDF5)
            : (isRejected
                ? const Color(0xFFFEF2F2)
                : const Color(0xFFFFFBEB));

        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFF6FF),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.business_rounded,
                      color: Color(0xFF062AAE),
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                reg.proposedName,
                                style: GoogleFonts.poppins(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF0F172A),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: statusBg,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                reg.status,
                                style: GoogleFonts.poppins(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w600,
                                  color: statusColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Wrap(
                          spacing: 12,
                          runSpacing: 4,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.badge_outlined,
                                  size: 13,
                                  color: Color(0xFF64748B),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  'SSM: ${reg.ssmNo}',
                                  style: GoogleFonts.poppins(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w500,
                                    color: const Color(0xFF475569),
                                  ),
                                ),
                              ],
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.calendar_today_rounded,
                                  size: 12,
                                  color: Color(0xFF64748B),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  DateFormat('dd MMM yyyy').format(reg.sentAt),
                                  style: GoogleFonts.poppins(
                                    fontSize: 11.5,
                                    color: const Color(0xFF64748B),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          reg.directorEmail,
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
              if (!isApproved && !isRejected) ...[
                const SizedBox(height: 10),
                const Divider(height: 1, color: Color(0xFFF1F5F9)),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () {
                        _workspaceService.rejectNewCompanyRegistration(reg.id);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Rejected ${reg.proposedName}',
                              style: GoogleFonts.poppins(fontSize: 12),
                            ),
                            backgroundColor: const Color(0xFFDC2626),
                          ),
                        );
                      },
                      icon: const Icon(Icons.close_rounded, size: 15),
                      label: Text(
                        'Reject',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFFDC2626),
                        side: const BorderSide(color: Color(0xFFFECACA)),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(9),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton.icon(
                      onPressed: () {
                        _workspaceService.approveNewCompanyRegistration(reg.id);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Approved ${reg.proposedName}',
                              style: GoogleFonts.poppins(fontSize: 12),
                            ),
                            backgroundColor: const Color(0xFF059669),
                          ),
                        );
                      },
                      icon: const Icon(Icons.check_rounded, size: 15),
                      label: Text(
                        'Approve',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF059669),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(9),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildCompactCompanyRow(BuildContext context, String compName) {
    final compDocs = _docService.documents.where((d) => d.companyName == compName).toList();
    final pendingCount = compDocs.where((d) => d.status == DocumentReviewStatus.pendingReview).length;
    final moreDetailsCount = compDocs.where((d) => d.status == DocumentReviewStatus.moreDetailsNeeded).length;
    final rejectedCount = compDocs.where((d) => d.status == DocumentReviewStatus.rejected).length;
    final ssmNo = compDocs.isNotEmpty ? compDocs.first.companySsmNo : 'SSM Registered';
    final companyTasks = _compService.getTasksForCompany(compName);
    final billingCo = _docService.billingCompanies.firstWhere(
      (c) => c.name.toLowerCase().trim() == compName.toLowerCase().trim(),
      orElse: () => SsmBillingCompany(
        id: '',
        name: compName,
        registrationNo: ssmNo,
        entityType: 'Sdn. Bhd.',
        onboardedDate: '15 Jan 2024',
        nextFilingDate: '30 Jun 2026',
        isPaidForMonth: true,
      ),
    );

    final hasActionNeeded = moreDetailsCount > 0 || rejectedCount > 0 || !billingCo.isPaidForMonth;
    final Color statusColor = hasActionNeeded
        ? const Color(0xFFDC2626)
        : (pendingCount > 0 ? const Color(0xFFD97706) : const Color(0xFF059669));
    final String statusLabel = hasActionNeeded
        ? 'Action'
        : (pendingCount > 0 ? '$pendingCount Pending' : 'Up to Date');

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => CompanyDocumentsFolderPage(companyName: compName),
            ),
          );
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(color: statusColor, shape: BoxShape.circle),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      compName,
                      style: GoogleFonts.poppins(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF0F172A),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      ssmNo,
                      style: GoogleFonts.poppins(
                        fontSize: 10.5,
                        color: const Color(0xFF64748B),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              if (companyTasks.isNotEmpty) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: Text(
                    DateFormat('dd MMM').format(companyTasks.first.dueDate),
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF1E40AF),
                    ),
                  ),
                ),
              ],
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  statusLabel,
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: statusColor,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              const Icon(Icons.chevron_right_rounded, size: 18, color: Color(0xFF94A3B8)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCompanyCard(BuildContext context, String compName, {bool isGrid = false}) {
    final compDocs = _docService.documents.where((d) => d.companyName == compName).toList();
    final pendingCount = compDocs.where((d) => d.status == DocumentReviewStatus.pendingReview).length;
    final moreDetailsCount = compDocs.where((d) => d.status == DocumentReviewStatus.moreDetailsNeeded).length;
    final rejectedCount = compDocs.where((d) => d.status == DocumentReviewStatus.rejected).length;
    final ssmNo = compDocs.isNotEmpty ? compDocs.first.companySsmNo : 'Sdn Bhd';
    final companyTasks = _compService.getTasksForCompany(compName);
    final billingCo = _docService.billingCompanies.firstWhere(
      (c) => c.name.toLowerCase().trim() == compName.toLowerCase().trim(),
      orElse: () => SsmBillingCompany(
        id: '',
        name: compName,
        registrationNo: ssmNo,
        entityType: 'Sdn. Bhd.',
        onboardedDate: '15 Jan 2024',
        nextFilingDate: '30 Jun 2026',
        isPaidForMonth: true,
      ),
    );

    final hasActionNeeded = moreDetailsCount > 0 || rejectedCount > 0 || !billingCo.isPaidForMonth;

    String tabText;
    Color tabBg;
    Color tabBorderColor;
    Color tabTextColor;
    IconData tabIcon;

    if (hasActionNeeded) {
      tabText = 'ACTION NEEDED';
      tabIcon = Icons.error_outline_rounded;
      tabBg = const Color(0xFFFEF2F2);
      tabBorderColor = const Color(0xFFFECACA);
      tabTextColor = const Color(0xFFDC2626);
    } else if (pendingCount > 0) {
      tabText = pendingCount == 1 ? '1 PENDING' : '$pendingCount PENDING';
      tabIcon = Icons.schedule_rounded;
      tabBg = const Color(0xFFFEF3C7);
      tabBorderColor = const Color(0xFFFDE68A);
      tabTextColor = const Color(0xFFD97706);
    } else {
      tabText = 'UP TO DATE';
      tabIcon = Icons.check_circle_outline_rounded;
      tabBg = const Color(0xFFECFDF5);
      tabBorderColor = const Color(0xFFA7F3D0);
      tabTextColor = const Color(0xFF059669);
    }

    Widget folderCard = Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.only(
          topRight: Radius.circular(14),
          bottomLeft: Radius.circular(14),
          bottomRight: Radius.circular(14),
        ),
        border: Border.all(color: Colors.grey.shade300, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => CompanyDocumentsFolderPage(companyName: compName),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                // Header Row: Folder Emblem, Name & SSM
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF062AAE).withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFF062AAE).withValues(alpha: 0.15)),
                      ),
                      child: const Icon(
                        Icons.folder_shared_rounded,
                        color: Color(0xFF062AAE),
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            compName,
                            style: GoogleFonts.poppins(
                              fontSize: 13.5,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 1),
                          Text(
                            ssmNo,
                            style: GoogleFonts.poppins(
                              fontSize: 10.5,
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
                if (!billingCo.isPaidForMonth) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFFBEB),
                          borderRadius: BorderRadius.circular(5),
                          border: Border.all(color: const Color(0xFFFDE68A)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.warning_amber_rounded,
                              size: 11,
                              color: Color(0xFFD97706),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'May 2026 Plan: RM 50 Due',
                              style: GoogleFonts.poppins(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF92400E),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 8),

                // Next Upcoming Statutory Milestone or Empty Placeholder in Grid
                if (companyTasks.isNotEmpty) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.event_available_rounded, size: 13, color: Color(0xFF062AAE)),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'Next: ${companyTasks.first.title}',
                            style: GoogleFonts.poppins(fontSize: 10.5, fontWeight: FontWeight.w600, color: Colors.black87),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEFF6FF),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            DateFormat('dd MMM').format(companyTasks.first.dueDate),
                            style: GoogleFonts.poppins(fontSize: 9.5, fontWeight: FontWeight.bold, color: const Color(0xFF1E40AF)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ] else if (isGrid) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.calendar_today_outlined, size: 13, color: Color(0xFF94A3B8)),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'No upcoming statutory deadline',
                            style: GoogleFonts.poppins(fontSize: 10.5, color: const Color(0xFF64748B)),
                            overflow: TextOverflow.ellipsis,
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
      ),
    );

    return Container(
      margin: isGrid ? EdgeInsets.zero : const EdgeInsets.only(bottom: 16),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 24),
              folderCard,
            ],
          ),
          Positioned(
            top: 0,
            left: 0,
            child: Container(
              height: 25.5,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: tabBg,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(9),
                  topRight: Radius.circular(13),
                ),
                border: Border(
                  top: BorderSide(color: tabBorderColor, width: 1.2),
                  left: BorderSide(color: tabBorderColor, width: 1.2),
                  right: BorderSide(color: tabBorderColor, width: 1.2),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    tabIcon,
                    size: 13,
                    color: tabTextColor,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    tabText,
                    style: GoogleFonts.poppins(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                      color: tabTextColor,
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
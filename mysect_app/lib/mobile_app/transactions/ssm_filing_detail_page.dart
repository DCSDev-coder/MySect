import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../files/add_file_menu.dart';
import '../models/ssm_filing_model.dart';
import '../services/company_service.dart';
import '../services/secretary_document_service.dart';
import '../services/ssm_filing_service.dart';
import '../widgets/app_top_header.dart';

class SsmFilingDetailPage extends StatefulWidget {
  final String filingId;

  const SsmFilingDetailPage({super.key, required this.filingId});

  @override
  State<SsmFilingDetailPage> createState() => _SsmFilingDetailPageState();
}

class _SsmFilingDetailPageState extends State<SsmFilingDetailPage> {
  final ScrollController _scrollController = ScrollController();
  final List<String> _newlyAttachedFiles = [];

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: SsmFilingService.instance,
      builder: (context, _) {
        final filings = SsmFilingService.instance.filings;
        final filingIndex = filings.indexWhere((f) => f.id == widget.filingId);

        if (filingIndex == -1) {
          return Scaffold(
            backgroundColor: const Color(0xFFF8FAFC),
            body: SafeArea(
              top: false,
              child: Column(
                children: [
                  const AppTopHeader(),
                  Padding(
                    padding: const EdgeInsets.only(
                      left: AppTopHeader.horizontalPadding,
                      right: AppTopHeader.horizontalPadding,
                      bottom: 8.0,
                    ),
                    child: Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black87, size: 20),
                          onPressed: () => Navigator.pop(context),
                          padding: const EdgeInsets.all(10),
                            constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'Submission Not Found',
                          style: AppTopHeader.pageTitleStyle(),
                        ),
                      ],
                    ),
                  ),
                  const Expanded(
                    child: Center(
                      child: Text('This file submission could not be found.'),
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        final filing = filings[filingIndex];

        return Scaffold(
          backgroundColor: const Color(0xFFF8FAFC),
          body: SafeArea(
            top: false,
            child: Column(
              children: [
                const AppTopHeader(),
                Padding(
                  padding: const EdgeInsets.only(
                    left: AppTopHeader.horizontalPadding,
                    right: AppTopHeader.horizontalPadding,
                    bottom: 12.0,
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black87, size: 20),
                        onPressed: () => Navigator.pop(context),
                        padding: const EdgeInsets.all(10),
                            constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              filing.referenceNo,
                              style: AppTopHeader.pageTitleStyle(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              filing.companyName,
                              style: GoogleFonts.poppins(
                                fontSize: 11,
                                color: Colors.grey.shade600,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                // Main Scrollable Content
                Expanded(
                child: ListView(
                  controller: _scrollController,
                  padding: const EdgeInsets.all(16),
                  children: [
                    // Status Hero Card
                    _buildStatusHeroCard(filing),
                    const SizedBox(height: 16),

                    // LHDN Document Stamping Card
                    _buildStampingCard(filing),
                    const SizedBox(height: 16),

                    if (filing.status == SsmFilingStatus.waitingClientApproval) ...[
                      _buildDirectorApprovalBanner(filing),
                      const SizedBox(height: 16),
                    ],

                    // Licensed Secretary Card
                    _buildSecretaryCard(filing),
                    const SizedBox(height: 16),

                    // Visual Progress Tracker
                    _buildProgressStepper(filing),
                    const SizedBox(height: 16),

                    // Attached Files Section
                    _buildAttachedFilesSection(filing),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
      },
    );
  }




  Widget _buildStampingCard(SsmFiling filing) {
    if (filing.hasStamping) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFDDD6FE)),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF7C3AED).withValues(alpha: 0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF5F3FF),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.approval_rounded, color: Color(0xFF7C3AED), size: 20),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'OFFICIAL LHDN STAMPING',
                              style: GoogleFonts.poppins(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.8,
                                color: const Color(0xFF7C3AED),
                              ),
                            ),
                            _ExpandableHoverText(
                              text: filing.stampingCategory ?? 'Document Stamping',
                              collapsedMaxLines: 1,
                              style: GoogleFonts.poppins(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: const Color(0xFF0F172A),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xFFECFDF5),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: const Color(0xFFA7F3D0)),
                  ),
                  child: Text(
                    'PAID RM ${filing.stampingFee.toStringAsFixed(2)}',
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF047857),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('LHDN Cert Reference:', style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey.shade600)),
                      Text(
                        filing.stampingCertNo ?? 'Pending Issuance',
                        style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.bold, color: const Color(0xFF7C3AED)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Stamping Status:', style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey.shade600)),
                      Text(
                        filing.stampingStatus ?? 'Pending LHDN Stamping',
                        style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w600, color: const Color(0xFF059669)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Payment Status:', style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey.shade600)),
                      Text(
                        filing.stampingPaymentStatus ?? 'Paid',
                        style: GoogleFonts.poppins(fontSize: 11, color: const Color(0xFF334155)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Color(0xFF7C3AED)),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  padding: const EdgeInsets.symmetric(vertical: 8),
                ),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      dismissDirection: DismissDirection.down,
                      duration: const Duration(seconds: 3),
                      content: Row(
                        children: [
                          const Icon(Icons.download_done_rounded, color: Colors.white, size: 16),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Downloading LHDN Digital Stamping Certificate (${filing.stampingCertNo})...',
                              style: GoogleFonts.poppins(fontSize: 12),
                            ),
                          ),
                        ],
                      ),
                      backgroundColor: const Color(0xFF062AAE),
                    ),
                  );
                },
                icon: const Icon(Icons.download_rounded, size: 16, color: Color(0xFF7C3AED)),
                label: Text(
                  'Download Official LHDN Stamp Certificate',
                  style: GoogleFonts.poppins(fontSize: 11.5, fontWeight: FontWeight.bold, color: const Color(0xFF7C3AED)),
                ),
              ),
            ),
          ],
        ),
      );
    }

    // If filing does not yet have stamping, offer the Add Stamping option
    return Container(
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
              color: const Color(0xFFF5F3FF),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.approval_rounded, color: Color(0xFF7C3AED), size: 20),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Need Document Stamping?',
                  style: GoogleFonts.poppins(fontSize: 12.5, fontWeight: FontWeight.bold, color: const Color(0xFF0F172A)),
                ),
                Text(
                  'Add LHDN stamp duty adjudication to this submission.',
                  style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey.shade600),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF7C3AED),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () => _showAddStampingDialog(filing),
            child: Text(
              '+ Add',
              style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  void _showAddStampingDialog(SsmFiling filing) {
    String selectedCategory = 'Share Transfer Instrument (Section 105)';
    double fee = 100.0;
    String paymentMethod = 'FPX Online Banking';

    final options = [
      {'title': 'Share Transfer Instrument (Section 105)', 'fee': 100.0},
      {'title': 'Tenancy / Commercial Lease Agreement', 'fee': 150.0},
      {'title': 'Board Resolution / Statutory Declaration', 'fee': 50.0},
      {'title': 'Commercial Contract / General Instrument', 'fee': 100.0},
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (modalCtx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 16,
                bottom: MediaQuery.of(modalCtx).viewInsets.bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2)),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(color: const Color(0xFFF5F3FF), borderRadius: BorderRadius.circular(12)),
                        child: const Icon(Icons.approval_rounded, color: Color(0xFF7C3AED), size: 22),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Add LHDN Document Stamping',
                              style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold, color: const Color(0xFF0F172A)),
                            ),
                            Text(
                              filing.title,
                              style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey.shade600),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text('Select Stamping Category:', style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  ...options.map((opt) {
                    final isSelected = selectedCategory == opt['title'];
                    return InkWell(
                      onTap: () {
                        setModalState(() {
                          selectedCategory = opt['title'] as String;
                          fee = opt['fee'] as double;
                        });
                      },
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 6),
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        decoration: BoxDecoration(
                          color: isSelected ? const Color(0xFFFAF5FF) : const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: isSelected ? const Color(0xFF7C3AED) : const Color(0xFFE2E8F0),
                            width: isSelected ? 1.5 : 1,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                opt['title'] as String,
                                style: GoogleFonts.poppins(fontSize: 11.5, fontWeight: isSelected ? FontWeight.bold : FontWeight.w500),
                              ),
                            ),
                            if (isSelected)
                              const Icon(Icons.check_circle_rounded, size: 16, color: Color(0xFF7C3AED)),
                          ],
                        ),
                      ),
                    );
                  }),
                  const SizedBox(height: 14),
                  Text('Payment Method:', style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    initialValue: paymentMethod,
                    isExpanded: true,
                    decoration: InputDecoration(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      filled: true,
                      fillColor: const Color(0xFFF8FAFC),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'FPX Online Banking', child: Text('FPX Online Banking (Maybank, CIMB, Public Bank)')),
                      DropdownMenuItem(value: 'Corporate Credit/Debit Card', child: Text('Corporate Credit/Debit Card')),
                    ],
                    onChanged: (val) {
                      if (val != null) setModalState(() => paymentMethod = val);
                    },
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF7C3AED),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      onPressed: () {
                        Navigator.pop(modalCtx);
                        SsmFilingService.instance.addStampingToExistingFiling(
                          filing.id,
                          category: selectedCategory,
                          fee: fee,
                          paymentMethod: paymentMethod,
                        );
                        setState(() {});
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            dismissDirection: DismissDirection.down,
                            duration: const Duration(seconds: 3),
                            content: Row(
                              children: [
                                const Icon(Icons.check_circle_rounded, color: Colors.white, size: 18),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'LHDN Stamping added via $paymentMethod.',
                                    style: GoogleFonts.poppins(fontSize: 12),
                                  ),
                                ),
                              ],
                            ),
                            backgroundColor: const Color(0xFF062AAE),
                          ),
                        );
                      },
                      child: Text(
                        'Attach Stamping',
                        style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildDirectorApprovalBanner(SsmFiling filing) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF6FF),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF93C5FD)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(
                  color: Color(0xFF2563EB),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.draw_rounded, color: Colors.white, size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Director Approval & Signature Required',
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF1E3A8A),
                      ),
                    ),
                    Text(
                      'Secretary prepared the resolution. Tap below to endorse and lodge.',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        color: const Color(0xFF1D4ED8),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2563EB),
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 11),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: () => _showDirectorApprovalDialog(filing),
              icon: const Icon(Icons.verified_rounded, size: 16),
              label: Text(
                'Review & Digitally Sign Draft',
                style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showDirectorApprovalDialog(SsmFiling filing) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (modalCtx) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 16,
            bottom: MediaQuery.of(modalCtx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFF6FF),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.verified_user_rounded, color: Color(0xFF2563EB), size: 24),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Director Digital Endorsement',
                          style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        Text(
                          filing.companyName,
                          style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey.shade600),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Text(
                  'Pursuant to the Companies Act 2016, I hereby confirm that I have reviewed the statutory return/resolution prepared by ${filing.assignedSecretary} and authorise lodgement with SSM.',
                  style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey.shade700, height: 1.4),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(modalCtx),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      child: Text('Cancel', style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(modalCtx);
                        SsmFilingService.instance.approveAndSignOffAsDirector(filing.id);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            dismissDirection: DismissDirection.down,
                            duration: const Duration(seconds: 3),
                            content: Row(
                              children: [
                                const Icon(Icons.check_circle_rounded, color: Colors.white, size: 16),
                                const SizedBox(width: 8),
                                Text('Resolution digitally signed & authorized for SSM!', style: GoogleFonts.poppins(fontSize: 12)),
                              ],
                            ),
                            backgroundColor: const Color(0xFF062AAE),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF059669),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      child: Text('Confirm & Sign', style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatusHeroCard(SsmFiling filing) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      filing.filingType,
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF062AAE),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      filing.title,
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            filing.description,
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: Colors.grey.shade700,
            ),
          ),
          const SizedBox(height: 16),
          Divider(color: Colors.grey.shade200, height: 1),
          const SizedBox(height: 14),

          // Status Badge Row
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: filing.status.bgColor,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: filing.status.color.withValues(alpha: 0.3)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(filing.status.icon, size: 15, color: filing.status.color),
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
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.calendar_today_rounded, size: 13, color: Colors.grey.shade600),
                  const SizedBox(width: 4),
                  Text(
                    'Due: ${filing.deadline}',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey.shade700,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _attachFile(SsmFiling filing) {
    showAddMenu(
      context,
      onFilePicked: (fileName, sourceLabel) =>
          _recordAttachedSubmissionFile(filing, fileName, sourceLabel),
    );
  }

  void _recordAttachedSubmissionFile(SsmFiling filing, String fileName, String sourceLabel) {
    final entry = '$fileName ($sourceLabel)';
    SsmFilingService.instance.attachFilesToFiling(filing.id, [entry]);
    final activeComp = CompanyService.instance.selectedCompany;
    SecretaryDocumentService.instance.addClientDocument(
      title: fileName,
      category: filing.filingType,
      fileSize: '1.2 MB',
      companyId: activeComp?.id ?? 'comp-01',
      companyName: filing.companyName,
      companySsmNo: filing.companySsmNo,
      uploadedBy: 'Adam Bin Hamzah',
      uploadedByRole: 'Managing Director (Client)',
      linkedFilingRef: filing.referenceNo,
      notes: 'Attached via $sourceLabel to ${filing.referenceNo}.',
    );
    if (!mounted) return;
    setState(() {
      if (!_newlyAttachedFiles.contains(entry)) {
        _newlyAttachedFiles.add(entry);
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        dismissDirection: DismissDirection.down,
        duration: const Duration(seconds: 3),
        content: Text(
          '$fileName attached to ${filing.referenceNo}',
          style: GoogleFonts.poppins(color: Colors.white),
        ),
        backgroundColor: const Color(0xFF062AAE),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Widget _buildSecretaryCard(SsmFiling filing) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(
              color: Color(0xFFEFF6FF),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.person_pin_rounded, color: Color(0xFF062AAE), size: 26),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        filing.assignedSecretary,
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFFECFDF5),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        'Licensed',
                        style: GoogleFonts.poppins(
                          fontSize: 9,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF059669),
                        ),
                      ),
                    ),
                  ],
                ),
                Text(
                  filing.assignedFirmName,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: Colors.grey.shade600,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  filing.status == SsmFilingStatus.secretaryReplied
                      ? 'Action needed from you to proceed'
                      : 'Reviewing your submitted files',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: filing.status == SsmFilingStatus.secretaryReplied
                        ? const Color(0xFFDC2626)
                        : const Color(0xFF059669),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _requiredDocsSummary(filing),
                  style: GoogleFonts.poppins(
                    fontSize: 10.5,
                    color: Colors.grey.shade600,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _requiredDocsSummary(SsmFiling filing) {
    final secMessages = filing.messages.where((m) => m.isFromSecretary);
    if (filing.status == SsmFilingStatus.secretaryReplied &&
        secMessages.isNotEmpty) {
      return 'Secretary requested: ${secMessages.last.text}';
    }
    final type = filing.filingType.toLowerCase();
    if (type.contains('68') || type.contains('annual return')) {
      return 'Documents needed: Management/Audited Accounts & Director Declaration.';
    }
    if (type.contains('58') || type.contains('director')) {
      return 'Documents needed: Form 48A Consent, Director NRIC & Board Resolution.';
    }
    if (type.contains('46') || type.contains('address')) {
      return 'Documents needed: Tenancy Agreement / Title Deed & Board Resolution.';
    }
    if (type.contains('78') || type.contains('allotment')) {
      return 'Documents needed: Bank-in Slip & Members Resolution (S78).';
    }
    if (type.contains('32') || type.contains('constitution')) {
      return 'Documents needed: Special Resolution & Altered Constitution.';
    }
    if (type.contains('stamp') || type.contains('lhdn')) {
      return 'Documents needed: Unstamped Agreement & Consideration Details.';
    }
    return filing.description.isNotEmpty
        ? 'Documents needed: ${filing.description}'
        : 'Documents needed: Supporting documents for secretary review.';
  }

  Widget _buildProgressStepper(SsmFiling filing) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'SUBMISSION PROGRESS',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.6,
                  color: Colors.black87,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  '${filing.timeline.length} Steps',
                  style: GoogleFonts.poppins(fontSize: 10, color: Colors.grey.shade700),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...filing.timeline.asMap().entries.map((entry) {
            final idx = entry.key;
            final step = entry.value;
            final isLast = idx == filing.timeline.length - 1;

            Color iconColor;
            IconData iconData;
            if (step.isCompleted) {
              iconColor = const Color(0xFF059669);
              iconData = Icons.check_circle_rounded;
            } else if (step.isCurrent) {
              iconColor = const Color(0xFFD97706);
              iconData = Icons.timelapse_rounded;
            } else {
              iconColor = Colors.grey.shade400;
              iconData = Icons.radio_button_unchecked;
            }

            return IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Column(
                    children: [
                      Icon(iconData, size: 20, color: iconColor),
                      if (!isLast)
                        Expanded(
                          child: Container(
                            width: 2,
                            color: step.isCompleted ? const Color(0xFF059669) : Colors.grey.shade300,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            step.title,
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              fontWeight: step.isCurrent ? FontWeight.bold : FontWeight.w600,
                              color: step.isCurrent ? const Color(0xFF062AAE) : Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            step.description,
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              color: Colors.grey.shade600,
                            ),
                          ),
                          if (step.timestamp.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  step.isCompleted
                                      ? Icons.check_circle_outline_rounded
                                      : (step.isCurrent
                                          ? Icons.access_time_rounded
                                          : Icons.schedule_rounded),
                                  size: 11,
                                  color: step.isCompleted
                                      ? const Color(0xFF059669)
                                      : (step.isCurrent
                                          ? const Color(0xFFD97706)
                                          : Colors.grey.shade500),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  step.timestamp,
                                  style: GoogleFonts.poppins(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w500,
                                    color: step.isCompleted
                                        ? const Color(0xFF059669)
                                        : (step.isCurrent
                                            ? const Color(0xFFD97706)
                                            : Colors.grey.shade500),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildAttachedFilesSection(SsmFiling filing) {
    final canAddFiles = filing.status == SsmFilingStatus.secretaryReplied;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'ATTACHED FILING DOCUMENTS (${filing.attachedFiles.length})',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.6,
                  color: Colors.black87,
                ),
              ),
              if (canAddFiles)
                InkWell(
                  onTap: () => _attachFile(filing),
                  child: Row(
                    children: [
                      const Icon(Icons.add, size: 14, color: Color(0xFF062AAE)),
                      Text(
                        'Add',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF062AAE),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          ...filing.attachedFiles.map((file) {
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.description_outlined, color: Color(0xFF062AAE), size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      file,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: Colors.black87,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const Icon(Icons.cloud_download_outlined, color: Colors.grey, size: 18),
                ],
              ),
            );
          }),
          if (canAddFiles) ...[
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _submitUploadedFiles(filing),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF062AAE),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                icon: const Icon(Icons.upload_file_rounded, size: 16),
                label: Text(
                  _newlyAttachedFiles.length > 1
                      ? 'Submit Uploaded Files'
                      : 'Submit Uploaded File',
                  style: GoogleFonts.poppins(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _submitUploadedFiles(SsmFiling filing) {
    final hasUploadedPreviously =
        filing.timeline.any((t) => t.title.startsWith('Client Uploaded Document'));

    if (_newlyAttachedFiles.isEmpty && !hasUploadedPreviously) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          dismissDirection: DismissDirection.down,
          duration: const Duration(seconds: 3),
          content: Text(
            'Please upload the requested file first.',
            style: GoogleFonts.poppins(color: Colors.white),
          ),
          backgroundColor: const Color(0xFFDC2626),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final messageText = _newlyAttachedFiles.isNotEmpty
        ? 'Uploaded requested file(s): ${_newlyAttachedFiles.join(', ')}'
        : 'Uploaded requested file(s) for secretary review.';

    SsmFilingService.instance.sendClientReply(
      filing.id,
      messageText,
      attachments: List<String>.from(_newlyAttachedFiles),
    );

    setState(() {
      _newlyAttachedFiles.clear();
    });

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        dismissDirection: DismissDirection.down,
        duration: const Duration(seconds: 3),
        content: Text(
          'Uploaded file submitted to ${filing.assignedSecretary}',
          style: GoogleFonts.poppins(color: Colors.white),
        ),
        backgroundColor: const Color(0xFF059669),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}

/// Displays [text] truncated to [collapsedMaxLines] by default, showing the full
/// text in a tooltip on hover and toggling inline expansion when clicked/tapped.
class _ExpandableHoverText extends StatefulWidget {
  final String text;
  final TextStyle style;
  final int collapsedMaxLines;

  const _ExpandableHoverText({
    required this.text,
    required this.style,
    this.collapsedMaxLines = 1,
  });

  @override
  State<_ExpandableHoverText> createState() => _ExpandableHoverTextState();
}

class _ExpandableHoverTextState extends State<_ExpandableHoverText> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: widget.text,
      waitDuration: const Duration(milliseconds: 500),
      child: InkWell(
        onTap: () => setState(() => _isExpanded = !_isExpanded),
        borderRadius: BorderRadius.circular(4),
        child: Text(
          widget.text,
          maxLines: _isExpanded ? null : widget.collapsedMaxLines,
          overflow: _isExpanded ? TextOverflow.visible : TextOverflow.ellipsis,
          style: widget.style,
        ),
      ),
    );
  }
}

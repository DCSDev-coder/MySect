import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../transactions/submit_ssm_filing_page.dart';

class _PendingSubmissionItem {
  final String title;
  final String subtitle;
  final String dueDate;
  final String filingType;
  final String? initialTitle;
  final String? initialDescription;

  const _PendingSubmissionItem({
    required this.title,
    required this.subtitle,
    required this.dueDate,
    required this.filingType,
    this.initialTitle,
    this.initialDescription,
  });
}

class FilesToSubmitPage extends StatelessWidget {
  const FilesToSubmitPage({super.key});

  static const List<_PendingSubmissionItem> _pendingItems = [
    _PendingSubmissionItem(
      title: 'Section 68 Annual Return',
      subtitle: 'Management accounts & director declaration for SSM filing',
      dueDate: 'Due 30 Nov 2026',
      filingType: 'Section 68 Annual Return',
    ),
    _PendingSubmissionItem(
      title: 'Tax Estimate (CP204)',
      subtitle: 'LHDN corporate tax estimate submission for YA 2026',
      dueDate: 'Due 15 Dec 2026',
      filingType: 'General Submission & Inquiry',
      initialTitle: 'Tax Estimate (CP204)',
      initialDescription:
          'Submit corporate tax estimate (CP204) supporting schedules for secretary and tax agent review.',
    ),
  ];

  static int pendingSubmissionCount() => _pendingItems.length;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        top: true,
        child: Column(
          children: [
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(
                      Icons.arrow_back_ios,
                      color: Colors.black,
                      size: 20,
                    ),
                    onPressed: () => Navigator.pop(context),
                    padding: const EdgeInsets.all(10),
                    constraints: const BoxConstraints(
                      minWidth: 44,
                      minHeight: 44,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Files to Submit',
                      style: GoogleFonts.poppins(
                        color: Colors.black,
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                itemCount: _pendingItems.length,
                separatorBuilder: (_, _) => const SizedBox(height: 14),
                itemBuilder: (context, index) {
                  final item = _pendingItems[index];
                  return InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => SubmitSsmFilingPage(
                            initialFilingType: item.filingType,
                            initialTitle: item.initialTitle,
                            initialDescription: item.initialDescription,
                          ),
                        ),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: Colors.grey.shade200,
                          width: 1.2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.04),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: const Color(0xFF062AAE)
                                  .withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.upload_file_rounded,
                              color: Color(0xFF062AAE),
                              size: 22,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.title,
                                  style: GoogleFonts.poppins(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 15,
                                    color: Colors.black87,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  item.subtitle,
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    color: Colors.grey[600],
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  item.dueDate,
                                  style: GoogleFonts.poppins(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFF062AAE),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.chevron_right_rounded,
                            color: Colors.grey,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

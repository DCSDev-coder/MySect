import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/client_document_model.dart';
import '../services/secretary_document_service.dart';

class DocumentViewerPage extends StatelessWidget {
  final String fileName;

  const DocumentViewerPage({
    super.key,
    required this.fileName,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        top: true,
        child: Column(
          children: [
            const SizedBox(height: 12),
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
                      fileName,
                      style: GoogleFonts.poppins(
                        color: Colors.black,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.insert_drive_file,
                        size: 80,
                        color: Color(0xFF062AAE),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'Document Viewer',
                        style: GoogleFonts.poppins(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Text(
                          fileName,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                        ),
                      ),
                      const SizedBox(height: 32),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.grey[100],
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.grey[300]!),
                        ),
                        child: Text(
                          'Document preview would appear here.',
                          style: GoogleFonts.poppins(
                            color: Colors.grey[600],
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ),
                      ..._buildSecretaryCommentSection(),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildSecretaryCommentSection() {
    final matches = SecretaryDocumentService.instance.documents
        .where((d) => d.title == fileName)
        .toList();
    if (matches.isEmpty) return const [];
    final doc = matches.first;
    final details = doc.reviewDetails;
    if (details == null) return const [];

    final comment = details.requestedDetails ??
        details.rejectionReason ??
        details.remarks;
    if (comment == null || comment.trim().isEmpty) return const [];

    final isRejected = doc.status == DocumentReviewStatus.rejected;
    final isNeedsDetails =
        doc.status == DocumentReviewStatus.moreDetailsNeeded;
    final bgColor = isRejected
        ? const Color(0xFFFEF2F2)
        : isNeedsDetails
            ? const Color(0xFFEFF6FF)
            : const Color(0xFFF0FDF4);
    final borderColor = isRejected
        ? const Color(0xFFFECACA)
        : isNeedsDetails
            ? const Color(0xFFBFDBFE)
            : const Color(0xFFBBF7D0);
    final accentColor = isRejected
        ? const Color(0xFFB91C1C)
        : isNeedsDetails
            ? const Color(0xFF1D4ED8)
            : const Color(0xFF047857);

    return [
      const SizedBox(height: 24),
      Container(
        margin: const EdgeInsets.symmetric(horizontal: 24),
        padding: const EdgeInsets.all(14),
        width: double.infinity,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: borderColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Secretary Comment • ${details.reviewedBy}',
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: accentColor,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              comment,
              style: GoogleFonts.poppins(
                fontSize: 12.5,
                color: Colors.black87,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    ];
  }
}

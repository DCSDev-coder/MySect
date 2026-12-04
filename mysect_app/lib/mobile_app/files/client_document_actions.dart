import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/client_document_model.dart';
import '../services/secretary_document_service.dart';
import 'add_file_menu.dart';
import 'document_viewer_page.dart';

Future<void> promptAndRenameDocument(
  BuildContext context,
  ClientDocument doc,
) async {
  if (!SecretaryDocumentService.instance.canClientModify(doc)) return;
  final newTitle = await promptForFileTitle(
    context,
    doc.title,
    dialogTitle: 'Rename File',
    confirmLabel: 'Save',
  );
  if (newTitle == null || newTitle.trim().isEmpty || !context.mounted) return;
  final trimmed = newTitle.trim();
  SecretaryDocumentService.instance.renameDocument(doc.id, trimmed);
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      duration: const Duration(seconds: 3),
      dismissDirection: DismissDirection.down,
      behavior: SnackBarBehavior.floating,
      content: Text(
        'Renamed to "$trimmed"',
        style: GoogleFonts.poppins(fontSize: 13),
      ),
    ),
  );
}

Widget wrapSwipeToDeleteDocument({
  required BuildContext context,
  required ClientDocument doc,
  required Widget child,
}) {
  if (!SecretaryDocumentService.instance.canClientModify(doc)) {
    return child;
  }

  return Dismissible(
    key: ValueKey('doc-dismiss-${doc.id}'),
    direction: DismissDirection.horizontal,
    background: _buildDeleteBackground(Alignment.centerLeft),
    secondaryBackground: _buildDeleteBackground(Alignment.centerRight),
    onDismissed: (_) {
      final deletedTitle = doc.title;
      SecretaryDocumentService.instance.deleteDocument(doc.id);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 3),
          dismissDirection: DismissDirection.down,
          behavior: SnackBarBehavior.floating,
          content: Text(
            'Deleted "$deletedTitle"',
            style: GoogleFonts.poppins(fontSize: 13),
          ),
        ),
      );
    },
    child: child,
  );
}

Widget _buildDeleteBackground(Alignment alignment) {
  return Container(
    margin: const EdgeInsets.only(bottom: 16),
    padding: const EdgeInsets.symmetric(horizontal: 20),
    alignment: alignment,
    decoration: BoxDecoration(
      color: const Color(0xFFDC2626),
      borderRadius: BorderRadius.circular(16),
    ),
    child: const Icon(
      Icons.delete_outline_rounded,
      color: Colors.white,
      size: 26,
    ),
  );
}

class ClientDocumentCard extends StatelessWidget {
  final ClientDocument doc;

  const ClientDocumentCard({super.key, required this.doc});

  void _showReviewInfoDialog(BuildContext context) {
    final isRejected = doc.status == DocumentReviewStatus.rejected;
    final reviewer = doc.reviewDetails?.reviewedBy ?? doc.assignedSecretary;
    final dialogTitle = isRejected
        ? 'Rejection Reason ($reviewer)'
        : 'Action Needed ($reviewer)';
    final message = isRejected
        ? (doc.reviewDetails?.rejectionReason ??
            'No rejection reason provided by secretary.')
        : (doc.reviewDetails?.requestedDetails ??
            'Please provide additional details requested by secretary.');

    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          dialogTitle,
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w700,
            fontSize: 16,
            color: Colors.black87,
          ),
        ),
        content: Text(
          message,
          style: GoogleFonts.poppins(
            fontSize: 13,
            color: Colors.grey[800],
            height: 1.5,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(
              'Close',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                color: const Color(0xFF062AAE),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final canModify = SecretaryDocumentService.instance.canClientModify(doc);
    final showInfoIcon = doc.status == DocumentReviewStatus.rejected ||
        doc.status == DocumentReviewStatus.moreDetailsNeeded;

    return wrapSwipeToDeleteDocument(
      context: context,
      doc: doc,
      child: GestureDetector(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => DocumentViewerPage(fileName: doc.title),
            ),
          );
        },
        child: Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade200, width: 1.2),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: doc.status.bgColor,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          doc.status.shortLabel,
                          style: GoogleFonts.poppins(
                            color: doc.status.color,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      if (showInfoIcon) ...[
                        const SizedBox(width: 4),
                        InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () => _showReviewInfoDialog(context),
                          child: Padding(
                            padding: const EdgeInsets.all(4),
                            child: Icon(
                              Icons.info_outline_rounded,
                              size: 18,
                              color: doc.status.color,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  Text(
                    doc.uploadedAt,
                    style: GoogleFonts.poppins(
                      color: Colors.grey[600],
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Image.asset('assets/PDF.png', width: 42, height: 42),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          doc.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${doc.fileSize} • ${doc.category}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (canModify)
                    IconButton(
                      icon: Icon(
                        Icons.edit_outlined,
                        size: 18,
                        color: Colors.grey.shade600,
                      ),
                      tooltip: 'Rename',
                      onPressed: () => promptAndRenameDocument(context, doc),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../../models/company_workspace_model.dart';
import '../../../services/company_workspace_service.dart';

class CompanyStampingTab extends StatelessWidget {
  final String companyName;

  const CompanyStampingTab({super.key, required this.companyName});

  Color _statusColor(StampingStatus status) {
    switch (status) {
      case StampingStatus.draft:
        return const Color(0xFF64748B);
      case StampingStatus.submittedOnPortal:
        return const Color(0xFFD97706);
      case StampingStatus.stampedAndSent:
        return const Color(0xFF059669);
    }
  }

  String _statusLabel(StampingStatus status) {
    switch (status) {
      case StampingStatus.draft:
        return 'Draft';
      case StampingStatus.submittedOnPortal:
        return 'Submitted on Portal';
      case StampingStatus.stampedAndSent:
        return 'Stamped & Sent to Client';
    }
  }

  void _showAddStampingDialog(BuildContext context) {
    final titleCtrl = TextEditingController();
    final refCtrl = TextEditingController();
    final fileCtrl = TextEditingController();
    final notesCtrl = TextEditingController();
    var selectedStatus = StampingStatus.submittedOnPortal;

    showDialog(
      context: context,
      builder: (dialogCtx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: Text(
                'New Stamping Record',
                style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w700),
              ),
              content: SizedBox(
                width: 400,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextField(
                        controller: titleCtrl,
                        style: GoogleFonts.poppins(fontSize: 12.5),
                        decoration: InputDecoration(
                          labelText: 'Document Title (e.g. Form 32A / Tenancy)',
                          labelStyle: GoogleFonts.poppins(fontSize: 12),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: refCtrl,
                        style: GoogleFonts.poppins(fontSize: 12.5),
                        decoration: InputDecoration(
                          labelText: 'External Portal Ref No. (e.g. STAMPS-2026-...)',
                          labelStyle: GoogleFonts.poppins(fontSize: 12),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                      ),
                      const SizedBox(height: 10),
                      DropdownButtonFormField<StampingStatus>(
                        initialValue: selectedStatus,
                        decoration: InputDecoration(
                          labelText: 'Status',
                          labelStyle: GoogleFonts.poppins(fontSize: 12),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        items: StampingStatus.values.map((s) {
                          return DropdownMenuItem(
                            value: s,
                            child: Text(_statusLabel(s), style: GoogleFonts.poppins(fontSize: 12)),
                          );
                        }).toList(),
                        onChanged: (val) {
                          if (val != null) setDialogState(() => selectedStatus = val);
                        },
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: fileCtrl,
                        style: GoogleFonts.poppins(fontSize: 12.5),
                        decoration: InputDecoration(
                          labelText: 'Stamped File Name (optional)',
                          hintText: 'e.g. STAMPS_Cert.pdf',
                          labelStyle: GoogleFonts.poppins(fontSize: 12),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: notesCtrl,
                        maxLines: 2,
                        style: GoogleFonts.poppins(fontSize: 12.5),
                        decoration: InputDecoration(
                          labelText: 'Notes',
                          labelStyle: GoogleFonts.poppins(fontSize: 12),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogCtx),
                  child: Text('Cancel', style: GoogleFonts.poppins(fontSize: 12)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF062AAE),
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {
                    if (titleCtrl.text.trim().isEmpty) return;
                    CompanyWorkspaceService.instance.addStampingRecord(
                      companyName: companyName,
                      title: titleCtrl.text.trim(),
                      portalRefNo: refCtrl.text.trim().isEmpty
                          ? 'STAMPS-${DateTime.now().year}'
                          : refCtrl.text.trim(),
                      status: selectedStatus,
                      fileName: fileCtrl.text.trim().isEmpty ? null : fileCtrl.text.trim(),
                      notes: notesCtrl.text.trim().isEmpty ? null : notesCtrl.text.trim(),
                    );
                    Navigator.pop(dialogCtx);
                  },
                  child: Text('Save', style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final service = CompanyWorkspaceService.instance;
    return AnimatedBuilder(
      animation: service,
      builder: (context, _) {
        final records = service.getStampingForCompany(companyName);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'External Stamping & Client Delivery',
                    style: GoogleFonts.poppins(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF0F172A),
                    ),
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () => _showAddStampingDialog(context),
                  icon: const Icon(Icons.add_rounded, size: 16),
                  label: Text(
                    'Add Stamping',
                    style: GoogleFonts.poppins(fontSize: 11.5, fontWeight: FontWeight.w600),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF062AAE),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Fill the form on the external stamping system, then upload & send the stamped certificate to the client through MySect.',
              style: GoogleFonts.poppins(fontSize: 11, color: const Color(0xFF64748B)),
            ),
            const SizedBox(height: 14),
            if (records.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Column(
                  children: [
                    const Icon(Icons.approval_rounded, size: 32, color: Color(0xFF94A3B8)),
                    const SizedBox(height: 8),
                    Text(
                      'No stamping records yet',
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Record an external stamping submission and deliver it to the client.',
                      style: GoogleFonts.poppins(fontSize: 11, color: const Color(0xFF64748B)),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              )
            else
              for (final rec in records)
                Container(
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
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              rec.title,
                              style: GoogleFonts.poppins(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF0F172A),
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: _statusColor(rec.status).withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              _statusLabel(rec.status),
                              style: GoogleFonts.poppins(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: _statusColor(rec.status),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Portal Ref: ${rec.portalRefNo} • Updated ${DateFormat('dd MMM yyyy').format(rec.updatedAt)}',
                        style: GoogleFonts.poppins(fontSize: 11, color: const Color(0xFF64748B)),
                      ),
                      if (rec.fileName != null) ...[
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            const Icon(Icons.picture_as_pdf_rounded, size: 14, color: Color(0xFF062AAE)),
                            const SizedBox(width: 5),
                            Text(
                              rec.fileName!,
                              style: GoogleFonts.poppins(
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: const Color(0xFF062AAE),
                              ),
                            ),
                          ],
                        ),
                      ],
                      if (rec.notes != null && rec.notes!.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          rec.notes!,
                          style: GoogleFonts.poppins(fontSize: 11, color: const Color(0xFF475569)),
                        ),
                      ],
                      if (rec.status != StampingStatus.stampedAndSent) ...[
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: () {
                              service.markStampingSentToClient(rec.id);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Stamped certificate sent to $companyName via MySect.',
                                    style: GoogleFonts.poppins(fontSize: 12),
                                  ),
                                  backgroundColor: const Color(0xFF059669),
                                ),
                              );
                            },
                            icon: const Icon(Icons.send_rounded, size: 15),
                            label: Text(
                              'Upload Stamped Certificate & Send to Client',
                              style: GoogleFonts.poppins(fontSize: 11.5, fontWeight: FontWeight.w600),
                            ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: const Color(0xFF062AAE),
                              side: const BorderSide(color: Color(0xFF062AAE)),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
          ],
        );
      },
    );
  }
}

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../../models/company_workspace_model.dart';
import '../../../services/company_workspace_service.dart';

class CompanyResolutionsTab extends StatelessWidget {
  final String companyName;

  const CompanyResolutionsTab({super.key, required this.companyName});

  Color _statusColor(ResolutionStatus status) {
    switch (status) {
      case ResolutionStatus.drafted:
        return const Color(0xFF64748B);
      case ResolutionStatus.sentForSigning:
        return const Color(0xFFD97706);
      case ResolutionStatus.signed:
        return const Color(0xFF2563EB);
      case ResolutionStatus.filedWithSsm:
        return const Color(0xFF059669);
    }
  }

  String _statusLabel(ResolutionStatus status) {
    switch (status) {
      case ResolutionStatus.drafted:
        return 'Drafted';
      case ResolutionStatus.sentForSigning:
        return 'Sent for Signing';
      case ResolutionStatus.signed:
        return 'Signed';
      case ResolutionStatus.filedWithSsm:
        return 'Filed with SSM';
    }
  }

  void _showAddResolutionDialog(BuildContext context) {
    final titleCtrl = TextEditingController();
    final refCtrl = TextEditingController();
    var resType = 'Board Resolution';
    var resStatus = ResolutionStatus.drafted;

    showDialog(
      context: context,
      builder: (dialogCtx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: Text(
                'New Company Resolution',
                style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w700),
              ),
              content: SizedBox(
                width: 400,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: titleCtrl,
                      style: GoogleFonts.poppins(fontSize: 12.5),
                      decoration: InputDecoration(
                        labelText: 'Resolution Subject',
                        labelStyle: GoogleFonts.poppins(fontSize: 12),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      initialValue: resType,
                      decoration: InputDecoration(
                        labelText: 'Type',
                        labelStyle: GoogleFonts.poppins(fontSize: 12),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      items: const [
                        DropdownMenuItem(value: 'Board Resolution', child: Text('Board Resolution')),
                        DropdownMenuItem(value: "Members' Resolution", child: Text("Members' Resolution")),
                      ],
                      onChanged: (val) {
                        if (val != null) setDialogState(() => resType = val);
                      },
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: refCtrl,
                      style: GoogleFonts.poppins(fontSize: 12.5),
                      decoration: InputDecoration(
                        labelText: 'Reference No. (e.g. BR/2026/005)',
                        labelStyle: GoogleFonts.poppins(fontSize: 12),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<ResolutionStatus>(
                      initialValue: resStatus,
                      decoration: InputDecoration(
                        labelText: 'Status',
                        labelStyle: GoogleFonts.poppins(fontSize: 12),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      items: ResolutionStatus.values.map((s) {
                        return DropdownMenuItem(
                          value: s,
                          child: Text(_statusLabel(s), style: GoogleFonts.poppins(fontSize: 12)),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) setDialogState(() => resStatus = val);
                      },
                    ),
                  ],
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
                    CompanyWorkspaceService.instance.addResolution(
                      companyName: companyName,
                      title: titleCtrl.text.trim(),
                      resolutionType: resType,
                      referenceNo: refCtrl.text.trim().isEmpty
                          ? 'RES/${DateTime.now().year}'
                          : refCtrl.text.trim(),
                      status: resStatus,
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
        final resolutions = service.getResolutionsForCompany(companyName);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'Board & Members\' Resolutions',
                    style: GoogleFonts.poppins(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF0F172A),
                    ),
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () => _showAddResolutionDialog(context),
                  icon: const Icon(Icons.add_rounded, size: 16),
                  label: Text(
                    'New Resolution',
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
            const SizedBox(height: 12),
            if (resolutions.isEmpty)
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
                    const Icon(Icons.gavel_rounded, size: 32, color: Color(0xFF94A3B8)),
                    const SizedBox(height: 8),
                    Text(
                      'No resolutions recorded',
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF0F172A),
                      ),
                    ),
                  ],
                ),
              )
            else
              for (final res in resolutions)
                Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFF6FF),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.description_outlined, size: 18, color: Color(0xFF062AAE)),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              res.title,
                              style: GoogleFonts.poppins(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF0F172A),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${res.resolutionType} • ${res.referenceNo} • ${DateFormat('dd MMM yyyy').format(res.resolutionDate)}',
                              style: GoogleFonts.poppins(fontSize: 11, color: const Color(0xFF64748B)),
                            ),
                            const SizedBox(height: 8),
                            PopupMenuButton<ResolutionStatus>(
                              onSelected: (next) => service.updateResolutionStatus(res.id, next),
                              itemBuilder: (ctx) => ResolutionStatus.values
                                  .map(
                                    (s) => PopupMenuItem(
                                      value: s,
                                      child: Text(_statusLabel(s), style: GoogleFonts.poppins(fontSize: 12)),
                                    ),
                                  )
                                  .toList(),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: _statusColor(res.status).withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      _statusLabel(res.status),
                                      style: GoogleFonts.poppins(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w600,
                                        color: _statusColor(res.status),
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    Icon(Icons.arrow_drop_down, size: 16, color: _statusColor(res.status)),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
          ],
        );
      },
    );
  }
}

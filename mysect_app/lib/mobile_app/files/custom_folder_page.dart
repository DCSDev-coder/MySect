import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/company_service.dart';
import '../services/secretary_document_service.dart';
import '../widgets/pinned_fab_body.dart';
import 'add_file_menu.dart';
import 'client_document_actions.dart';
import 'folder_slot_card.dart';

class CustomFolderPage extends StatefulWidget {
  final String folderName;

  const CustomFolderPage({super.key, required this.folderName});

  @override
  State<CustomFolderPage> createState() => _CustomFolderPageState();
}

class _CustomFolderPageState extends State<CustomFolderPage> {
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: SecretaryDocumentService.instance,
      builder: (context, _) {
        final activeComp = CompanyService.instance.selectedCompany;
        final folderSlots = SecretaryDocumentService.instance.getFolderSlots(
          widget.folderName,
          companyName: activeComp?.name,
        );
        final secDocs = SecretaryDocumentService.instance.getDocumentsForFolder(
          widget.folderName,
        );

        final filteredSlots = folderSlots
            .where((s) => s.title.toLowerCase().contains(_searchQuery))
            .toList();
        final filteredDocs = secDocs
            .where((d) => d.title.toLowerCase().contains(_searchQuery))
            .toList();

        return Scaffold(
          backgroundColor: Colors.white,
          body: buildBodyWithPinnedFab(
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
                            widget.folderName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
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
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 10),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            decoration: BoxDecoration(
                              color: Colors.grey[300],
                              borderRadius: BorderRadius.circular(30),
                            ),
                            child: TextField(
                              onChanged: (value) {
                                setState(() {
                                  _searchQuery = value.toLowerCase();
                                });
                              },
                              decoration: InputDecoration(
                                icon: const Icon(
                                  Icons.search,
                                  color: Colors.grey,
                                  size: 28,
                                ),
                                hintText: 'Search documents',
                                hintStyle: GoogleFonts.poppins(
                                  color: Colors.grey[600],
                                ),
                                border: InputBorder.none,
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                          if (filteredSlots.isNotEmpty) ...[
                            Text(
                              'REQUIRED DOCUMENTS',
                              style: GoogleFonts.poppins(
                                fontWeight: FontWeight.w700,
                                fontSize: 12,
                                color: Colors.grey[700],
                                letterSpacing: 0.5,
                              ),
                            ),
                            const SizedBox(height: 12),
                            ...filteredSlots.map(
                              (slot) => FolderSlotCard(
                                slot: slot,
                                category: widget.folderName,
                              ),
                            ),
                          ],
                          if (filteredDocs.isNotEmpty) ...[
                            const SizedBox(height: 16),
                            Text(
                              'UPLOADED DOCUMENTS (${filteredDocs.length})',
                              style: GoogleFonts.poppins(
                                fontWeight: FontWeight.w700,
                                fontSize: 12,
                                color: Colors.grey[700],
                                letterSpacing: 0.5,
                              ),
                            ),
                            const SizedBox(height: 12),
                            ...filteredDocs
                                .map((doc) => ClientDocumentCard(doc: doc)),
                          ],
                          if (filteredSlots.isEmpty && filteredDocs.isEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 48),
                              child: Center(
                                child: Text(
                                  'No documents in ${widget.folderName} yet.',
                                  style: GoogleFonts.poppins(
                                    color: Colors.grey[600],
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ),
                          const SizedBox(height: 80),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            fab: FloatingActionButton(
              heroTag: null,
              onPressed: () => showAddMenu(
                context,
                showFileOptions: true,
                showFolderOption: false,
                targetFolder: widget.folderName,
              ),
              backgroundColor: const Color(0xFF062AAE),
              shape: const CircleBorder(),
              child:
                  const Icon(Icons.upload_file, color: Colors.white, size: 32),
            ),
          ),
        );
      },
    );
  }
}

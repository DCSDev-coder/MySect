import 'package:flutter/material.dart';
import '../widgets/pinned_fab_body.dart';
import 'package:google_fonts/google_fonts.dart';
import 'add_file_menu.dart';
import 'client_document_actions.dart';
import 'folder_slot_card.dart';
import '../services/secretary_document_service.dart';
import '../services/company_service.dart';

class AccountingPage extends StatefulWidget {
  const AccountingPage({super.key});

  @override
  State<AccountingPage> createState() => _AccountingPageState();
}

class _AccountingPageState extends State<AccountingPage> {
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: SecretaryDocumentService.instance,
      builder: (context, _) {
        final activeComp = CompanyService.instance.selectedCompany;
        final folderSlots = SecretaryDocumentService.instance.getFolderSlots(
          'Accounting',
          companyName: activeComp?.name,
        );
        final secDocs = SecretaryDocumentService.instance.getDocumentsForFolder('Accounting');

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
                            constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Accounting',
                        style: GoogleFonts.poppins(
                          color: Colors.black,
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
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
                        const SizedBox(height: 32),
                        Text(
                          'FINANCIAL STATEMENTS',
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                            color: Colors.grey[700],
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 16),

                        ...folderSlots
                            .where((s) => s.title.toLowerCase().contains(_searchQuery))
                            .map((slot) => FolderSlotCard(slot: slot, category: 'Management Accounts')),

                        if (secDocs.isNotEmpty) ...[
                          const SizedBox(height: 24),
                          Text(
                            'UPLOADED DOCUMENTS (${secDocs.length})',
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                              color: Colors.grey[700],
                              letterSpacing: 0.5,
                            ),
                          ),
                          const SizedBox(height: 12),
                          ...secDocs
                              .where((d) => d.title.toLowerCase().contains(_searchQuery))
                              .map((doc) => ClientDocumentCard(doc: doc)),
                        ],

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
              targetFolder: 'Accounting',
            ),
            backgroundColor: const Color(0xFF062AAE),
            shape: const CircleBorder(),
            child: const Icon(Icons.upload_file, color: Colors.white, size: 32),
          ),
          ),
        );
      },
    );
  }
}

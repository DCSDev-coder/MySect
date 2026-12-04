import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/company_workspace_service.dart';
import '../services/secretary_document_service.dart';

class CustomBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;

  const CustomBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  Widget _buildNavItem(
    int index,
    IconData icon,
    IconData activeIcon,
    String label, {
    int badgeCount = 0,
  }) {
    final isSelected = currentIndex == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => onTap(index),
        behavior: HitTestBehavior.opaque,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 120),
              curve: Curves.easeOut,
              height: 3,
              width: isSelected ? 24 : 0,
              decoration: BoxDecoration(
                color: const Color(0xFF062AAE),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 6),
            Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(
                  isSelected ? activeIcon : icon,
                  color: isSelected ? const Color(0xFF062AAE) : Colors.grey,
                  size: 24,
                ),
                if (badgeCount > 0)
                  Positioned(
                    right: -6,
                    top: -4,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: Color(0xFFDC2626),
                        shape: BoxShape.circle,
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 16,
                        minHeight: 16,
                      ),
                      child: Center(
                        child: Text(
                          '$badgeCount',
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                            height: 1,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                    color: isSelected ? const Color(0xFF062AAE) : Colors.grey,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showNavSheet(
    BuildContext context, {
    required String title,
    required List<Widget> Function(BuildContext sheetCtx) itemsBuilder,
  }) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetCtx) {
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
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
                Text(
                  title,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 10),
                ...itemsBuilder(sheetCtx),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildNavSheetItem({
    required IconData icon,
    required IconData activeIcon,
    required String title,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: isSelected ? const Color(0xFFEFF6FF) : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isSelected
                    ? const Color(0xFF062AAE).withValues(alpha: 0.35)
                    : const Color(0xFFE2E8F0),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? const Color(0xFF062AAE)
                        : Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: isSelected
                        ? null
                        : Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Icon(
                    isSelected ? activeIcon : icon,
                    size: 19,
                    color: isSelected
                        ? Colors.white
                        : const Color(0xFF475569),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: GoogleFonts.poppins(
                      fontSize: 13.5,
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                      color: isSelected
                          ? const Color(0xFF062AAE)
                          : const Color(0xFF0F172A),
                    ),
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 20,
                  color: isSelected
                      ? const Color(0xFF062AAE)
                      : const Color(0xFF94A3B8),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showCompanyVaultSheet(BuildContext context) {
    final workspace = CompanyWorkspaceService.instance;
    final activeMode = workspace.vaultMode;
    _showNavSheet(
      context,
      title: 'Companies',
      itemsBuilder: (sheetCtx) => [
        _buildNavSheetItem(
          icon: Icons.folder_open_outlined,
          activeIcon: Icons.folder_open_rounded,
          title: 'Documents Vault',
          isSelected: currentIndex == 3 && activeMode == 'Documents',
          onTap: () {
            workspace.setVaultMode('Documents');
            Navigator.pop(sheetCtx);
            onTap(3);
          },
        ),
        _buildNavSheetItem(
          icon: Icons.description_outlined,
          activeIcon: Icons.description_rounded,
          title: 'Secretary Documents',
          isSelected: currentIndex == 3 && activeMode == 'Secretary Documents',
          onTap: () {
            workspace.setVaultMode('Secretary Documents');
            Navigator.pop(sheetCtx);
            onTap(3);
          },
        ),
        _buildNavSheetItem(
          icon: Icons.add_business_outlined,
          activeIcon: Icons.add_business_rounded,
          title: 'New Company',
          isSelected: currentIndex == 3 && activeMode == 'New Company',
          onTap: () {
            workspace.setVaultMode('New Company');
            Navigator.pop(sheetCtx);
            onTap(3);
          },
        ),
      ],
    );
  }

  void _showMoreSheet(BuildContext context) {
    _showNavSheet(
      context,
      title: 'More Functions',
      itemsBuilder: (sheetCtx) => [
        _buildNavSheetItem(
          icon: Icons.calendar_month_outlined,
          activeIcon: Icons.calendar_month_rounded,
          title: 'Calendar',
          isSelected: currentIndex == 7,
          onTap: () {
            Navigator.pop(sheetCtx);
            onTap(7);
          },
        ),
        _buildNavSheetItem(
          icon: Icons.receipt_long_outlined,
          activeIcon: Icons.receipt_long_rounded,
          title: 'Billing',
          isSelected: currentIndex == 6,
          onTap: () {
            Navigator.pop(sheetCtx);
            onTap(6);
          },
        ),
        _buildNavSheetItem(
          icon: Icons.badge_outlined,
          activeIcon: Icons.badge_rounded,
          title: 'Profile',
          isSelected: currentIndex == 4,
          onTap: () {
            Navigator.pop(sheetCtx);
            onTap(4);
          },
        ),
        _buildNavSheetItem(
          icon: Icons.settings_outlined,
          activeIcon: Icons.settings_rounded,
          title: 'Settings',
          isSelected: currentIndex == 5,
          onTap: () {
            Navigator.pop(sheetCtx);
            onTap(5);
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: SecretaryDocumentService.instance,
      builder: (context, _) {
        final pendingCount =
            SecretaryDocumentService.instance.pendingCount;
        final isMoreActive = currentIndex == 4 || currentIndex == 5 || currentIndex == 6;

        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                blurRadius: 10,
                color: Colors.black.withValues(alpha: 0.05),
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.only(top: 6, bottom: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildNavItem(
                    0,
                    Icons.dashboard_outlined,
                    Icons.dashboard_rounded,
                    'Dashboard',
                  ),
                  _buildNavItem(
                    1,
                    Icons.folder_shared_outlined,
                    Icons.folder_shared_rounded,
                    'Review',
                    badgeCount: pendingCount,
                  ),
                  _buildNavItem(
                    2,
                    Icons.chat_bubble_outline_rounded,
                    Icons.chat_bubble_rounded,
                    'Chat',
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => _showCompanyVaultSheet(context),
                      behavior: HitTestBehavior.opaque,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 120),
                            curve: Curves.easeOut,
                            height: 3,
                            width: currentIndex == 3 ? 24 : 0,
                            decoration: BoxDecoration(
                              color: const Color(0xFF062AAE),
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Icon(
                            currentIndex == 3
                                ? Icons.business_center_rounded
                                : Icons.business_center_outlined,
                            color: currentIndex == 3 ? const Color(0xFF062AAE) : Colors.grey,
                            size: 24,
                          ),
                          const SizedBox(height: 4),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 2),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                'Companies',
                                maxLines: 1,
                                textAlign: TextAlign.center,
                                style: GoogleFonts.poppins(
                                  fontSize: 10,
                                  fontWeight: currentIndex == 3 ? FontWeight.w600 : FontWeight.w400,
                                  color: currentIndex == 3 ? const Color(0xFF062AAE) : Colors.grey,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => _showMoreSheet(context),
                      behavior: HitTestBehavior.opaque,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 120),
                            curve: Curves.easeOut,
                            height: 3,
                            width: isMoreActive ? 24 : 0,
                            decoration: BoxDecoration(
                              color: const Color(0xFF062AAE),
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Icon(
                            Icons.keyboard_arrow_up_rounded,
                            color: isMoreActive ? const Color(0xFF062AAE) : Colors.grey,
                            size: 24,
                          ),
                          const SizedBox(height: 4),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 2),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                'Show More',
                                maxLines: 1,
                                textAlign: TextAlign.center,
                                style: GoogleFonts.poppins(
                                  fontSize: 10,
                                  fontWeight: isMoreActive ? FontWeight.w600 : FontWeight.w400,
                                  color: isMoreActive ? const Color(0xFF062AAE) : Colors.grey,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

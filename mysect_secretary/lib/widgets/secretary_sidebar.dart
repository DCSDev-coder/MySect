import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../screens/auth/secretary_login_page.dart';
import '../services/company_workspace_service.dart';
import '../services/secretary_document_service.dart';

class SecretarySidebarItem {
  final int index;
  final String label;
  final IconData icon;
  final IconData activeIcon;
  final int badgeCount;

  const SecretarySidebarItem({
    required this.index,
    required this.label,
    required this.icon,
    required this.activeIcon,
    this.badgeCount = 0,
  });
}

class SecretarySidebar extends StatefulWidget {
  final int currentIndex;
  final ValueChanged<int> onSelectTab;
  final bool isDrawer;
  final VoidCallback? onCloseDrawer;

  const SecretarySidebar({
    super.key,
    required this.currentIndex,
    required this.onSelectTab,
    this.isDrawer = false,
    this.onCloseDrawer,
  });

  @override
  State<SecretarySidebar> createState() => _SecretarySidebarState();
}

class _SecretarySidebarState extends State<SecretarySidebar> {
  late bool _vaultExpanded;

  @override
  void initState() {
    super.initState();
    _vaultExpanded = widget.currentIndex == 3;
  }

  @override
  void didUpdateWidget(covariant SecretarySidebar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.currentIndex == 3 && oldWidget.currentIndex != 3) {
      _vaultExpanded = true;
    } else if (widget.currentIndex != 3 && oldWidget.currentIndex == 3) {
      _vaultExpanded = false;
    }
  }

  Widget _buildSidebarItem(BuildContext context, SecretarySidebarItem item) {
    final isSelected = widget.currentIndex == item.index;

    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            if (_vaultExpanded) {
              setState(() => _vaultExpanded = false);
            }
            widget.onSelectTab(item.index);
            if (widget.isDrawer && widget.onCloseDrawer != null) {
              widget.onCloseDrawer!();
            }
          },
          borderRadius: BorderRadius.circular(12),
          splashColor: const Color(0xFF062AAE).withValues(alpha: 0.1),
          highlightColor: const Color(0xFF062AAE).withValues(alpha: 0.05),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 11,
            ),
            decoration: BoxDecoration(
              color: isSelected ? const Color(0xFF062AAE) : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
              boxShadow: isSelected
                  ? [
                      BoxShadow(
                        color: const Color(0xFF062AAE).withValues(alpha: 0.22),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ]
                  : null,
            ),
            child: Row(
              children: [
                Icon(
                  isSelected ? item.activeIcon : item.icon,
                  size: 20,
                  color: isSelected ? Colors.white : const Color(0xFF64748B),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    item.label,
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight:
                          isSelected ? FontWeight.w600 : FontWeight.w500,
                      color:
                          isSelected ? Colors.white : const Color(0xFF334155),
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (item.badgeCount > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? Colors.white.withValues(alpha: 0.24)
                          : const Color(0xFFFEE2E2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${item.badgeCount}',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: isSelected
                            ? Colors.white
                            : const Color(0xFFDC2626),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCompanyVaultSection(
    BuildContext context,
    CompanyWorkspaceService workspaceService,
  ) {
    final isVaultActive = widget.currentIndex == 3;
    final activeMode = workspaceService.vaultMode;

    return Column(
      children: [
        Container(
          margin: const EdgeInsets.only(bottom: 6),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () {
                if (!isVaultActive) {
                  workspaceService.setVaultMode('Documents');
                  setState(() => _vaultExpanded = true);
                  widget.onSelectTab(3);
                } else {
                  setState(() => _vaultExpanded = !_vaultExpanded);
                }
              },
              borderRadius: BorderRadius.circular(12),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 11,
                ),
                decoration: BoxDecoration(
                  color: isVaultActive
                      ? const Color(0xFF062AAE)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: isVaultActive
                      ? [
                          BoxShadow(
                            color: const Color(0xFF062AAE)
                                .withValues(alpha: 0.22),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ]
                      : null,
                ),
                child: Row(
                  children: [
                    Icon(
                      isVaultActive
                          ? Icons.folder_shared_rounded
                          : Icons.folder_shared_outlined,
                      size: 20,
                      color:
                          isVaultActive ? Colors.white : const Color(0xFF64748B),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Companies',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight:
                              isVaultActive ? FontWeight.w600 : FontWeight.w500,
                          color: isVaultActive
                              ? Colors.white
                              : const Color(0xFF334155),
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Icon(
                      _vaultExpanded
                          ? Icons.keyboard_arrow_up_rounded
                          : Icons.keyboard_arrow_down_rounded,
                      size: 18,
                      color: isVaultActive
                          ? Colors.white
                          : const Color(0xFF64748B),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (_vaultExpanded) ...[
          _buildVaultSubItem(
            context,
            label: 'Documents Vault',
            icon: Icons.folder_open_rounded,
            isActive: isVaultActive && activeMode == 'Documents',
            onTap: () {
              workspaceService.setVaultMode('Documents');
              widget.onSelectTab(3);
              if (widget.isDrawer && widget.onCloseDrawer != null) {
                widget.onCloseDrawer!();
              }
            },
          ),
          _buildVaultSubItem(
            context,
            label: 'Secretary Documents',
            icon: Icons.description_outlined,
            isActive: isVaultActive && activeMode == 'Secretary Documents',
            onTap: () {
              workspaceService.setVaultMode('Secretary Documents');
              widget.onSelectTab(3);
              if (widget.isDrawer && widget.onCloseDrawer != null) {
                widget.onCloseDrawer!();
              }
            },
          ),
          _buildVaultSubItem(
            context,
            label: 'New Company',
            icon: Icons.add_business_outlined,
            isActive: isVaultActive && activeMode == 'New Company',
            onTap: () {
              workspaceService.setVaultMode('New Company');
              widget.onSelectTab(3);
              if (widget.isDrawer && widget.onCloseDrawer != null) {
                widget.onCloseDrawer!();
              }
            },
          ),
        ],
      ],
    );
  }

  Widget _buildVaultSubItem(
    BuildContext context, {
    required String label,
    required IconData icon,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(left: 18, bottom: 6),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(
              color: isActive ? const Color(0xFFEFF6FF) : Colors.transparent,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: 17,
                  color: isActive
                      ? const Color(0xFF062AAE)
                      : const Color(0xFF64748B),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    label,
                    style: GoogleFonts.poppins(
                      fontSize: 12.5,
                      fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                      color: isActive
                          ? const Color(0xFF062AAE)
                          : const Color(0xFF475569),
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 26),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: const BoxDecoration(
                    color: Color(0xFFFEE2E2),
                    shape: BoxShape.circle,
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.logout_rounded,
                      color: Color(0xFFDC2626),
                      size: 28,
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  'Log Out of Secretary Console',
                  style: GoogleFonts.poppins(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF0F172A),
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'Are you sure you want to log out? You will need to enter your credentials again.',
                  style: GoogleFonts.poppins(
                    fontSize: 12.5,
                    color: const Color(0xFF64748B),
                    height: 1.45,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(dialogContext),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          side: const BorderSide(color: Color(0xFFCBD5E1)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: Text(
                          'Cancel',
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                            color: const Color(0xFF334155),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(dialogContext);
                          Navigator.of(context).pushAndRemoveUntil(
                            MaterialPageRoute(
                              builder: (context) => const SecretaryLoginPage(),
                            ),
                            (route) => false,
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFDC2626),
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: Text(
                          'Yes, Log Out',
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final service = SecretaryDocumentService.instance;
    final workspaceService = CompanyWorkspaceService.instance;

    return AnimatedBuilder(
      animation: Listenable.merge([service, workspaceService]),
      builder: (context, _) {
        final pendingCount = service.pendingCount;

        final items = [
          const SecretarySidebarItem(
            index: 0,
            label: 'Dashboard',
            icon: Icons.dashboard_outlined,
            activeIcon: Icons.dashboard_rounded,
          ),
          const SecretarySidebarItem(
            index: 7,
            label: 'Calendar',
            icon: Icons.calendar_month_outlined,
            activeIcon: Icons.calendar_month_rounded,
          ),
          SecretarySidebarItem(
            index: 1,
            label: 'Review',
            icon: Icons.folder_shared_outlined,
            activeIcon: Icons.folder_shared_rounded,
            badgeCount: pendingCount,
          ),
          const SecretarySidebarItem(
            index: 2,
            label: 'Chat',
            icon: Icons.chat_bubble_outline_rounded,
            activeIcon: Icons.chat_bubble_rounded,
          ),
          const SecretarySidebarItem(
            index: 3,
            label: 'Companies',
            icon: Icons.folder_shared_outlined,
            activeIcon: Icons.folder_shared_rounded,
          ),
          const SecretarySidebarItem(
            index: 6,
            label: 'Billing',
            icon: Icons.receipt_long_outlined,
            activeIcon: Icons.receipt_long_rounded,
          ),
          const SecretarySidebarItem(
            index: 4,
            label: 'Profile',
            icon: Icons.badge_outlined,
            activeIcon: Icons.badge_rounded,
          ),
          const SecretarySidebarItem(
            index: 5,
            label: 'Settings',
            icon: Icons.settings_outlined,
            activeIcon: Icons.settings_rounded,
          ),
        ];

        return Container(
          width: 260,
          height: double.infinity,
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(
              right: BorderSide(color: Color(0xFFE2E8F0), width: 1),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Brand Header
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                decoration: const BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: Color(0xFFF1F5F9), width: 1),
                  ),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Center(
                      child: Image.asset(
                        'assets/mysect_logo.png',
                        height: 32,
                        width: 64,
                        fit: BoxFit.contain,
                      ),
                    ),
                    if (widget.isDrawer)
                      Positioned(
                        right: 0,
                        child: IconButton(
                          onPressed: widget.onCloseDrawer,
                          icon: const Icon(
                            Icons.close_rounded,
                            size: 20,
                            color: Color(0xFF64748B),
                          ),
                          splashRadius: 18,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                      ),
                  ],
                ),
              ),

              // Navigation Links
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 14,
                  ),
                  children: [
                    for (final item in items)
                      if (item.index == 3)
                        _buildCompanyVaultSection(context, workspaceService)
                      else
                        _buildSidebarItem(context, item),
                  ],
                ),
              ),

              // Bottom Log Out Action (no name/license card)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(
                    top: BorderSide(color: Color(0xFFF1F5F9), width: 1),
                  ),
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => _showLogoutDialog(context),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 11,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEF2F2),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFFECACA)),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.logout_rounded,
                            size: 18,
                            color: Color(0xFFDC2626),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            'Log Out',
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFFDC2626),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}


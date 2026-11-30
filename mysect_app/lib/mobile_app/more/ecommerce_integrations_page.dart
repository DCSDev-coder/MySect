import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../home/home_page.dart';
import '../widgets/custom_bottom_nav_bar.dart';
import '../widgets/app_top_header.dart';

class EcommerceIntegrationsPage extends StatefulWidget {
  const EcommerceIntegrationsPage({super.key});

  @override
  State<EcommerceIntegrationsPage> createState() => _EcommerceIntegrationsPageState();
}

class _EcommerceIntegrationsPageState extends State<EcommerceIntegrationsPage> {
  final int _selectedIndex = 4;

  void _onItemTapped(int index) {
    if (index == _selectedIndex) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => HomePage(initialIndex: index)),
      (route) => false,
    );
  }

  void _showConnectDialog(String platform) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        title: Text(
          'Connect to $platform',
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        content: Text(
          'You will be redirected to $platform to authorize this connection.',
          style: GoogleFonts.poppins(color: Colors.grey.shade700),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: GoogleFonts.poppins(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  dismissDirection: DismissDirection.down,
                  duration: const Duration(seconds: 3),
                  content: Text('$platform connection coming soon', style: GoogleFonts.poppins()),
                  backgroundColor: const Color(0xFF062AAE),
                ),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF062AAE)),
            child: Text('Continue', style: GoogleFonts.poppins(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _buildIntegrationItem({
    required String title,
    required String subtitle,
    required Widget icon,
    required VoidCallback onConnect,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade100),
            ),
            child: Center(child: icon),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          ElevatedButton(
            onPressed: onConnect,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue.shade50,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            child: Text(
              'Connect',
              style: GoogleFonts.poppins(
                color: const Color(0xFF062AAE),
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            const AppTopHeader(),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppTopHeader.horizontalPadding,
              ),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.black),
                    onPressed: () => Navigator.pop(context),
                    padding: const EdgeInsets.all(10),
                            constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      'E-commerce integrations',
                      style: AppTopHeader.pageTitleStyle(),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppTopHeader.titleBottomSpacing),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 12),
                    Text(
                      'Connect your stores to automatically sync orders, inventory, and invoices.',
                      style: GoogleFonts.poppins(
                        color: Colors.grey.shade700,
                        fontSize: 14,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 32),
                    
                    Text(
                      'AVAILABLE PLATFORMS',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Colors.grey.shade500,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    _buildIntegrationItem(
                      title: 'Amazon',
                      subtitle: 'Sync orders and fulfillments',
                      icon: Image.asset(
                        'assets/amazon.png',
                        width: 36,
                        height: 36,
                        fit: BoxFit.contain,
                      ),
                      onConnect: () => _showConnectDialog('Amazon'),
                    ),
                    
                    _buildIntegrationItem(
                      title: 'eBay',
                      subtitle: 'Import listings and sales',
                      icon: Image.asset(
                        'assets/ebay.png',
                        width: 36,
                        height: 36,
                        fit: BoxFit.contain,
                      ),
                      onConnect: () => _showConnectDialog('eBay'),
                    ),
                    
                    _buildIntegrationItem(
                      title: 'Shopify',
                      subtitle: 'Complete store synchronization',
                      icon: Image.asset(
                        'assets/shopify.png',
                        width: 36,
                        height: 36,
                        fit: BoxFit.contain,
                      ),
                      onConnect: () => _showConnectDialog('Shopify'),
                    ),
                    
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
      ),
    );
  }
}

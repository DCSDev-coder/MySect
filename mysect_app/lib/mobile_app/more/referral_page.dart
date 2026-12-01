import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../chat/active_chat_page.dart';
import '../widgets/app_top_header.dart';

class _FaqItem {
  final String question;
  final String answer;
  bool isExpanded;

  _FaqItem({
    required this.question,
    required this.answer,
  }) : isExpanded = false;
}

class ReferralPage extends StatefulWidget {
  const ReferralPage({super.key});

  @override
  State<ReferralPage> createState() => _ReferralPageState();
}

class _ReferralPageState extends State<ReferralPage>
    with SingleTickerProviderStateMixin {
  final String _referralLink = 'https://mysect.com/ref/MYSECT-5EST5';
  bool _linkCopied = false;
  final GlobalKey _copyIconKey = GlobalKey();
  late final AnimationController _confettiController;
  Offset? _confettiOrigin;

  late final List<_FaqItem> _faqs;

  @override
  void initState() {
    super.initState();
    _confettiController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 950),
    );
    _faqs = [
      _FaqItem(
        question: 'Who is eligible to participate in the referral program?',
        answer:
            'Any registered MySect account holder, company director, or authorized corporate representative can participate. There are no fees or application forms needed to start referring business peers.',
      ),
      _FaqItem(
        question: 'When and how do I receive my RM200 reward?',
        answer:
            'Once your referred company completes their secretarial onboarding, appoints a licensed company secretary, or finishes incorporation on MySect, your reward is verified. You can choose direct DuitNow bank transfer (processed within 7 business days) or apply it as credit towards your annual secretarial plan.',
      ),
      _FaqItem(
        question: 'What benefit does my referred friend receive?',
        answer:
            'Your referred contact receives an immediate RM100 discount applied automatically towards their new company incorporation package or their first annual corporate secretarial plan.',
      ),
      _FaqItem(
        question: 'Can I refer an existing Sdn Bhd that already has a secretary?',
        answer:
            'Yes! MySect makes transferring company secretaries seamless under Section 241 of the Companies Act 2016. When an existing company transfers their company secretarial service to MySect, you earn the same RM200 reward upon transfer completion.',
      ),
      _FaqItem(
        question: 'Is there a limit to how many companies I can refer?',
        answer:
            'There is no limit at all. You can refer an unlimited number of companies, business partners, or subsidiary entities. For every company that successfully onboards, you receive RM200.',
      ),
      _FaqItem(
        question: 'How do I track the status of my referrals?',
        answer:
            'You can track all referred companies right on this dashboard under "Your Referral Activity". In addition, you will receive real-time push notifications whenever a referral signs up or activates their statutory subscription.',
      ),
    ];
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  void _triggerConfetti() {
    final iconBox = _copyIconKey.currentContext?.findRenderObject() as RenderBox?;
    final pageBox = context.findRenderObject() as RenderBox?;
    if (iconBox != null && pageBox != null) {
      final globalCenter = iconBox.localToGlobal(iconBox.size.center(Offset.zero));
      _confettiOrigin = pageBox.globalToLocal(globalCenter);
    } else {
      _confettiOrigin = null;
    }
    _confettiController.forward(from: 0);
  }

  void _copyToClipboard(String text, String label, {bool showSnackBar = true}) {
    Clipboard.setData(ClipboardData(text: text)).then((_) {
      if (!mounted) return;
      if (text == _referralLink) {
        setState(() => _linkCopied = true);
        _triggerConfetti();
        Future.delayed(const Duration(seconds: 2), () {
          if (mounted) {
            setState(() => _linkCopied = false);
          }
        });
      }
      if (!showSnackBar) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          dismissDirection: DismissDirection.down,
          content: Text(
            '$label copied to clipboard!',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
          ),
          backgroundColor: const Color(0xFF062AAE),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          duration: const Duration(seconds: 3),
        ),
      );
    });
  }

  void _shareLink() {
    final inviteMessage =
        'Join me on MySect for effortless company secretarial management: $_referralLink';
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Share Referral Link',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  _referralLink,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: const Color(0xFF062AAE),
                  ),
                ),
                const SizedBox(height: 16),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFEFF6FF),
                    child: Icon(Icons.copy_rounded, color: Color(0xFF062AAE)),
                  ),
                  title: Text(
                    'Copy Referral Link',
                    style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 14),
                  ),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _copyToClipboard(_referralLink, 'Referral link');
                  },
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFECFDF5),
                    child: Icon(Icons.chat_rounded, color: Color(0xFF059669)),
                  ),
                  title: Text(
                    'Share Invite Message',
                    style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 14),
                  ),
                  subtitle: Text(
                    'Copies invite text with your link for WhatsApp, Telegram, or SMS',
                    style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey.shade600),
                  ),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _copyToClipboard(inviteMessage, 'Referral invite');
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: Stack(
        children: [
          SafeArea(
        top: false,
        child: Column(
          children: [
            const AppTopHeader(),
            Expanded(
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Top App Bar Navigation
                    Padding(
                      padding: const EdgeInsets.only(
                        left: AppTopHeader.horizontalPadding,
                        right: AppTopHeader.horizontalPadding,
                        bottom: 12,
                      ),
                      child: Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.arrow_back, color: Colors.black87),
                            onPressed: () => Navigator.pop(context),
                            padding: const EdgeInsets.all(10),
                            constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                          ),
                          const SizedBox(width: 14),
                          Text(
                            'Referral Program',
                            style: AppTopHeader.pageTitleStyle(),
                          ),
                        ],
                      ),
                    ),

                    // Hero Graphic & Title
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Center(
                        child: Column(
                          children: [
                            Image.asset(
                              'assets/referral.png',
                              height: 180,
                              fit: BoxFit.contain,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Refer a Business, Earn RM200',
                              textAlign: TextAlign.center,
                              style: GoogleFonts.poppins(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                                height: 1.25,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Invite fellow entrepreneurs, directors, and partners to simplify their corporate compliance with MySect.',
                              textAlign: TextAlign.center,
                              style: GoogleFonts.poppins(
                                fontSize: 13,
                                color: Colors.grey.shade600,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Value Proposition Badge Row
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Row(
                        children: [
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: const Color(0xFFECFDF5),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: const Color(0xFFA7F3D0)),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      const Icon(Icons.card_giftcard_rounded,
                                          size: 18, color: Color(0xFF059669)),
                                      const SizedBox(width: 6),
                                      Text(
                                        'YOU GET',
                                        style: GoogleFonts.poppins(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w700,
                                          color: const Color(0xFF059669),
                                          letterSpacing: 0.5,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'RM 200',
                                    style: GoogleFonts.poppins(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: const Color(0xFF065F46),
                                    ),
                                  ),
                                  Text(
                                    'Cash or subscription credit',
                                    style: GoogleFonts.poppins(
                                      fontSize: 11,
                                      color: const Color(0xFF047857),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: const Color(0xFFEFF6FF),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: const Color(0xFFBFDBFE)),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      const Icon(Icons.discount_rounded,
                                          size: 18, color: Color(0xFF2563EB)),
                                      const SizedBox(width: 6),
                                      Text(
                                        'THEY GET',
                                        style: GoogleFonts.poppins(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w700,
                                          color: const Color(0xFF2563EB),
                                          letterSpacing: 0.5,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'RM 100 OFF',
                                    style: GoogleFonts.poppins(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: const Color(0xFF1E40AF),
                                    ),
                                  ),
                                  Text(
                                    'On incorporation or annual plan',
                                    style: GoogleFonts.poppins(
                                      fontSize: 11,
                                      color: const Color(0xFF1D4ED8),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Referral Link Box
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.grey.shade200),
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
                                Text(
                                  'Your Referral Link',
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.grey.shade700,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF062AAE).withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    'Active',
                                    style: GoogleFonts.poppins(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                      color: const Color(0xFF062AAE),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            InkWell(
                              onTap: () => _copyToClipboard(
                                _referralLink,
                                'Referral link',
                                showSnackBar: false,
                              ),
                              borderRadius: BorderRadius.circular(10),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF1F5F9),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: Colors.grey.shade300),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.link_rounded,
                                      size: 18,
                                      color: Color(0xFF062AAE),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        _referralLink,
                                        style: GoogleFonts.poppins(
                                          color: Colors.black87,
                                          fontSize: 13,
                                          fontWeight: FontWeight.w500,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    AnimatedSwitcher(
                                      key: _copyIconKey,
                                      duration: const Duration(milliseconds: 250),
                                      transitionBuilder: (child, anim) => ScaleTransition(
                                        scale: anim,
                                        child: FadeTransition(opacity: anim, child: child),
                                      ),
                                      child: _linkCopied
                                          ? const Icon(
                                              Icons.check_rounded,
                                              key: ValueKey('copied'),
                                              size: 20,
                                              color: Color(0xFF10B981),
                                            )
                                          : const Icon(
                                              Icons.copy_rounded,
                                              key: ValueKey('copy'),
                                              size: 18,
                                              color: Color(0xFF062AAE),
                                            ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            SizedBox(
                              width: double.infinity,
                              height: 48,
                              child: ElevatedButton.icon(
                                onPressed: _shareLink,
                                icon: const Icon(
                                  Icons.share_rounded,
                                  size: 18,
                                  color: Colors.white,
                                ),
                                label: Text(
                                  'Share Link',
                                  style: GoogleFonts.poppins(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 15,
                                  ),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF062AAE),
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 28),

                    // Section: HOW IT WORKS
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: const Color(0xFF062AAE).withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(Icons.route_rounded, size: 16, color: Color(0xFF062AAE)),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            'HOW IT WORKS',
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                              color: Colors.black87,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Column(
                        children: [
                          _buildHowItWorksStep(
                            stepNumber: '1',
                            title: 'Share Your Referral Link',
                            description:
                                'Send your invite link to fellow company directors, founders, or business owners.',
                            icon: Icons.send_rounded,
                            iconColor: const Color(0xFF2563EB),
                            bgColor: const Color(0xFFEFF6FF),
                          ),
                          const SizedBox(height: 12),
                          _buildHowItWorksStep(
                            stepNumber: '2',
                            title: 'Friend Signs Up & Connects',
                            description:
                                'Your contact registers on MySect, incorporates their Sdn Bhd or transfers their existing company secretarial service.',
                            icon: Icons.domain_verification_rounded,
                            iconColor: const Color(0xFF7C3AED),
                            bgColor: const Color(0xFFF5F3FF),
                          ),
                          const SizedBox(height: 12),
                          _buildHowItWorksStep(
                            stepNumber: '3',
                            title: 'Both Parties Get Rewarded',
                            description:
                                'You receive RM200 via DuitNow or subscription credit, and your friend gets RM100 off their compliance fees.',
                            icon: Icons.paid_rounded,
                            iconColor: const Color(0xFF059669),
                            bgColor: const Color(0xFFECFDF5),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 32),

                    // Section: FREQUENTLY ASKED QUESTIONS
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: const Color(0xFF062AAE).withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(Icons.help_outline_rounded,
                                size: 16, color: Color(0xFF062AAE)),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            'FREQUENTLY ASKED QUESTIONS',
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                              color: Colors.black87,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Column(
                        children: List.generate(_faqs.length, (index) {
                          return _buildFaqCard(_faqs[index], index);
                        }),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Need Assistance CTA Card
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF062AAE), Color(0xFF1E40AF)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.support_agent_rounded, color: Colors.white, size: 24),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    'Have Questions About Referrals?',
                                    style: GoogleFonts.poppins(
                                      color: Colors.white,
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Our secretarial support team is available during standard Malaysian business hours to help with partner referrals or bulk group inquiries.',
                              style: GoogleFonts.poppins(
                                color: Colors.white.withValues(alpha: 0.9),
                                fontSize: 12,
                                height: 1.4,
                              ),
                            ),
                            const SizedBox(height: 14),
                            ElevatedButton.icon(
                              onPressed: () {
                                final now = TimeOfDay.now().format(context);
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => ActiveChatPage(
                                      title: 'Secretarial Support',
                                      isResolved: false,
                                      isAssistant: true,
                                      initialMessages: [
                                        ChatMessage(
                                          text:
                                              'Hi! I am MySect AI Assistant. How can I help you with referrals or secretarial support?',
                                          isMe: false,
                                          time: now,
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                              icon: const Icon(Icons.chat_bubble_outline_rounded,
                                  size: 16, color: Color(0xFF062AAE)),
                              label: Text(
                                'Chat With Secretarial Support',
                                style: GoogleFonts.poppins(
                                  color: const Color(0xFF062AAE),
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _confettiController,
                builder: (context, _) {
                  if (_confettiController.isDismissed ||
                      _confettiController.value == 0 ||
                      _confettiController.value >= 1.0) {
                    return const SizedBox.shrink();
                  }
                  return CustomPaint(
                    painter: _ConfettiPainter(
                      progress: _confettiController.value,
                      origin: _confettiOrigin,
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHowItWorksStep({
    required String stepNumber,
    required String title,
    required String description,
    required IconData icon,
    required Color iconColor,
    required Color bgColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Icon(icon, color: iconColor, size: 22),
                Positioned(
                  top: 2,
                  right: 4,
                  child: Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      color: iconColor,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      stepNumber,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                        height: 1,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFaqCard(_FaqItem item, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: item.isExpanded ? const Color(0xFF062AAE).withValues(alpha: 0.4) : Colors.grey.shade200,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () {
            setState(() {
              item.isExpanded = !item.isExpanded;
            });
          },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        item.question,
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                          color: item.isExpanded ? const Color(0xFF062AAE) : Colors.black87,
                          height: 1.3,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(
                      item.isExpanded ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
                      color: item.isExpanded ? const Color(0xFF062AAE) : Colors.grey.shade600,
                      size: 20,
                    ),
                  ],
                ),
                if (item.isExpanded) ...[
                  const SizedBox(height: 10),
                  const Divider(height: 1),
                  const SizedBox(height: 10),
                  Text(
                    item.answer,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: Colors.grey.shade700,
                      height: 1.45,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ConfettiPainter extends CustomPainter {
  final double progress;
  final Offset? origin;

  _ConfettiPainter({required this.progress, this.origin});

  static const _colors = [
    Color(0xFF062AAE),
    Color(0xFF10B981),
    Color(0xFFF59E0B),
    Color(0xFFEC4899),
    Color(0xFF8B5CF6),
    Color(0xFF0EA5E9),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final center = origin ?? Offset(size.width * 0.8, size.height * 0.4);
    final opacity = (1.0 - Curves.easeIn.transform(progress)).clamp(0.0, 1.0);
    if (opacity <= 0) return;

    const count = 24;
    for (int i = 0; i < count; i++) {
      final rand = math.Random(i * 97 + 13);
      final angle = -math.pi + rand.nextDouble() * math.pi * 2;
      final speed = 60.0 + rand.nextDouble() * 110.0;
      final t = Curves.easeOut.transform(progress);
      final dx = math.cos(angle) * speed * t;
      final dy = math.sin(angle) * speed * t + 110.0 * progress * progress;

      final paint = Paint()
        ..color = _colors[i % _colors.length].withValues(alpha: opacity);

      canvas.save();
      canvas.translate(center.dx + dx, center.dy + dy);
      canvas.rotate(progress * (i.isEven ? 6.0 : -6.0));
      if (i % 3 == 0) {
        canvas.drawCircle(Offset.zero, 3.2, paint);
      } else {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(-4, -2.2, 8, 4.4),
            const Radius.circular(1.2),
          ),
          paint,
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.origin != origin;
}

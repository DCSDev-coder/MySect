import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';
import '../notifications/notifications_page.dart';
import 'package:google_fonts/google_fonts.dart';
import '../transactions/transactions_page.dart';
import '../transactions/submit_ssm_filing_page.dart';
import '../files/files_page.dart';
import '../chat/chat_page.dart';
import '../more/more_page.dart';
import '../widgets/custom_bottom_nav_bar.dart';
import '../tasks/document_needed_page.dart';
import '../tasks/files_to_submit_page.dart';
import '../tasks/lhdn_stamping_select_page.dart';
import '../tasks/replies_needed_page.dart';
import '../services/company_service.dart';
import '../models/company_model.dart';
import '../services/ssm_filing_service.dart';
import '../services/compliance_service.dart';
import '../services/notification_service.dart';
import '../widgets/mysect_stroke_logo_loader.dart';
import '../widgets/app_top_header.dart';

class HomePage extends StatefulWidget {
  final int initialIndex;
  final bool initialDocsFilter;
  final bool initialReplyFilter;

  const HomePage({
    super.key,
    this.initialIndex = 0,
    this.initialDocsFilter = false,
    this.initialReplyFilter = false,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with SingleTickerProviderStateMixin {
  late int _selectedIndex;
  final CompanyService _companyService = CompanyService.instance;
  late String _selectedCompany;
  bool _isDropdownOpen = false;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  late bool _docsFilterForTransactions;
  late bool _replyFilterForTransactions;
  int _transactionsResetToken = 0;
  bool _isSwitchingTab = false;
  late final AnimationController _refreshAnimController;
  bool _isRefreshing = false;
  double _pullDistance = 0.0;
  static const double _refreshTriggerDistance = 56.0;

  void _onTabSelected(int index) {
    if (index == _selectedIndex) return;
    setState(() {
      _isSwitchingTab = true;
      _selectedIndex = index;
      if (index == 1) {
        _docsFilterForTransactions = false;
        _replyFilterForTransactions = false;
        _transactionsResetToken++;
      }
    });
    Future.delayed(const Duration(milliseconds: 2000), () {
      if (mounted) {
        setState(() {
          _isSwitchingTab = false;
        });
      }
    });
  }

  Future<void> _handleRefresh() async {
    await _companyService.syncFromAdmin();
    await ComplianceService.instance.syncFromBackend();
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _triggerHomeRefresh() async {
    if (_isRefreshing) return;
    _refreshAnimController.repeat();
    setState(() {
      _isRefreshing = true;
      _pullDistance = 0.0;
    });
    try {
      await _handleRefresh();
    } finally {
      if (mounted) {
        _refreshAnimController.stop();
        _refreshAnimController.reset();
        setState(() {
          _isRefreshing = false;
          _pullDistance = 0.0;
        });
      }
    }
  }

  void _scheduleSetState(VoidCallback fn) {
    if (!mounted) return;
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(fn);
      });
    } else {
      setState(fn);
    }
  }

  void _scheduleTriggerHomeRefresh() {
    if (!mounted || _isRefreshing) return;
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _triggerHomeRefresh();
      });
    } else {
      _triggerHomeRefresh();
    }
  }

  bool _handleHomeScrollNotification(ScrollNotification notification) {
    if (notification.depth != 0 || _isRefreshing) return false;

    if (notification is ScrollUpdateNotification) {
      final pixels = notification.metrics.pixels;
      if (pixels < 0) {
        final nextPull = (-pixels).clamp(0.0, 96.0);
        if (nextPull != _pullDistance) {
          _scheduleSetState(() => _pullDistance = nextPull);
        }
        if (notification.dragDetails == null &&
            _pullDistance >= _refreshTriggerDistance) {
          _scheduleTriggerHomeRefresh();
        }
      } else if (_pullDistance > 0 && pixels >= 0) {
        _scheduleSetState(() => _pullDistance = 0.0);
      }
    } else if (notification is OverscrollNotification) {
      if (notification.overscroll < 0 && notification.metrics.pixels <= 0) {
        final nextPull = (_pullDistance - notification.overscroll).clamp(0.0, 96.0);
        if (nextPull != _pullDistance) {
          _scheduleSetState(() => _pullDistance = nextPull);
        }
      }
    } else if (notification is ScrollEndNotification) {
      if (_pullDistance >= _refreshTriggerDistance) {
        _scheduleTriggerHomeRefresh();
      } else if (_pullDistance > 0) {
        _scheduleSetState(() => _pullDistance = 0.0);
      }
    }

    return false;
  }

  List<Map<String, dynamic>> _getEventsForDay(DateTime day) {
    final tasks = ComplianceService.instance.getTasksForDay(day, _selectedCompany);
    if (tasks.isNotEmpty) {
      return tasks.map((t) {
        return {
          'month': DateFormat('MMM').format(t.dueDate).toUpperCase(),
          'day': t.dueDate.day.toString(),
          'title': t.title,
          'subtitle': t.subtitle.isNotEmpty ? t.subtitle : (t.instructions ?? ''),
          'timeRemaining': t.timeRemainingText,
          'pillBgColor': t.pillBgColor,
          'pillTextColor': t.pillTextColor,
          'category': t.category,
        };
      }).toList();
    }
    return [];
  }

  @override
  void initState() {
    super.initState();
    _refreshAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 950),
    );
    _selectedIndex = widget.initialIndex;
    _selectedDay = _focusedDay;
    _docsFilterForTransactions = widget.initialDocsFilter;
    _replyFilterForTransactions = widget.initialReplyFilter;
    _selectedCompany = _companyService.selectedCompany?.name ?? 'Data Center Specialists Sdn Bhd (M)';
    _companyService.addListener(_onCompanyServiceUpdate);
    SsmFilingService.instance.addListener(_onFilingUpdate);
    ComplianceService.instance.addListener(_onComplianceUpdate);
  }

  @override
  void dispose() {
    _refreshAnimController.dispose();
    _companyService.removeListener(_onCompanyServiceUpdate);
    SsmFilingService.instance.removeListener(_onFilingUpdate);
    ComplianceService.instance.removeListener(_onComplianceUpdate);
    super.dispose();
  }

  void _onCompanyServiceUpdate() {
    if (mounted) {
      setState(() {
        _selectedCompany = _companyService.selectedCompany?.name ?? _selectedCompany;
      });
    }
  }

  void _onFilingUpdate() {
    if (mounted) {
      setState(() {});
    }
  }

  void _onComplianceUpdate() {
    if (mounted) {
      setState(() {});
    }
  }

  List<String> get _companies => _companyService.companyNames;

  Widget _buildTaskCard({
    required String number,
    required Color color,
    required String title,
    required String subtitle,
    VoidCallback? onTap,
    EdgeInsetsGeometry margin = const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    bool isCompact = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: margin,
        padding: EdgeInsets.all(isCompact ? 14 : 16),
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
              width: isCompact ? 36 : 40,
              height: isCompact ? 36 : 40,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: Text(
                  number,
                  style: GoogleFonts.poppins(
                    fontSize: isCompact ? 15 : 18,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ),
            ),
            SizedBox(width: isCompact ? 12 : 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: isCompact ? 14 : 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: isCompact ? 11.5 : 12,
                      color: Colors.black87,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 4),
            Icon(Icons.chevron_right, color: Colors.blue.shade900),
          ],
        ),
      ),
    );
  }

  /// Lays out task cards in 1 column on mobile, 2 on tablet (>= 600px),
  /// and 3 on desktop (>= 1000px).
  Widget _buildResponsiveTaskGrid(List<Widget Function(bool isCompact)> cardBuilders) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double width = constraints.maxWidth;
        final int columns = width >= 1000 ? 3 : (width >= 600 ? 2 : 1);

        if (columns == 1) {
          return Column(
            children: cardBuilders.map((buildCard) => buildCard(false)).toList(),
          );
        }

        final List<Widget> rows = [];
        for (int i = 0; i < cardBuilders.length; i += columns) {
          final List<Widget> rowChildren = [];
          for (int col = 0; col < columns; col++) {
            final int index = i + col;
            if (col > 0) {
              rowChildren.add(const SizedBox(width: 12));
            }
            if (index < cardBuilders.length) {
              rowChildren.add(Expanded(child: cardBuilders[index](true)));
            } else {
              rowChildren.add(const Expanded(child: SizedBox.shrink()));
            }
          }
          rows.add(
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: rowChildren,
                ),
              ),
            ),
          );
        }

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Column(children: rows),
        );
      },
    );
  }

  Widget _buildDeadlineCard({
    required String month,
    required String day,
    required String title,
    required String subtitle,
    required String timeRemaining,
    Color pillBgColor = const Color(0xFFFFF7A3),
    Color pillTextColor = const Color(0xFFFF8A00),
    VoidCallback? onTap,
  }) {
    return Container(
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey.shade200),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      decoration: const BoxDecoration(
                        color: Color(0xFFD71920),
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(8),
                        ),
                      ),
                      child: Text(
                        month,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.vertical(
                          bottom: Radius.circular(8),
                        ),
                      ),
                      child: Text(
                        day,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          color: Colors.black,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Divider(color: Colors.grey.shade300, height: 1),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: pillBgColor,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: pillTextColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      timeRemaining,
                      style: GoogleFonts.poppins(
                        color: pillTextColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),

              if (timeRemaining.toLowerCase() != 'completed')
                InkWell(
                  onTap: onTap,
                  borderRadius: BorderRadius.circular(4),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4.0,
                      vertical: 4.0,
                    ),
                    child: Row(
                      children: [
                        Text(
                          'File Now',
                          style: GoogleFonts.poppins(
                            color: const Color(0xFF006D67),
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.arrow_forward,
                          color: Color(0xFF006D67),
                          size: 18,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }


  Widget _buildSecretarialPlanCard(Company? comp) {
    if (comp == null) return const SizedBox.shrink();

    final isExpired = comp.isSubscriptionExpired;
    final isExpiringSoon = comp.isSubscriptionExpiringSoon;
    // Keep Home uncluttered when the plan is active; only surface the banner
    // at the top when action is needed (expiring soon or expired).
    if (!isExpired && !isExpiringSoon) return const SizedBox.shrink();

    final days = comp.daysUntilSubscriptionExpiry;

    Color bgColor;
    Color borderColor;
    Color badgeBg;
    Color badgeText;
    String badgeTitle;
    IconData icon;
    Color iconColor;

    if (isExpired) {
      bgColor = const Color(0xFFFEF2F2);
      borderColor = const Color(0xFFFCA5A5);
      badgeBg = const Color(0xFFFEE2E2);
      badgeText = const Color(0xFFB91C1C);
      badgeTitle = 'EXPIRED • HANDLING SUSPENDED';
      icon = Icons.payments_rounded;
      iconColor = const Color(0xFFDC2626);
    } else if (isExpiringSoon) {
      bgColor = const Color(0xFFFFFBEB);
      borderColor = const Color(0xFFFDE68A);
      badgeBg = const Color(0xFFFEF3C7);
      badgeText = const Color(0xFFB45309);
      badgeTitle = 'RENEWAL DUE IN ${days}D';
      icon = Icons.access_time_filled_rounded;
      iconColor = const Color(0xFFD97706);
    } else {
      bgColor = Colors.white;
      borderColor = const Color(0xFFE2E8F0);
      badgeBg = const Color(0xFFECFDF5);
      badgeText = const Color(0xFF047857);
      badgeTitle = 'PLAN ACTIVE';
      icon = Icons.verified_user_rounded;
      iconColor = const Color(0xFF059669);
    }

    final String infoTitle = isExpired
        ? 'Secretarial Services Suspended'
        : (isExpiringSoon ? 'Secretarial Plan Expiring Soon' : 'Monthly Secretarial Plan');
    final String infoMessage = isExpired
        ? 'Your monthly plan expired on ${comp.formattedSubscriptionExpiry}. Secretary Lim Mei Ling cannot handle filings, review documents, or lodge statutory returns for ${comp.name} until renewed.'
        : (isExpiringSoon
            ? 'Your monthly secretarial plan for ${comp.name} expires in $days days (${comp.formattedSubscriptionExpiry}). Please renew to keep statutory filings and secretarial coverage active.'
            : 'Your monthly secretarial plan for ${comp.name} is active until ${comp.formattedSubscriptionExpiry}. Secretarial compliance and statutory reviews are actively covered.');

    return Container(
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor, width: isExpired ? 1.5 : 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: isExpired
                        ? const Color(0xFFFEE2E2)
                        : (isExpiringSoon ? const Color(0xFFFEF3C7) : const Color(0xFFEFF6FF)),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: iconColor, size: 20),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Monthly Secretarial Plan',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF0F172A),
                          height: 1.25,
                        ),
                      ),
                      if (isExpired) ...[
                        const SizedBox(height: 3),
                        Text(
                          'Please renew your secretarial plan to resume service.',
                          style: GoogleFonts.poppins(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFF991B1B),
                            height: 1.35,
                          ),
                        ),
                      ],
                      const SizedBox(height: 3),
                      Text(
                        'Valid until: ${comp.formattedSubscriptionExpiry}',
                        style: GoogleFonts.poppins(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: isExpired
                              ? const Color(0xFFDC2626)
                              : (isExpiringSoon ? const Color(0xFFD97706) : const Color(0xFF64748B)),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: badgeBg,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          badgeTitle,
                          style: GoogleFonts.poppins(
                            fontSize: 9.5,
                            fontWeight: FontWeight.bold,
                            color: badgeText,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 4),
                GestureDetector(
                  onTap: () => _showPlanInfoDialog(context, infoTitle, infoMessage),
                  behavior: HitTestBehavior.opaque,
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: Icon(
                      Icons.info_outline_rounded,
                      size: 20,
                      color: isExpired
                          ? const Color(0xFFB91C1C)
                          : (isExpiringSoon ? const Color(0xFFB45309) : const Color(0xFF64748B)),
                    ),
                  ),
                ),
              ],
            ),
            if (isExpiringSoon) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFFDE68A)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.notifications_active_outlined, size: 16, color: Color(0xFFD97706)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Payment reminder: Your plan expires in $days days. Please renew to keep coverage active.',
                        style: GoogleFonts.poppins(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF92400E),
                          height: 1.35,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ] else if (!isExpired) ...[
              const SizedBox(height: 10),
              Text(
                'Secretarial compliance & statutory reviews actively covered.',
                style: GoogleFonts.poppins(fontSize: 11.5, color: const Color(0xFF475569)),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _showPlanInfoDialog(BuildContext context, String title, String message) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        final screenSize = MediaQuery.sizeOf(dialogContext);
        final isLandscape = screenSize.width > screenSize.height;

        if (isLandscape) {
          return Dialog(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 380),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.info_outline_rounded,
                          color: Color(0xFF062AAE),
                          size: 22,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            title,
                            style: GoogleFonts.poppins(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF0F172A),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Flexible(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 30),
                        child: SingleChildScrollView(
                          child: Text(
                            message,
                            textAlign: TextAlign.justify,
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              color: const Color(0xFF475569),
                              height: 1.45,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () => Navigator.pop(dialogContext),
                        child: Text(
                          'Close',
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF062AAE),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(
            children: [
              const Icon(Icons.info_outline_rounded, color: Color(0xFF062AAE), size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF0F172A),
                  ),
                ),
              ),
            ],
          ),
          content: Text(
            message,
            textAlign: TextAlign.justify,
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: const Color(0xFF475569),
              height: 1.45,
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
        );
      },
    );
  }

  Widget _buildNotificationBell() {
    return AnimatedBuilder(
      animation: NotificationService.instance,
      builder: (context, _) {
        final unreadCount = NotificationService.instance.unreadCount;
        return IconButton(
          padding: const EdgeInsets.all(10),
          icon: Stack(
            clipBehavior: Clip.none,
            children: [
              const Icon(
                Icons.notifications_none,
                color: Colors.black87,
                size: 28,
              ),
              if (unreadCount > 0)
                Positioned(
                  right: 2,
                  top: 2,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: const Color(0xFFDC2626),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 1),
                    ),
                  ),
                ),
            ],
          ),
          onPressed: () {
            if (_selectedCompany == 'Test Enterprise') {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  dismissDirection: DismissDirection.down,
                  content: Text(
                    'Notifications are unavailable to view.',
                    style: GoogleFonts.poppins(color: Colors.white),
                  ),
                  backgroundColor: const Color(0xFF062AAE),
                  duration: const Duration(seconds: 3),
                ),
              );
              return;
            }
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const NotificationsPage(),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildHomeTopLogo() {
    final pullProgress = (_pullDistance / _refreshTriggerDistance).clamp(0.0, 1.0);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Center(
        child: AnimatedBuilder(
          animation: _refreshAnimController,
          builder: (context, _) {
            final eased =
                Curves.easeInOutCubic.transform(_refreshAnimController.value);
            final angleY = _isRefreshing
                ? eased * 2 * math.pi
                : (pullProgress > 0 ? pullProgress * 0.35 : 0.0);
            final scale = _isRefreshing
                ? 0.94 + 0.10 * math.sin(_refreshAnimController.value * math.pi)
                : 1.0 + 0.08 * pullProgress;

            return Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.0015)
                ..rotateY(angleY)
                ..scaleByDouble(scale, scale, 1.0, 1.0),
              child: Image.asset(
                'assets/mysect_logo.png',
                width: 92,
                height: 32,
                fit: BoxFit.contain,
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildHomeView() {
    return SafeArea(
      top: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AppTopHeader(),
          Expanded(
            child: NotificationListener<ScrollNotification>(
              onNotification: _handleHomeScrollNotification,
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(
                  parent: AlwaysScrollableScrollPhysics(),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHomeTopLogo(),
                    Padding(
                      padding: const EdgeInsets.only(
                        left: AppTopHeader.horizontalPadding,
                        right: AppTopHeader.horizontalPadding,
                        bottom: 6.0,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Good Morning,',
                                      style: GoogleFonts.poppins(
                                        fontSize: 16,
                                        color: Colors.black,
                                      ),
                                    ),
                                    Theme(
                                      data: Theme.of(context).copyWith(
                                        hoverColor: Colors.transparent,
                                        focusColor: Colors.transparent,
                                        splashColor: Colors.transparent,
                                        highlightColor: Colors.transparent,
                                      ),
                                      child: PopupMenuButton<String>(
                                        tooltip: '',
                                        color: Colors.white,
                                        surfaceTintColor: Colors.white,
                                        onSelected: (String newValue) {
                                          setState(() {
                                            _selectedCompany = newValue;
                                            _isDropdownOpen = false;
                                          });
                                          _companyService.selectCompanyByName(newValue);
                                        },
                                        onOpened: () {
                                          setState(() {
                                            _isDropdownOpen = true;
                                          });
                                        },
                                        onCanceled: () {
                                          setState(() {
                                            _isDropdownOpen = false;
                                          });
                                        },
                                        offset: const Offset(0, 30),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Flexible(
                                              child: Text(
                                                _selectedCompany,
                                                style: GoogleFonts.poppins(
                                                  fontSize: 18,
                                                  fontWeight: FontWeight.w700,
                                                  color: Colors.black,
                                                ),
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                            AnimatedRotation(
                                              turns: _isDropdownOpen ? 0.25 : 0.0,
                                              duration: const Duration(milliseconds: 200),
                                              child: const Icon(
                                                Icons.chevron_right,
                                                color: Colors.black,
                                              ),
                                            ),
                                          ],
                                        ),
                                        itemBuilder: (BuildContext context) {
                                          return _companies.map((String value) {
                                            return PopupMenuItem<String>(
                                              value: value,
                                              child: Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.spaceBetween,
                                                children: [
                                                  Expanded(
                                                    child: Text(
                                                      value,
                                                      style: GoogleFonts.poppins(
                                                        fontSize: 16,
                                                        fontWeight: FontWeight.w500,
                                                        color: value == 'Test Enterprise'
                                                            ? Colors.grey
                                                            : Colors.black,
                                                      ),
                                                      overflow: TextOverflow.ellipsis,
                                                    ),
                                                  ),
                                                  if (value == 'Test Enterprise')
                                                    const Icon(
                                                      Icons.lock,
                                                      size: 18,
                                                      color: Colors.grey,
                                                    ),
                                                ],
                                              ),
                                            );
                                          }).toList();
                                        },
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              _buildNotificationBell(),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Wrap(
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 8,
                            runSpacing: 4,
                            children: [
                              Text(
                                'Financial Year 2026',
                                style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  color: Colors.black87,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 6,
                                    height: 6,
                                    decoration: BoxDecoration(
                                      color: _companyService.isConnectedToAdmin
                                          ? const Color(0xFF10B981)
                                          : const Color(0xFF062AAE),
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    _companyService.selectedCompany?.assignedFirmName ?? 'MySect Verified',
                                    style: GoogleFonts.poppins(
                                      fontSize: 11,
                                      color: _companyService.isConnectedToAdmin
                                          ? const Color(0xFF065F46)
                                          : const Color(0xFF062AAE),
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    if (_selectedCompany == 'Test Enterprise')
                      Padding(
                        padding: const EdgeInsets.only(top: 80.0),
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Image.asset(
                                'assets/locked_icon.png',
                                height: 250,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'Company Locked',
                                style: GoogleFonts.poppins(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'You do not have access to this company.',
                                style: GoogleFonts.poppins(
                                  fontSize: 16,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    else ...[
                      if (_companyService.selectedCompany != null &&
                          (_companyService.selectedCompany!.isSubscriptionExpired ||
                              _companyService.selectedCompany!.isSubscriptionExpiringSoon)) ...[
                        const SizedBox(height: 12),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16.0),
                          child: _buildSecretarialPlanCard(_companyService.selectedCompany),
                        ),
                      ],
                      const SizedBox(height: 16),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: Text(
                          'UPCOMING DEADLINES',
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: Container(
                          padding: const EdgeInsets.only(bottom: 12.0),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey.shade300),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: TableCalendar(
                            firstDay: DateTime.utc(2020, 10, 16),
                            lastDay: DateTime.utc(2030, 3, 14),
                            focusedDay: _focusedDay,
                            selectedDayPredicate: (day) {
                              return isSameDay(_selectedDay, day);
                            },
                            onDaySelected: (selectedDay, focusedDay) {
                              setState(() {
                                _selectedDay = selectedDay;
                                _focusedDay = focusedDay;
                              });
                            },
                            eventLoader: _getEventsForDay,
                            calendarFormat: CalendarFormat.month,
                            headerStyle: const HeaderStyle(
                              formatButtonVisible: false,
                              titleCentered: true,
                            ),
                            daysOfWeekHeight: 32.0,
                            rowHeight: 46.0,
                            daysOfWeekStyle: const DaysOfWeekStyle(
                              weekdayStyle: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                                color: Colors.black87,
                              ),
                              weekendStyle: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                                color: Color(0xFFD71920),
                              ),
                              decoration: BoxDecoration(
                                border: Border(
                                  bottom: BorderSide(
                                    color: Color(0xFFEEEEEE),
                                    width: 1.0,
                                  ),
                                ),
                              ),
                            ),
                            calendarBuilders: CalendarBuilders(
                              markerBuilder: (context, date, events) {
                                if (events.isNotEmpty) {
                                  return Center(
                                    child: Transform.translate(
                                      offset: const Offset(13, -10),
                                      child: Container(
                                        width: 7,
                                        height: 7,
                                        decoration: const BoxDecoration(
                                          color: Color(0xFFD71920),
                                          shape: BoxShape.circle,
                                          boxShadow: [
                                            BoxShadow(
                                              color: Colors.black26,
                                              blurRadius: 2,
                                              offset: Offset(0, 1),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  );
                                }
                                return null;
                              },
                            ),
                            calendarStyle: const CalendarStyle(
                              cellMargin: EdgeInsets.all(4.0),
                              selectedDecoration: BoxDecoration(
                                color: Color(0xFF062AAE),
                                shape: BoxShape.circle,
                              ),
                              todayDecoration: BoxDecoration(
                                color: Colors.black26,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (_selectedDay != null)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Tasks for ${DateFormat.yMMMd().format(_selectedDay!)}',
                                style: GoogleFonts.poppins(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black,
                                ),
                              ),
                              const SizedBox(height: 16),
                              if (_getEventsForDay(_selectedDay!).isEmpty)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 16.0),
                                  child: Text(
                                    'No tasks scheduled for this day',
                                    style: GoogleFonts.poppins(
                                      color: Colors.grey.shade500,
                                      fontStyle: FontStyle.italic,
                                    ),
                                  ),
                                )
                              else
                                ..._getEventsForDay(_selectedDay!).map((event) {
                                  return Padding(
                                    padding: const EdgeInsets.only(
                                      bottom: 16.0,
                                    ),
                                    child: _buildDeadlineCard(
                                      month: event['month'],
                                      day: event['day'],
                                      title: event['title'],
                                      subtitle: event['subtitle'],
                                      timeRemaining: event['timeRemaining'],
                                      pillBgColor:
                                          event['pillBgColor'] ??
                                          const Color(0xFFFFF7A3),
                                      pillTextColor:
                                          event['pillTextColor'] ??
                                          const Color(0xFFFF8A00),
                                      onTap: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) => SubmitSsmFilingPage(
                                              initialTitle: event['title'],
                                              initialDescription: event['subtitle'],
                                              initialFilingType: event['title'].toString().contains('Annual Return')
                                                  ? 'Section 68 Annual Return'
                                                  : 'General Submission & Inquiry',
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  );
                                }),
                            ],
                          ),
                        ),
                      const SizedBox(height: 24),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: Text(
                          'REQUIRED TASKS',
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      _buildResponsiveTaskGrid([
                        (isCompact) => _buildTaskCard(
                              number: 'RM',
                              color: const Color(0xFF7C3AED),
                              title: 'Request LHDN Document Stamping',
                              subtitle: 'Official stamp duty adjudication & certificate',
                              margin: isCompact
                                  ? EdgeInsets.zero
                                  : const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              isCompact: isCompact,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => const LhdnStampingSelectPage(),
                                  ),
                                );
                              },
                            ),
                        (isCompact) => _buildTaskCard(
                              number: '${FilesToSubmitPage.pendingSubmissionCount()}',
                              color: const Color(0xFF062AAE),
                              title: 'File That Needs to be Submitted',
                              subtitle: 'Upload files for secretary review',
                              margin: isCompact
                                  ? EdgeInsets.zero
                                  : const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              isCompact: isCompact,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => const FilesToSubmitPage(),
                                  ),
                                );
                              },
                            ),
                        (isCompact) => _buildTaskCard(
                              number: '${SsmFilingService.instance.waitingSecretaryCount}',
                              color: Colors.blue.shade700,
                              title: 'Waiting for Secretary Review',
                              subtitle: 'Files sent to your secretary for review',
                              margin: isCompact
                                  ? EdgeInsets.zero
                                  : const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              isCompact: isCompact,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => const DocumentNeededPage(),
                                  ),
                                );
                              },
                            ),
                        (isCompact) => _buildTaskCard(
                              number: '${SsmFilingService.instance.secretaryRepliesNeededCount}',
                              color: Colors.red.shade400,
                              title: 'Secretary Replies (Action Needed)',
                              subtitle: 'Clarifications & missing docs requested',
                              margin: isCompact
                                  ? EdgeInsets.zero
                                  : const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              isCompact: isCompact,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => const RepliesNeededPage(),
                                  ),
                                );
                              },
                            ),
                      ]),
                      const SizedBox(height: 100),
                    ],
                  ],
                ),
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
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          _selectedCompany == 'Test Enterprise' && _selectedIndex != 0
              ? SafeArea(
                  top: true,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Image.asset('assets/locked_icon.png', height: 250),
                              const SizedBox(height: 16),
                              Text(
                                'Company Locked',
                                style: GoogleFonts.poppins(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'You do not have access to this company.',
                                style: GoogleFonts.poppins(
                                  fontSize: 16,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              : IndexedStack(
                  index: _selectedIndex,
                  children: [
                    _buildHomeView(),
                    TransactionsPage(
                      initialDocumentsNeededFilter: _docsFilterForTransactions,
                      initialReplyNeededFilter: _replyFilterForTransactions,
                      tabResetToken: _transactionsResetToken,
                    ),
                    const FilesPage(),
                    const ChatPage(),
                    const MorePage(),
                  ],
                ),
          if (_isSwitchingTab)
            Positioned.fill(
              child: Container(
                color: Colors.white.withValues(alpha: 0.90),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const RepeatingStrokeLogoLoader(
                        width: 90,
                        height: 32,
                        cycleDuration: const Duration(milliseconds: 1600),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Loading...',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF062AAE),
                          letterSpacing: 0.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: _selectedIndex,
        onTap: _onTabSelected,
      ),
    );
  }
}

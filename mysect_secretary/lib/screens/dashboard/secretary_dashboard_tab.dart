import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../models/compliance_task_model.dart';
import '../../models/ssm_filing_model.dart';
import '../../services/secretary_compliance_service.dart';
import '../../services/secretary_document_service.dart';
import '../../services/secretary_filing_service.dart';
import '../../services/secretary_notification_service.dart';
import '../companies/company_documents_folder_page.dart';
import '../notifications/secretary_notifications_page.dart';
import '../submissions/secretary_filing_detail_page.dart';

class SecretaryDashboardTab extends StatefulWidget {
  final VoidCallback onNavigateToQueue;
  final VoidCallback? onNavigateToCompanies;
  final VoidCallback? onNavigateToSubmissions;
  final VoidCallback? onNavigateToSubscription;
  final VoidCallback? onNavigateToCalendar;

  const SecretaryDashboardTab({
    super.key,
    required this.onNavigateToQueue,
    this.onNavigateToCompanies,
    this.onNavigateToSubmissions,
    this.onNavigateToSubscription,
    this.onNavigateToCalendar,
  });

  @override
  State<SecretaryDashboardTab> createState() => _SecretaryDashboardTabState();
}

class _SecretaryDashboardTabState extends State<SecretaryDashboardTab> {
  ScrollController? _scrollController;
  DateTime _calendarMonth = DateTime(DateTime.now().year, DateTime.now().month, 1);
  DateTime? _selectedCalendarDay;
  bool _showScrollToTop = false;

  ScrollController get _controller => _scrollController ??= ScrollController();

  @override
  void dispose() {
    _scrollController?.dispose();
    super.dispose();
  }

  void _scrollToTop() {
    final ctrl = _controller;
    if (ctrl.hasClients) {
      ctrl.animateTo(
        0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final service = SecretaryDocumentService.instance;
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 650;
    final isDesktop = screenWidth >= 850;

    return AnimatedBuilder(
      animation: Listenable.merge([
        service,
        SecretaryComplianceService.instance,
        SecretaryFilingService.instance,
      ]),
      builder: (context, _) {
        return Scaffold(
          backgroundColor: isMobile ? Colors.white : const Color(0xFFF8FAFC),
          body: Stack(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Static Pinned Greeting Header
                  Container(
                color: isMobile ? Colors.white : const Color(0xFFF8FAFC),
                padding: EdgeInsets.fromLTRB(
                  isMobile ? 16 : 24,
                  isMobile ? (MediaQuery.of(context).padding.top + 14) : 20,
                  isMobile ? 16 : 24,
                  12,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Welcome back, ${service.profile.name}',
                            style: GoogleFonts.poppins(
                              fontSize: isMobile ? 18 : 20,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF0F172A),
                            ),
                          ),
                          const SizedBox(height: 1),
                          Text(
                            service.profile.firmName,
                            style: GoogleFonts.poppins(
                              fontSize: 11.5,
                              color: const Color(0xFF64748B),
                              fontWeight: FontWeight.w500,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    if (isMobile) ...[
                      const SizedBox(width: 8),
                      AnimatedBuilder(
                        animation: SecretaryNotificationService.instance,
                        builder: (context, _) {
                          final unreadCount = SecretaryNotificationService
                              .instance.unreadCount;
                          return IconButton(
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                            icon: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                const Icon(
                                  Icons.notifications_none,
                                  color: Colors.black87,
                                  size: 24,
                                ),
                                if (unreadCount > 0)
                                  Positioned(
                                    right: 1,
                                    top: 1,
                                    child: Container(
                                      width: 8,
                                      height: 8,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFDC2626),
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: Colors.white,
                                          width: 1.5,
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      const SecretaryNotificationsPage(),
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ],
                  ],
                ),
              ),
              Expanded(
                child: NotificationListener<ScrollNotification>(
                  onNotification: (notification) {
                    if (notification is ScrollUpdateNotification ||
                        notification is ScrollEndNotification) {
                      final shouldShow = notification.metrics.pixels > 40;
                      if (shouldShow != _showScrollToTop) {
                        setState(() => _showScrollToTop = shouldShow);
                      }
                    }
                    return false;
                  },
                  child: RefreshIndicator(
                    onRefresh: () => service.syncFromBackend(),
                    color: const Color(0xFF062AAE),
                    child: SingleChildScrollView(
                    controller: _controller,
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsets.fromLTRB(
                      isMobile ? 16 : 24,
                      4,
                      isMobile ? 16 : 24,
                      isMobile ? 12 : 20,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // TOP 4 KPI STAT CARDS
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final isMobileKpi = constraints.maxWidth < 620;
                      final card1 = _buildKpiCard(
                        icon: Icons.apartment_rounded,
                        iconColor: const Color(0xFF062AAE),
                        iconBg: const Color(0xFFDBEAFE),
                        value: '4',
                        label: 'Companies',
                        trendIcon: Icons.trending_up_rounded,
                        trendColor: const Color(0xFF10B981),
                        valueColor: const Color(0xFF0F172A),
                        isCompact: isMobileKpi,
                        onTap: widget.onNavigateToCompanies ?? () {},
                      );
                      final card2 = _buildKpiCard(
                        icon: Icons.checklist_rounded,
                        iconColor: const Color(0xFF2563EB),
                        iconBg: const Color(0xFFEFF6FF),
                        value: '5',
                        label: 'Pending Tasks',
                        trendIcon: Icons.trending_up_rounded,
                        trendColor: const Color(0xFF10B981),
                        valueColor: const Color(0xFF0F172A),
                        isCompact: isMobileKpi,
                        onTap: widget.onNavigateToQueue,
                      );
                      final card3 = _buildKpiCard(
                        icon: Icons.warning_amber_rounded,
                        iconColor: const Color(0xFF0284C7),
                        iconBg: const Color(0xFFE0F2FE),
                        value: '4',
                        label: 'Overdue Items',
                        trendIcon: Icons.warning_amber_rounded,
                        trendColor: const Color(0xFFDC2626),
                        valueColor: const Color(0xFFDC2626),
                        isCompact: isMobileKpi,
                        onTap: widget.onNavigateToQueue,
                      );
                      final card4 = _buildKpiCard(
                        icon: Icons.calendar_today_rounded,
                        iconColor: const Color(0xFF0891B2),
                        iconBg: const Color(0xFFCFFAFE),
                        value: '0',
                        label: 'Upcoming Deadlines',
                        trendIcon: Icons.trending_up_rounded,
                        trendColor: const Color(0xFF10B981),
                        valueColor: const Color(0xFF0F172A),
                        isCompact: isMobileKpi,
                        onTap: widget.onNavigateToCompanies ?? () {},
                      );

                      if (isMobileKpi) {
                        return Column(
                          children: [
                            Row(children: [card1, const SizedBox(width: 8), card2]),
                            const SizedBox(height: 8),
                            Row(children: [card3, const SizedBox(width: 8), card4]),
                          ],
                        );
                      }

                      return Row(
                        children: [
                          card1,
                          const SizedBox(width: 14),
                          card2,
                          const SizedBox(width: 14),
                          card3,
                          const SizedBox(width: 14),
                          card4,
                        ],
                      );
                    },
                  ),

                  const SizedBox(height: 16),

                  // SECTIONS (Desktop: Wide Calendar under KPIs + 3-col cards, Mobile: Calendar right under KPIs)
                  if (isDesktop) ...[
                    // Full-width Wide Calendar right under the 4 KPI Status Cards
                    _buildUpcomingDeadlinesCard(isWide: true),
                    const SizedBox(height: 16),
                    LayoutBuilder(
                      builder: (context, rowConstraints) {
                        if (rowConstraints.maxWidth >= 1020) {
                          return IntrinsicHeight(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Expanded(child: _buildCompanyHealthCard(context)),
                                const SizedBox(width: 16),
                                Expanded(child: _buildLatestRequestCard(showAll: false)),
                                const SizedBox(width: 16),
                                Expanded(child: _buildMyTasksCard()),
                              ],
                            ),
                          );
                        }
                        return Column(
                          children: [
                            IntrinsicHeight(
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Expanded(child: _buildCompanyHealthCard(context)),
                                  const SizedBox(width: 16),
                                  Expanded(child: _buildLatestRequestCard(showAll: false)),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                            _buildMyTasksCard(),
                          ],
                        );
                      },
                    ),
                  ] else ...[
                    // Distinct Mobile Flow:
                    // 1. Upcoming Deadlines Calendar (separate card)
                    _buildUpcomingDeadlinesCard(isWide: false),
                    const SizedBox(height: 14),

                    // 2. My Tasks (separate card)
                    _buildMyTasksCard(),
                    const SizedBox(height: 14),

                    // 3. Company Health (Portfolio Status with navigation chevrons)
                    _buildCompanyHealthCard(context),
                    const SizedBox(height: 14),

                    // 4. Latest Request (Client Chats & Unread Count)
                    _buildLatestRequestCard(showAll: false),
                  ],

                  const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            ],
          ),
              if (isMobile && _showScrollToTop)
                Positioned(
                  right: 16,
                  bottom: 16,
                  child: FloatingActionButton.small(
                    heroTag: 'dashboard_scroll_top',
                    onPressed: _scrollToTop,
                    backgroundColor: const Color(0xFF062AAE),
                    foregroundColor: Colors.white,
                    elevation: 4,
                    tooltip: 'Go up',
                    child: const Icon(Icons.arrow_upward_rounded, size: 20),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  // Top KPI Card Widget
  Widget _buildKpiCard({
    required IconData icon,
    Color iconColor = const Color(0xFF062AAE),
    Color iconBg = const Color(0xFFDBEAFE),
    required String value,
    required String label,
    required IconData trendIcon,
    required Color trendColor,
    required Color valueColor,
    required VoidCallback onTap,
    bool isCompact = false,
  }) {
    return Expanded(
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(isCompact ? 12 : 14),
          border: Border.all(color: const Color(0xFFE2E8F0)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(isCompact ? 12 : 14),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: isCompact ? 10 : 12,
                vertical: isCompact ? 8 : 12,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        width: isCompact ? 26 : 32,
                        height: isCompact ? 26 : 32,
                        decoration: BoxDecoration(
                          color: iconBg,
                          borderRadius: BorderRadius.circular(isCompact ? 7 : 8),
                        ),
                        child: Center(
                          child: Icon(
                            icon,
                            color: iconColor,
                            size: isCompact ? 13 : 16,
                          ),
                        ),
                      ),
                      Icon(
                        trendIcon,
                        color: trendColor,
                        size: isCompact ? 16 : 20,
                      ),
                    ],
                  ),
                  SizedBox(height: isCompact ? 6 : 8),
                  Text(
                    value,
                    style: GoogleFonts.poppins(
                      fontSize: isCompact ? 19 : 24,
                      fontWeight: FontWeight.w700,
                      color: valueColor,
                      height: 1,
                    ),
                  ),
                  SizedBox(height: isCompact ? 2 : 4),
                  Text(
                    label,
                    style: GoogleFonts.poppins(
                      fontSize: isCompact ? 10 : 10.5,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF64748B),
                      letterSpacing: -0.2,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Section Card Container Wrapper
  Widget _buildSectionCard({
    required String title,
    Widget? titleBadge,
    String? actionText,
    VoidCallback? onAction,
    required Widget content,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Flexible(
                      child: Text(
                        title,
                        style: GoogleFonts.poppins(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF0F172A),
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (titleBadge != null) ...[
                      const SizedBox(width: 8),
                      titleBadge,
                    ],
                  ],
                ),
              ),
              if (actionText != null && onAction != null) ...[
                const SizedBox(width: 8),
                InkWell(
                  onTap: onAction,
                  borderRadius: BorderRadius.circular(6),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          actionText,
                          style: GoogleFonts.poppins(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF64748B),
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.arrow_forward_rounded,
                          size: 13,
                          color: Color(0xFF64748B),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),
          content,
        ],
      ),
    );
  }

  // Company Status Card (Distinct Portfolio style with navigation arrows)
  Widget _buildCompanyHealthCard(BuildContext context) {
    return _buildSectionCard(
      title: 'Company Status',
      actionText: 'View all',
      onAction: widget.onNavigateToCompanies,
      content: Column(
        children: [
          _buildCompanyHealthItem(
            context: context,
            companyName: 'Data Center Specialists Sdn Bhd (M)',
            ssmNo: '202101039281 (1429581-X)',
            statusBadge: '2 Pending',
            statusBadgeColor: const Color(0xFFD97706),
            statusBadgeBg: const Color(0xFFFEF3C7),
            iconColor: const Color(0xFFD97706),
            iconBg: const Color(0xFFFEF3C7),
          ),
          const SizedBox(height: 8),
          _buildCompanyHealthItem(
            context: context,
            companyName: 'C2 Coffee + Candle',
            ssmNo: '202001019482 (1382941-T)',
            statusBadge: 'Compliant',
            statusBadgeColor: const Color(0xFF059669),
            statusBadgeBg: const Color(0xFFECFDF5),
            iconColor: const Color(0xFF059669),
            iconBg: const Color(0xFFECFDF5),
          ),
          const SizedBox(height: 8),
          _buildCompanyHealthItem(
            context: context,
            companyName: '5Luxe Scents Co.',
            ssmNo: '202201082918 (1482910-P)',
            overdueCount: 1,
            statusBadge: 'Overdue',
            statusBadgeColor: const Color(0xFFDC2626),
            statusBadgeBg: const Color(0xFFFEE2E2),
            iconColor: const Color(0xFFE11D48),
            iconBg: const Color(0xFFFEE2E2),
          ),
          const SizedBox(height: 8),
          _buildCompanyHealthItem(
            context: context,
            companyName: 'Test Enterprise',
            ssmNo: '202401999999 (999999-T)',
            overdueCount: 1,
            statusBadge: 'Unpaid',
            statusBadgeColor: const Color(0xFFDC2626),
            statusBadgeBg: const Color(0xFFFEE2E2),
            iconColor: const Color(0xFFE11D48),
            iconBg: const Color(0xFFFEE2E2),
          ),
        ],
      ),
    );
  }

  // 1. DEADLINES: Interactive Month Calendar + Highlighted Deadline Dates + Task List
  Widget _buildDeadlineItemsList({bool isWide = false}) {
    final allTasks = List<ComplianceTask>.from(
      SecretaryComplianceService.instance.tasks,
    )
      ..removeWhere((t) => t.status.toLowerCase() == 'completed')
      ..sort((a, b) => a.dueDate.compareTo(b.dueDate));

    final firstOfMonth = DateTime(_calendarMonth.year, _calendarMonth.month, 1);
    final daysInMonth = DateTime(_calendarMonth.year, _calendarMonth.month + 1, 0).day;
    final leadingEmpty = firstOfMonth.weekday - 1; // Mon = 1 -> 0 empty
    final totalCells = ((leadingEmpty + daysInMonth) / 7).ceil() * 7;
    final today = DateTime.now();

    // Map day-of-month -> tasks due on that day in the displayed month
    final Map<int, List<ComplianceTask>> monthTasksByDay = {};
    for (final task in allTasks) {
      if (task.dueDate.year == _calendarMonth.year &&
          task.dueDate.month == _calendarMonth.month) {
        monthTasksByDay.putIfAbsent(task.dueDate.day, () => []).add(task);
      }
    }

    final filteredTasks = _selectedCalendarDay != null
        ? allTasks
            .where((t) =>
                t.dueDate.year == _selectedCalendarDay!.year &&
                t.dueDate.month == _selectedCalendarDay!.month &&
                t.dueDate.day == _selectedCalendarDay!.day)
            .toList()
        : allTasks;
    final displayedTasks = filteredTasks.take(3).toList();

    final calendarCard = Container(
      padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Column(
            children: [
              // Month Header
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.chevron_left_rounded, size: 20),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(minWidth: 30, minHeight: 30),
                    onPressed: () {
                      setState(() {
                        _calendarMonth = DateTime(
                          _calendarMonth.year,
                          _calendarMonth.month - 1,
                          1,
                        );
                        _selectedCalendarDay = null;
                      });
                    },
                  ),
                  Expanded(
                    child: Center(
                      child: Text(
                        DateFormat('MMMM yyyy').format(_calendarMonth),
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF0F172A),
                        ),
                      ),
                    ),
                  ),
                  if (_selectedCalendarDay != null)
                    TextButton(
                      onPressed: () => setState(() => _selectedCalendarDay = null),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(
                        'Show All',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF062AAE),
                        ),
                      ),
                    ),
                  IconButton(
                    icon: const Icon(Icons.chevron_right_rounded, size: 20),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(minWidth: 30, minHeight: 30),
                    onPressed: () {
                      setState(() {
                        _calendarMonth = DateTime(
                          _calendarMonth.year,
                          _calendarMonth.month + 1,
                          1,
                        );
                        _selectedCalendarDay = null;
                      });
                    },
                  ),
                ],
              ),
              const SizedBox(height: 6),
              // Weekday Labels
              Row(
                children: const [
                  _CalendarWeekdayLabel('M'),
                  _CalendarWeekdayLabel('T'),
                  _CalendarWeekdayLabel('W'),
                  _CalendarWeekdayLabel('T'),
                  _CalendarWeekdayLabel('F'),
                  _CalendarWeekdayLabel('S'),
                  _CalendarWeekdayLabel('S'),
                ],
              ),
              const SizedBox(height: 4),
              // Day Grid
              for (int week = 0; week < totalCells ~/ 7; week++)
                Row(
                  children: [
                    for (int col = 0; col < 7; col++)
                      Expanded(
                        child: Builder(
                          builder: (context) {
                            final cellIdx = week * 7 + col;
                            final dayNum = cellIdx - leadingEmpty + 1;
                            if (dayNum < 1 || dayNum > daysInMonth) {
                              return const SizedBox(height: 34);
                            }

                            final cellDate = DateTime(
                              _calendarMonth.year,
                              _calendarMonth.month,
                              dayNum,
                            );
                            final dayTasks = monthTasksByDay[dayNum] ?? const [];
                            final hasDeadline = dayTasks.isNotEmpty;
                            final isSelected = _selectedCalendarDay != null &&
                                _selectedCalendarDay!.year == cellDate.year &&
                                _selectedCalendarDay!.month == cellDate.month &&
                                _selectedCalendarDay!.day == cellDate.day;
                            final isToday = today.year == cellDate.year &&
                                today.month == cellDate.month &&
                                today.day == cellDate.day;

                            const Color highlightColor = Color(0xFFDC2626);

                            return GestureDetector(
                              onTap: () {
                                setState(() {
                                  _selectedCalendarDay =
                                      isSelected ? null : cellDate;
                                });
                              },
                              child: Container(
                                height: 34,
                                margin: const EdgeInsets.all(1.5),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? const Color(0xFF062AAE)
                                      : hasDeadline
                                          ? highlightColor.withValues(alpha: 0.14)
                                          : Colors.transparent,
                                  borderRadius: BorderRadius.circular(8),
                                  border: isToday && !isSelected
                                      ? Border.all(
                                          color: const Color(0xFF062AAE),
                                          width: 1.2,
                                        )
                                      : null,
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      '$dayNum',
                                      style: GoogleFonts.poppins(
                                        fontSize: 11.5,
                                        fontWeight: hasDeadline || isSelected || isToday
                                            ? FontWeight.w700
                                            : FontWeight.w500,
                                        color: isSelected
                                            ? Colors.white
                                            : hasDeadline
                                                ? highlightColor
                                                : const Color(0xFF334155),
                                      ),
                                    ),
                                    if (hasDeadline)
                                      Container(
                                        width: 5,
                                        height: 5,
                                        margin: const EdgeInsets.only(top: 1),
                                        decoration: BoxDecoration(
                                          color: isSelected
                                              ? Colors.white
                                              : highlightColor,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                  ],
                ),
            ],
          ),
        );

    final tasksListWidget = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (displayedTasks.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Text(
              _selectedCalendarDay != null
                  ? 'No deadlines on ${DateFormat('dd MMM yyyy').format(_selectedCalendarDay!)}.'
                  : 'No upcoming deadlines.',
              style: GoogleFonts.poppins(fontSize: 11.5, color: const Color(0xFF64748B)),
              textAlign: TextAlign.center,
            ),
          )
        else
          for (int i = 0; i < displayedTasks.length; i++) ...[
            if (i > 0) const SizedBox(height: 8),
            InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => CompanyDocumentsFolderPage(
                      companyName: displayedTasks[i].companyName,
                    ),
                  ),
                );
              },
              child: _buildCalendarDeadlineItem(
                day: DateFormat('dd').format(displayedTasks[i].dueDate),
                month: DateFormat('MMM').format(displayedTasks[i].dueDate).toUpperCase(),
                title: displayedTasks[i].title,
                company: displayedTasks[i].companyName,
                urgency: displayedTasks[i].timeRemainingText,
                urgencyColor: displayedTasks[i].pillTextColor,
                urgencyBg: displayedTasks[i].pillBgColor,
              ),
            ),
          ],
      ],
    );

    if (isWide) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: 5, child: calendarCard),
          const SizedBox(width: 16),
          Expanded(flex: 6, child: tasksListWidget),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        calendarCard,
        const SizedBox(height: 12),
        tasksListWidget,
      ],
    );
  }

  Widget _buildCalendarDeadlineItem({
    required String day,
    required String month,
    required String title,
    required String company,
    required String urgency,
    required Color urgencyColor,
    required Color urgencyBg,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFF1F5F9)),
      ),
      child: Row(
        children: [
          // Calendar Date Block
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFCBD5E1)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.02),
                  blurRadius: 4,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  day,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF062AAE),
                    height: 1.0,
                  ),
                ),
                Text(
                  month,
                  style: GoogleFonts.poppins(
                    fontSize: 8.5,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF64748B),
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF0F172A),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  company,
                  style: GoogleFonts.poppins(
                    fontSize: 10.5,
                    color: const Color(0xFF64748B),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2.5),
            decoration: BoxDecoration(
              color: urgencyBg,
              borderRadius: BorderRadius.circular(5),
            ),
            child: Text(
              urgency,
              style: GoogleFonts.poppins(
                fontSize: 9.5,
                fontWeight: FontWeight.bold,
                color: urgencyColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 2. MY TASKS: Live Review Queue SSM Tasks
  Widget _buildTaskItemsList() {
    final allFilings = SecretaryFilingService.instance.filings;
    final openFilings = allFilings
        .where((f) => f.status != SsmFilingStatus.completed)
        .toList();
    final tasks = (openFilings.isNotEmpty ? openFilings : allFilings)
        .take(4)
        .toList();

    if (tasks.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Center(
          child: Text(
            'All review tasks are completed.',
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: const Color(0xFF64748B),
            ),
          ),
        ),
      );
    }

    return Column(
      children: [
        for (int i = 0; i < tasks.length; i++) ...[
          if (i > 0) const SizedBox(height: 8),
          _buildFilingTaskRow(tasks[i]),
        ],
      ],
    );
  }

  Widget _buildFilingTaskRow(SsmFiling filing) {
    final IconData icon;
    final Color color;
    final Color bg;
    final String actionLabel;

    switch (filing.status) {
      case SsmFilingStatus.waitingSecretaryReview:
        icon = Icons.rate_review_rounded;
        color = const Color(0xFF062AAE);
        bg = const Color(0xFFDBEAFE);
        actionLabel = 'Review →';
      case SsmFilingStatus.secretaryReplied:
        icon = Icons.forum_rounded;
        color = const Color(0xFF7C3AED);
        bg = const Color(0xFFF3E8FF);
        actionLabel = 'Open →';
      case SsmFilingStatus.waitingClientApproval:
        icon = Icons.draw_rounded;
        color = const Color(0xFFD97706);
        bg = const Color(0xFFFEF3C7);
        actionLabel = 'Check →';
      case SsmFilingStatus.lodgedToSsm:
        icon = Icons.account_balance_rounded;
        color = const Color(0xFF059669);
        bg = const Color(0xFFECFDF5);
        actionLabel = 'View →';
      case SsmFilingStatus.completed:
        icon = Icons.check_circle_rounded;
        color = const Color(0xFF059669);
        bg = const Color(0xFFECFDF5);
        actionLabel = 'View →';
    }

    return _buildActionTaskItem(
      icon: icon,
      iconColor: color,
      iconBg: bg,
      title: filing.title,
      company: '${filing.companyName} • Due ${filing.deadline}',
      actionLabel: actionLabel,
      actionColor: color,
      onAction: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => SecretaryFilingDetailPage(
              filingId: filing.id,
            ),
          ),
        );
      },
    );
  }

  Widget _buildActionTaskItem({
    required IconData icon,
    required Color iconColor,
    required Color iconBg,
    required String title,
    required String company,
    required String actionLabel,
    required Color actionColor,
    required VoidCallback onAction,
  }) {
    final isMobile = MediaQuery.sizeOf(context).width < 768;

    return Material(
      color: const Color(0xFFF8FAFC),
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onAction,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFFF1F5F9)),
          ),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: Icon(icon, color: iconColor, size: 16),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF0F172A),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      company,
                      style: GoogleFonts.poppins(
                        fontSize: 10.5,
                        color: const Color(0xFF64748B),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (isMobile)
                const Icon(
                  Icons.chevron_right_rounded,
                  size: 16,
                  color: Color(0xFF94A3B8),
                )
              else
                ElevatedButton(
                  onPressed: onAction,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: actionColor,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  child: Text(
                    actionLabel,
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  // Upcoming Deadlines Card (for Desktop)
  Widget _buildUpcomingDeadlinesCard({bool isWide = false}) {
    return _buildSectionCard(
      title: 'Upcoming Deadlines',
      actionText: 'View all',
      onAction: widget.onNavigateToCalendar ?? widget.onNavigateToCompanies,
      content: _buildDeadlineItemsList(isWide: isWide),
    );
  }

  // My Tasks Card (for Desktop)
  Widget _buildMyTasksCard() {
    return _buildSectionCard(
      title: 'My Tasks',
      actionText: 'View all',
      onAction: widget.onNavigateToQueue,
      content: _buildTaskItemsList(),
    );
  }

  // 3. LATEST REQUEST: Client Chat & Inquiry Requests + Total Unread Chats
  Widget _buildLatestRequestCard({bool showAll = true}) {
    final filings = List<SsmFiling>.from(SecretaryFilingService.instance.filings);

    // Unread chats: threads where the latest message is from the client
    final unreadChatFilings = filings
        .where((f) => f.messages.isNotEmpty && !f.messages.last.isFromSecretary)
        .toList();
    final totalUnreadChats = unreadChatFilings.length;

    final displayItems = unreadChatFilings.take(showAll ? 5 : 3).toList();

    return _buildSectionCard(
      title: 'Latest Request',
      titleBadge: Container(
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          color: totalUnreadChats > 0
              ? const Color(0xFFDC2626)
              : const Color(0xFF062AAE),
          shape: BoxShape.circle,
        ),
        child: Center(
          child: Text(
            '$totalUnreadChats',
            style: GoogleFonts.poppins(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ),
      ),
      actionText: 'Open Chat',
      onAction: widget.onNavigateToSubmissions,
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (displayItems.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Center(
                child: Text(
                  'No unread chats.',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: const Color(0xFF64748B),
                  ),
                ),
              ),
            )
          else
            for (int i = 0; i < displayItems.length; i++)
              InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => SecretaryFilingDetailPage(
                        filingId: displayItems[i].id,
                      ),
                    ),
                  );
                },
                child: _buildTimelineItem(
                  title: displayItems[i].messages.isNotEmpty
                      ? '${displayItems[i].companyName} • ${displayItems[i].title}'
                      : displayItems[i].title,
                  author: displayItems[i].messages.isNotEmpty
                      ? '${displayItems[i].messages.last.senderName}: ${displayItems[i].messages.last.text}'
                      : displayItems[i].companyName,
                  time: displayItems[i].messages.isNotEmpty
                      ? displayItems[i].messages.last.time
                      : displayItems[i].deadline,
                  icon: (displayItems[i].messages.isNotEmpty &&
                          !displayItems[i].messages.last.isFromSecretary)
                      ? Icons.mark_chat_unread_rounded
                      : Icons.chat_bubble_outline_rounded,
                  iconColor: (displayItems[i].messages.isNotEmpty &&
                          !displayItems[i].messages.last.isFromSecretary)
                      ? const Color(0xFFDC2626)
                      : const Color(0xFF062AAE),
                  iconBg: (displayItems[i].messages.isNotEmpty &&
                          !displayItems[i].messages.last.isFromSecretary)
                      ? const Color(0xFFFEE2E2)
                      : const Color(0xFFEFF6FF),
                  isLast: i == displayItems.length - 1,
                ),
              ),
        ],
      ),
    );
  }

  Widget _buildTimelineItem({
    required String title,
    required String author,
    required String time,
    required IconData icon,
    required Color iconColor,
    required Color iconBg,
    required bool isLast,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: Icon(icon, color: iconColor, size: 16),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  '$author • $time',
                  style: GoogleFonts.poppins(
                    fontSize: 10.5,
                    color: const Color(0xFF64748B),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // 4. Company Health Item (Portfolio Card with Navigation Chevron)
  Widget _buildCompanyHealthItem({
    required BuildContext context,
    required String companyName,
    required String ssmNo,
    int overdueCount = 0,
    required String statusBadge,
    required Color statusBadgeColor,
    required Color statusBadgeBg,
    required Color iconColor,
    required Color iconBg,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFF1F5F9)),
      ),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => CompanyDocumentsFolderPage(companyName: companyName),
            ),
          );
        },
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: Icon(Icons.apartment_rounded, color: iconColor, size: 17),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      companyName,
                      style: GoogleFonts.poppins(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF0F172A),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 1),
                    Text(
                      ssmNo,
                      style: GoogleFonts.poppins(
                        fontSize: 10.5,
                        color: const Color(0xFF64748B),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (overdueCount > 0) ...[
                      const SizedBox(height: 2),
                      Text(
                        '$overdueCount overdue',
                        style: GoogleFonts.poppins(
                          fontSize: 10.5,
                          color: const Color(0xFFDC2626),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                decoration: BoxDecoration(
                  color: statusBadgeBg,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  statusBadge,
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: statusBadgeColor,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              const Icon(
                Icons.chevron_right_rounded,
                size: 16,
                color: Color(0xFF94A3B8),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CalendarWeekdayLabel extends StatelessWidget {
  final String label;
  const _CalendarWeekdayLabel(this.label);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Center(
        child: Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 10.5,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF94A3B8),
          ),
        ),
      ),
    );
  }
}

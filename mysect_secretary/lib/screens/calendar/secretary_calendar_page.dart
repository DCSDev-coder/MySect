import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../models/compliance_task_model.dart';
import '../../services/secretary_compliance_service.dart';
import '../companies/company_documents_folder_page.dart';

class SecretaryCalendarPage extends StatefulWidget {
  const SecretaryCalendarPage({super.key});

  @override
  State<SecretaryCalendarPage> createState() => _SecretaryCalendarPageState();
}

class _SecretaryCalendarPageState extends State<SecretaryCalendarPage> {
  DateTime _calendarMonth =
      DateTime(DateTime.now().year, DateTime.now().month, 1);
  DateTime? _selectedDay;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final complianceService = SecretaryComplianceService.instance;

    return AnimatedBuilder(
      animation: complianceService,
      builder: (context, _) {
        final allTasks = List<ComplianceTask>.from(complianceService.tasks)
          ..removeWhere((t) => t.status.toLowerCase() == 'completed')
          ..sort((a, b) => a.dueDate.compareTo(b.dueDate));

        final query = _searchQuery.toLowerCase().trim();
        final filteredTasks = allTasks.where((t) {
          final matchesDay = _selectedDay == null ||
              (t.dueDate.year == _selectedDay!.year &&
                  t.dueDate.month == _selectedDay!.month &&
                  t.dueDate.day == _selectedDay!.day);
          if (!matchesDay) return false;
          if (query.isEmpty) return true;
          return t.title.toLowerCase().contains(query) ||
              t.companyName.toLowerCase().contains(query) ||
              t.category.toLowerCase().contains(query);
        }).toList();

        return LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 820;

            return Container(
              color: const Color(0xFFF8FAFC),
              child: SingleChildScrollView(
                padding: EdgeInsets.all(isWide ? 24 : 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header Summary + Search
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'All Upcoming Deadlines',
                                style: GoogleFonts.poppins(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF0F172A),
                                ),
                              ),
                              Text(
                                '${allTasks.length} active statutory deadlines across all client companies',
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  color: const Color(0xFF64748B),
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (_selectedDay != null)
                          TextButton.icon(
                            onPressed: () =>
                                setState(() => _selectedDay = null),
                            icon: const Icon(Icons.close_rounded, size: 15),
                            label: Text(
                              'Show All (${DateFormat('dd MMM').format(_selectedDay!)})',
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            style: TextButton.styleFrom(
                              foregroundColor: const Color(0xFF062AAE),
                              backgroundColor: const Color(0xFFEFF6FF),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    _buildCalendarCard(allTasks, isWide: isWide),
                    const SizedBox(height: 16),
                    _buildDeadlinesListCard(filteredTasks),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildCalendarCard(
    List<ComplianceTask> allTasks, {
    required bool isWide,
  }) {
    final firstOfMonth = DateTime(_calendarMonth.year, _calendarMonth.month, 1);
    final daysInMonth =
        DateTime(_calendarMonth.year, _calendarMonth.month + 1, 0).day;
    final leadingEmpty = firstOfMonth.weekday - 1;
    final totalCells = ((leadingEmpty + daysInMonth) / 7).ceil() * 7;
    final today = DateTime.now();

    final Map<int, List<ComplianceTask>> monthTasksByDay = {};
    for (final task in allTasks) {
      if (task.dueDate.year == _calendarMonth.year &&
          task.dueDate.month == _calendarMonth.month) {
        monthTasksByDay.putIfAbsent(task.dueDate.day, () => []).add(task);
      }
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  DateFormat('MMMM yyyy').format(_calendarMonth),
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF0F172A),
                  ),
                ),
              ),
              _monthNavButton(
                Icons.chevron_left_rounded,
                () => setState(() {
                  _calendarMonth = DateTime(
                    _calendarMonth.year,
                    _calendarMonth.month - 1,
                    1,
                  );
                }),
              ),
              const SizedBox(width: 6),
              _monthNavButton(
                Icons.chevron_right_rounded,
                () => setState(() {
                  _calendarMonth = DateTime(
                    _calendarMonth.year,
                    _calendarMonth.month + 1,
                    1,
                  );
                }),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun']
                .map(
                  (d) => Expanded(
                    child: Center(
                      child: Text(
                        d,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF94A3B8),
                        ),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 8),
          for (int row = 0; row < totalCells ~/ 7; row++)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                children: [
                  for (int col = 0; col < 7; col++)
                    Expanded(
                      child: _buildDayCell(
                        cellIndex: row * 7 + col,
                        leadingEmpty: leadingEmpty,
                        daysInMonth: daysInMonth,
                        today: today,
                        monthTasksByDay: monthTasksByDay,
                        isWide: isWide,
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDayCell({
    required int cellIndex,
    required int leadingEmpty,
    required int daysInMonth,
    required DateTime today,
    required Map<int, List<ComplianceTask>> monthTasksByDay,
    required bool isWide,
  }) {
    final cellHeight = isWide ? 72.0 : 40.0;
    final dayNum = cellIndex - leadingEmpty + 1;
    if (dayNum < 1 || dayNum > daysInMonth) {
      return SizedBox(height: cellHeight);
    }

    final cellDate = DateTime(_calendarMonth.year, _calendarMonth.month, dayNum);
    final isToday = cellDate.year == today.year &&
        cellDate.month == today.month &&
        cellDate.day == today.day;
    final isSelected = _selectedDay != null &&
        _selectedDay!.year == cellDate.year &&
        _selectedDay!.month == cellDate.month &&
        _selectedDay!.day == cellDate.day;
    final dayTasks = monthTasksByDay[dayNum] ?? const [];
    final hasDeadline = dayTasks.isNotEmpty;

    return GestureDetector(
      onTap: () {
        setState(() {
          if (isSelected) {
            _selectedDay = null;
          } else {
            _selectedDay = cellDate;
          }
        });
      },
      child: Container(
        height: cellHeight,
        margin: EdgeInsets.all(isWide ? 3 : 2),
        padding: EdgeInsets.symmetric(
          horizontal: isWide ? 8 : 2,
          vertical: isWide ? 6 : 2,
        ),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFF062AAE)
              : (hasDeadline
                  ? const Color(0xFFEFF6FF)
                  : (isToday
                      ? const Color(0xFFF8FAFC)
                      : (isWide ? const Color(0xFFFAFAFA) : Colors.transparent))),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected
                ? const Color(0xFF062AAE)
                : (isToday
                    ? const Color(0xFF062AAE).withValues(alpha: 0.45)
                    : (hasDeadline
                        ? const Color(0xFFBFDBFE)
                        : (isWide
                            ? const Color(0xFFF1F5F9)
                            : Colors.transparent))),
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '$dayNum',
              style: GoogleFonts.poppins(
                fontSize: isWide ? 13.5 : 12,
                fontWeight: hasDeadline || isSelected || isToday
                    ? FontWeight.w700
                    : FontWeight.w500,
                color: isSelected
                    ? Colors.white
                    : (hasDeadline
                        ? const Color(0xFF062AAE)
                        : const Color(0xFF334155)),
              ),
            ),
            if (hasDeadline) ...[
              const SizedBox(height: 3),
              Container(
                width: isWide ? 6 : 4,
                height: isWide ? 6 : 4,
                decoration: BoxDecoration(
                  color: isSelected ? Colors.white : const Color(0xFF062AAE),
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDeadlinesListCard(List<ComplianceTask> tasks) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Search Bar
          Container(
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: TextField(
              controller: _searchController,
              onChanged: (val) => setState(() => _searchQuery = val),
              style: GoogleFonts.poppins(
                fontSize: 12.5,
                color: const Color(0xFF0F172A),
              ),
              decoration: InputDecoration(
                hintText: 'Search deadlines by company or task...',
                hintStyle: GoogleFonts.poppins(
                  fontSize: 12,
                  color: const Color(0xFF94A3B8),
                ),
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  size: 17,
                  color: Color(0xFF64748B),
                ),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(
                          Icons.close_rounded,
                          size: 16,
                          color: Color(0xFF94A3B8),
                        ),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                      )
                    : null,
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 10),
              ),
            ),
          ),
          const SizedBox(height: 14),

          if (tasks.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Text(
                _selectedDay != null
                    ? 'No deadlines on ${DateFormat('dd MMM yyyy').format(_selectedDay!)}.'
                    : 'No matching deadlines found.',
                style: GoogleFonts.poppins(
                  fontSize: 12.5,
                  color: const Color(0xFF64748B),
                ),
                textAlign: TextAlign.center,
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: tasks.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final task = tasks[index];
                return InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => CompanyDocumentsFolderPage(
                          companyName: task.companyName,
                        ),
                      ),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(9),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                          ),
                          child: Column(
                            children: [
                              Text(
                                DateFormat('dd').format(task.dueDate),
                                style: GoogleFonts.poppins(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF062AAE),
                                  height: 1.1,
                                ),
                              ),
                              Text(
                                DateFormat('MMM')
                                    .format(task.dueDate)
                                    .toUpperCase(),
                                style: GoogleFonts.poppins(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF64748B),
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
                                task.title,
                                style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF0F172A),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${task.companyName} • ${task.category}',
                                style: GoogleFonts.poppins(
                                  fontSize: 11.5,
                                  color: const Color(0xFF64748B),
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: task.pillBgColor,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            task.timeRemainingText,
                            style: GoogleFonts.poppins(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w600,
                              color: task.pillTextColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _monthNavButton(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Icon(icon, size: 18, color: const Color(0xFF334155)),
      ),
    );
  }
}

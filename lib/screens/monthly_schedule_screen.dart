import '../data/app_store.dart';
import '../data/study_schedule.dart';
import 'create_schedule_screen.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../theme/app_route.dart';
import 'schedule_detail_screen.dart';
import 'weekly_schedule_screen.dart';

/// Màn 71 – Lịch tháng
class MonthlyScheduleScreen extends StatefulWidget {
  static const String routeName = '/monthly_schedule';

  const MonthlyScheduleScreen({super.key});

  @override
  State<MonthlyScheduleScreen> createState() => _MonthlyScheduleScreenState();
}

class _MonthlyScheduleScreenState extends State<MonthlyScheduleScreen> {
  int _selectedFilter = 0;
  DateTime _selectedDate = DateUtils.dateOnly(DateTime.now());

  void _changeMonth(int offset) {
    setState(
      () => _selectedDate = DateTime(
        _selectedDate.year,
        _selectedDate.month + offset,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final plans = AppStore.watch(context).schedule;
    final events = scheduleForDay(plans, _selectedDate)
        .where(
          (plan) =>
              _selectedFilter == 0 ||
              (_selectedFilter == 2) == (plan['kind'] == 'exam'),
        )
        .toList();
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.only(
                left: AppTheme.space4,
                right: AppTheme.space16,
                top: AppTheme.space8,
              ),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      size: 20,
                    ), // TODO: thay icon Figma
                    color: AppColors.textPrimary,
                  ),
                  Expanded(
                    child: Text(
                      'Lịch tháng',
                      style: GoogleFonts.inter(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  Image.asset(
                    'assets/images/logo.png',
                    height: 32,
                    fit: BoxFit.contain,
                  ),
                ],
              ),
            ),

            // Scrollable Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppTheme.space16,
                  vertical: AppTheme.space12,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Month Calendar Card
                    _buildCalendarCard(plans),

                    Wrap(
                      children: [
                        TextButton(
                          onPressed: () => Navigator.of(context).push(
                            AppSlideRoute(
                              page: WeeklyScheduleScreen(
                                initialDate: _selectedDate,
                              ),
                            ),
                          ),
                          child: const Text('Lịch tuần'),
                        ),
                        TextButton(
                          onPressed: () => Navigator.of(context).push(
                            AppSlideRoute(page: const TodayScheduleScreen()),
                          ),
                          child: const Text('Việc cần làm hôm nay'),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppTheme.space16),

                    Wrap(
                      spacing: AppTheme.space8,
                      runSpacing: AppTheme.space8,
                      children: [
                        _buildFilterChip(0, 'Tất cả', AppColors.primary),
                        _buildFilterChip(1, 'Ca học', AppColors.cardBackground),
                        _buildFilterChip(
                          2,
                          'Lịch thi',
                          const Color(0xFFFEE2E2),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppTheme.space16),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Ngày ${_selectedDate.day}/${_selectedDate.month} · ${events.length} sự kiện',
                            style: AppTheme.h3,
                          ),
                        ),
                        TextButton.icon(
                          onPressed: () => Navigator.of(context).push(
                            AppSlideRoute(
                              page: CreateScheduleScreen(
                                initialDate: _selectedDate,
                              ),
                            ),
                          ),
                          icon: const Icon(Icons.add),
                          label: const Text('Tạo lịch'),
                        ),
                      ],
                    ),
                    if (events.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Text(
                          'Không có sự kiện trong ngày.',
                          style: AppTheme.bodySmall,
                        ),
                      ),
                    for (final event in events) ...[
                      _buildEventCard(
                        timeTag:
                            '${scheduleTime(event['start'])} – ${scheduleTime(event['end'])}',
                        title: event['title'] as String,
                        location: event['subject'] as String,
                        accentColor: AppColors.primary,
                        onTap: () => Navigator.of(context).push(
                          AppSlideRoute(
                            settings: const RouteSettings(
                              name: ScheduleDetailScreen.routeName,
                            ),
                            page: ScheduleDetailScreen(
                              planId: event['id'] as String,
                              occurrence: _selectedDate,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppTheme.space12),
                    ],
                  ],
                ),
              ),
            ),

            // Fixed Bottom Navigation Bar
          ],
        ),
      ),
    );
  }

  Widget _buildCalendarCard(List<Map<String, dynamic>> plans) {
    final first = DateTime(_selectedDate.year, _selectedDate.month);
    final days = DateUtils.getDaysInMonth(first.year, first.month);
    final offset = first.weekday - 1;
    final count = ((days + offset + 6) ~/ 7) * 7;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppTheme.space16),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(AppTheme.radiusCard),
        border: Border.all(color: AppColors.border, width: 1),
      ),
      child: Column(
        children: [
          // Month navigation & tag pills
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                tooltip: 'Tháng trước',
                onPressed: () => _changeMonth(-1),
                icon: const Icon(Icons.chevron_left),
              ),
              Expanded(
                child: Text(
                  'Tháng ${first.month}, ${first.year}',
                  textAlign: TextAlign.center,
                  style: AppTheme.h3,
                ),
              ),
              IconButton(
                tooltip: 'Tháng sau',
                onPressed: () => _changeMonth(1),
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),

          const SizedBox(height: AppTheme.space16),

          // Day of week labels
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildDOW('T2'),
              _buildDOW('T3'),
              _buildDOW('T4'),
              _buildDOW('T5'),
              _buildDOW('T6'),
              _buildDOW('T7'),
              _buildDOW('CN', isSunday: true),
            ],
          ),

          const SizedBox(height: AppTheme.space12),

          // Grid of dates
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: count,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 8,
              crossAxisSpacing: 4,
              childAspectRatio: 1.1,
            ),
            itemBuilder: (context, index) {
              final date = DateTime(
                first.year,
                first.month,
                index - offset + 1,
              );
              final day = date.day;
              final inMonth = date.month == first.month;
              final dotType = plans.any((plan) => scheduleOccurs(plan, date))
                  ? 1
                  : 0;
              final isSelected = DateUtils.isSameDay(date, _selectedDate);

              return InkWell(
                onTap: inMonth
                    ? () {
                        setState(() {
                          _selectedDate = date;
                        });
                      }
                    : null,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.primary
                            : Colors.transparent,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          '$day',
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            fontWeight: isSelected
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: isSelected
                                ? AppColors.textWhite
                                : (inMonth
                                      ? (index % 7 == 6
                                            ? const Color(0xFFDC2626)
                                            : AppColors.textPrimary)
                                      : AppColors.textSecondary.withValues(
                                          alpha: 0.4,
                                        )),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 2),
                    if (dotType > 0 && !isSelected)
                      Container(
                        width: 4,
                        height: 4,
                        decoration: BoxDecoration(
                          color: dotType == 1
                              ? AppColors.primary
                              : (dotType == 2
                                    ? const Color(0xFFDC2626)
                                    : const Color(0xFF2563EB)),
                          shape: BoxShape.circle,
                        ),
                      )
                    else
                      const SizedBox(height: 4),
                  ],
                ),
              );
            },
          ),

          const SizedBox(height: AppTheme.space16),
          const Divider(height: 1, color: AppColors.border),
          const SizedBox(height: AppTheme.space12),

          // Legend
          Row(
            children: [
              Expanded(
                child: _buildLegendItem(
                  color: const Color(0xFF1E3A8A),
                  label: 'Học tín chỉ trên lớp',
                ),
              ),
              Expanded(
                child: _buildLegendItem(
                  color: const Color(0xFFDC2626),
                  label: 'Lịch thi chính thức',
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.space8),
          Row(
            children: [
              Expanded(
                child: _buildLegendItem(
                  color: const Color(0xFFD97706),
                  label: 'Thi thử EduPath',
                ),
              ),
              Expanded(
                child: _buildLegendItem(
                  color: const Color(0xFF2563EB),
                  label: 'Deadline BTL / Bài tập',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDOW(String label, {bool isSunday = false}) {
    return SizedBox(
      width: 28,
      child: Center(
        child: Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: isSunday ? const Color(0xFFDC2626) : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }

  Widget _buildLegendItem({required Color color, required String label}) {
    return Row(
      children: [
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 11,
              color: AppColors.textSecondary,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildFilterChip(int index, String label, Color customBg) {
    final isSelected = _selectedFilter == index;
    return Expanded(
      child: InkWell(
        onTap: () {
          setState(() {
            _selectedFilter = index;
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isSelected
                ? AppColors.primary
                : (index == 2
                      ? const Color(0xFFFEF2F2)
                      : AppColors.cardBackground),
            borderRadius: BorderRadius.circular(AppTheme.radiusButton),
            border: Border.all(
              color: isSelected ? AppColors.primary : AppColors.border,
              width: 1,
            ),
          ),
          child: Center(
            child: Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                color: isSelected
                    ? AppColors.textWhite
                    : (index == 2
                          ? const Color(0xFFDC2626)
                          : AppColors.textPrimary),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEventCard({
    required String timeTag,
    required String title,
    required String location,
    required Color accentColor,
    VoidCallback? onTap,
  }) {
    return Material(
      color: AppColors.cardBackground,
      borderRadius: BorderRadius.circular(AppTheme.radiusCard),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppTheme.radiusCard),
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppTheme.radiusCard),
            border: Border.all(color: AppColors.border, width: 1),
          ),
          child: IntrinsicHeight(
            child: Row(
              children: [
                // Left thick accent stripe
                Container(
                  width: 5,
                  decoration: BoxDecoration(
                    color: accentColor,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(AppTheme.radiusCard),
                      bottomLeft: Radius.circular(AppTheme.radiusCard),
                    ),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(AppTheme.space16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          timeTag,
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: accentColor,
                          ),
                        ),
                        const SizedBox(height: AppTheme.space4),
                        Text(
                          title,
                          style: GoogleFonts.inter(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: AppTheme.space4),
                        Text(
                          location,
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            color: AppColors.textSecondary,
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
      ),
    );
  }
}

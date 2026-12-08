import 'package:flutter/material.dart';

import '../data/app_store.dart';
import '../data/study_schedule.dart';
import '../theme/app_colors.dart';
import '../theme/app_route.dart';
import '../theme/app_theme.dart';
import '../widgets/edupath_mark.dart';
import 'create_schedule_screen.dart';
import 'schedule_detail_screen.dart';

const _dayNames = [
  'Thứ Hai',
  'Thứ Ba',
  'Thứ Tư',
  'Thứ Năm',
  'Thứ Sáu',
  'Thứ Bảy',
  'Chủ Nhật',
];
const _dayShort = ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'];

class WeeklyScheduleScreen extends StatefulWidget {
  const WeeklyScheduleScreen({super.key, required this.initialDate});

  final DateTime initialDate;

  @override
  State<WeeklyScheduleScreen> createState() => _WeeklyScheduleScreenState();
}

class _WeeklyScheduleScreenState extends State<WeeklyScheduleScreen> {
  late DateTime _selected = offsetScheduleDay(widget.initialDate, 0);
  int _filter = 0;

  @override
  Widget build(BuildContext context) {
    final first = offsetScheduleDay(_selected, 1 - _selected.weekday);
    final last = offsetScheduleDay(first, 6);
    final events = scheduleForDay(AppStore.watch(context).schedule, _selected);
    final done = events
        .where((plan) => scheduleCompleted(plan, _selected))
        .length;
    final visible = events.where(
      (plan) => _filter == 0 || (_filter == 2) == (plan['kind'] == 'exam'),
    );
    return Scaffold(
      appBar: _scheduleAppBar('Lịch tuần'),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _SchedulePanel(
              child: Column(
                children: [
                  Row(
                    children: [
                      IconButton(
                        tooltip: 'Tuần trước',
                        onPressed: () => setState(
                          () => _selected = offsetScheduleDay(_selected, -7),
                        ),
                        icon: const Icon(Icons.chevron_left),
                      ),
                      Expanded(
                        child: Text(
                          '${first.day}/${first.month} – ${scheduleDate(last)}',
                          textAlign: TextAlign.center,
                          style: AppTheme.h3,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Tuần sau',
                        onPressed: () => setState(
                          () => _selected = offsetScheduleDay(_selected, 7),
                        ),
                        icon: const Icon(Icons.chevron_right),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      for (var index = 0; index < 7; index++)
                        Expanded(
                          child: Semantics(
                            selected: _selected.weekday == index + 1,
                            button: true,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(9),
                              onTap: () => setState(
                                () =>
                                    _selected = offsetScheduleDay(first, index),
                              ),
                              child: Column(
                                children: [
                                  Text(
                                    _dayShort[index],
                                    style: AppTheme.caption,
                                  ),
                                  const SizedBox(height: 4),
                                  Container(
                                    width: 30,
                                    height: 30,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: _selected.weekday == index + 1
                                          ? AppColors.primary
                                          : Colors.transparent,
                                      borderRadius: BorderRadius.circular(9),
                                    ),
                                    child: Text(
                                      '${offsetScheduleDay(first, index).day}',
                                      style: TextStyle(
                                        color: _selected.weekday == index + 1
                                            ? Colors.white
                                            : AppColors.textPrimary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _SchedulePanel(
              color: AppColors.primaryLight,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${_dayNames[_selected.weekday - 1]}, ${scheduleDate(_selected)}',
                    style: AppTheme.h3,
                  ),
                  Text(
                    'Đã hoàn thành $done/${events.length} ca',
                    style: AppTheme.bodySmall,
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    children: [
                      for (final (index, label) in [
                        'Tất cả',
                        'Lớp học',
                        'Thi & kiểm tra',
                      ].indexed)
                        ChoiceChip(
                          label: Text(label),
                          selected: _filter == index,
                          onSelected: (_) => setState(() => _filter = index),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text('Lịch trình chi tiết', style: AppTheme.h2),
            const SizedBox(height: 8),
            if (visible.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Text('Không có buổi học cho lựa chọn này.'),
              ),
            for (final plan in visible)
              _ScheduleEvent(plan: plan, day: _selected),
            TextButton.icon(
              onPressed: () => Navigator.of(context).push(
                AppSlideRoute(
                  page: CreateScheduleScreen(initialDate: _selected),
                ),
              ),
              icon: const Icon(Icons.add),
              label: const Text('Tạo lịch học'),
            ),
          ],
        ),
      ),
    );
  }
}

class TodayScheduleScreen extends StatelessWidget {
  const TodayScheduleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final today = offsetScheduleDay(DateTime.now(), 0);
    final plans = scheduleForDay(AppStore.watch(context).schedule, today);
    final done = plans.where((plan) => scheduleCompleted(plan, today)).toList();
    final pending = plans.where((plan) => !scheduleCompleted(plan, today));
    final progress = plans.isEmpty ? 0.0 : done.length / plans.length;
    int minutes(Map<String, dynamic> plan) =>
        (plan['end'] as int? ?? 0) - (plan['start'] as int? ?? 0);
    final plannedMinutes = plans.fold(
      0,
      (total, plan) => total + minutes(plan),
    );
    final doneMinutes = done.fold(0, (total, plan) => total + minutes(plan));
    return Scaffold(
      appBar: _scheduleAppBar('Việc cần làm hôm nay'),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _SchedulePanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${_dayNames[today.weekday - 1]}, ${scheduleDate(today)}',
                    style: AppTheme.h3,
                  ),
                  const SizedBox(height: 16),
                  Text('MỤC TIÊU HỌC TẬP TRONG NGÀY', style: AppTheme.caption),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${done.length} / ${plans.length} nhiệm vụ hoàn thành',
                          style: AppTheme.h3,
                        ),
                      ),
                      Text(
                        '${(progress * 100).round()}%',
                        style: AppTheme.h3.copyWith(color: AppColors.primary),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  LinearProgressIndicator(
                    value: progress,
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Đã học $doneMinutes/$plannedMinutes phút · Còn ${plannedMinutes - doneMinutes} phút',
                    style: AppTheme.bodySmall,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            if (plans.isEmpty) const Text('Hôm nay chưa có lịch học.'),
            if (done.isNotEmpty) ...[
              Text(
                'ĐÃ HOÀN THÀNH',
                style: AppTheme.h3.copyWith(color: AppColors.primary),
              ),
              const SizedBox(height: 8),
              for (final plan in done)
                _ScheduleEvent(plan: plan, day: today, checkable: true),
            ],
            if (pending.isNotEmpty) ...[
              Text('CHƯA HOÀN THÀNH', style: AppTheme.h3),
              const SizedBox(height: 8),
              for (final plan in pending)
                _ScheduleEvent(plan: plan, day: today, checkable: true),
            ],
          ],
        ),
      ),
    );
  }
}

AppBar _scheduleAppBar(String title) => AppBar(
  backgroundColor: Colors.white,
  title: Text(title, style: AppTheme.h2.copyWith(fontSize: 18)),
  actions: const [
    Padding(padding: EdgeInsets.only(right: 16), child: EduPathMark()),
  ],
);

class _SchedulePanel extends StatelessWidget {
  const _SchedulePanel({required this.child, this.color = Colors.white});

  final Widget child;
  final Color color;

  @override
  Widget build(BuildContext context) => Material(
    color: color,
    shape: RoundedRectangleBorder(
      side: const BorderSide(color: AppColors.border),
      borderRadius: BorderRadius.circular(14),
    ),
    clipBehavior: Clip.antiAlias,
    child: Padding(padding: const EdgeInsets.all(14), child: child),
  );
}

class _ScheduleEvent extends StatelessWidget {
  const _ScheduleEvent({
    required this.plan,
    required this.day,
    this.checkable = false,
  });

  final Map<String, dynamic> plan;
  final DateTime day;
  final bool checkable;

  @override
  Widget build(BuildContext context) {
    final complete = scheduleCompleted(plan, day);
    final id = plan['id'] as String;
    final title = plan['title'] as String;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: _SchedulePanel(
        child: Row(
          children: [
            if (checkable)
              Checkbox(
                value: complete,
                semanticLabel: 'Hoàn thành $title',
                onChanged: (_) async {
                  try {
                    await AppStore.read(
                      context,
                    ).toggleScheduleComplete(id, day);
                  } catch (_) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Chưa thể cập nhật buổi học.'),
                        ),
                      );
                    }
                  }
                },
              ),
            Expanded(
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(title, style: AppTheme.h3),
                subtitle: Text(
                  '${scheduleTime(plan['start'])} – ${scheduleTime(plan['end'])}'
                  ' · ${plan['subject'] ?? 'Buổi học'}${complete ? '\nĐã hoàn thành' : ''}',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push(
                  AppSlideRoute(
                    page: ScheduleDetailScreen(planId: id, occurrence: day),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

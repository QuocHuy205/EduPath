String scheduleDateKey(DateTime day) =>
    DateTime(day.year, day.month, day.day).toIso8601String();

DateTime offsetScheduleDay(DateTime day, int offset) =>
    DateTime(day.year, day.month, day.day + offset);

bool scheduleOccurs(Map<String, dynamic> plan, DateTime date) {
  final day = offsetScheduleDay(date, 0);
  final first = DateTime.tryParse(plan['date'] as String? ?? '');
  if (first == null ||
      day.isBefore(offsetScheduleDay(first, 0)) ||
      (plan['excludedDates'] as List? ?? []).contains(scheduleDateKey(day))) {
    return false;
  }
  return switch (plan['repeat']) {
    1 => true,
    2 => (plan['weekdays'] as List? ?? [first.weekday - 1]).contains(
      day.weekday - 1,
    ),
    _ => scheduleDateKey(first) == scheduleDateKey(day),
  };
}

bool scheduleCompleted(Map<String, dynamic> plan, DateTime day) =>
    (plan['completedDates'] as List? ?? []).contains(scheduleDateKey(day));

String scheduleTime(Object? value) {
  final minutes = value as int? ?? 0;
  return '${(minutes ~/ 60).toString().padLeft(2, '0')}:${(minutes % 60).toString().padLeft(2, '0')}';
}

String scheduleDate(DateTime date) => '${date.day}/${date.month}/${date.year}';

List<Map<String, dynamic>> scheduleForDay(
  List<Map<String, dynamic>> plans,
  DateTime date,
) => plans.where((plan) => scheduleOccurs(plan, date)).toList()
  ..sort(
    (a, b) => ((a['start'] as int?) ?? 0).compareTo((b['start'] as int?) ?? 0),
  );

class ScheduleNotice {
  const ScheduleNotice(this.plan, this.date);

  final Map<String, dynamic> plan;
  final DateTime date;

  String get planId => plan['id'] as String;
  String get id => '$planId-${scheduleDateKey(date)}';
  String get title => plan['title'] as String;
  String get subject => plan['subject'] as String? ?? 'Lịch học cá nhân';
  String get notes => (plan['notes'] as String? ?? '').trim();
  bool get isExam => plan['kind'] == 'exam';
  String get time =>
      '${scheduleTime(plan['start'])} – ${scheduleTime(plan['end'])}';

  static List<ScheduleNotice> upcoming(
    List<Map<String, dynamic>> plans,
    DateTime today,
  ) => [
    for (var offset = 0; offset <= 2; offset++)
      for (final plan in scheduleForDay(
        plans,
        offsetScheduleDay(today, offset),
      ))
        if (!scheduleCompleted(plan, offsetScheduleDay(today, offset)))
          ScheduleNotice(plan, offsetScheduleDay(today, offset)),
  ];
}

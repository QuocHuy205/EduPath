import 'dart:async';

import 'package:flutter/material.dart';

import '../data/app_store.dart';
import '../data/assessment.dart';
import '../theme/app_route.dart';

String assessmentTime(Duration duration, {bool hours = false}) {
  final seconds = duration.inSeconds;
  String pad(int value) => value.toString().padLeft(2, '0');
  final minutes = hours ? (seconds ~/ 60) % 60 : seconds ~/ 60;
  final prefix = hours ? '${pad(seconds ~/ 3600)}:' : '';
  return '$prefix${pad(minutes)}:${pad(seconds % 60)}';
}

abstract class AssessmentState<T extends StatefulWidget> extends State<T> {
  late final AssessmentSession session = createSession();
  Timer? _timer;
  bool saving = false;

  AssessmentSession createSession();
  Widget resultPage(AssessmentResult result);

  Duration? get remaining {
    final time = session.remainingAt(DateTime.now());
    return time == null
        ? null
        : Duration(seconds: (time.inMilliseconds + 999) ~/ 1000);
  }

  @override
  void initState() {
    super.initState();
    if (session.timeLimit != null) {
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (session.expiredAt(DateTime.now())) {
          unawaited(complete());
        } else {
          setState(() {});
        }
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> complete() async {
    if (saving || !mounted) return;
    _timer?.cancel();
    setState(() => saving = true);
    final result = session.finish();
    final store = AppStore.read(context);
    try {
      await store.recordAssessment(result);
      final course = session.courseId;
      final lesson = session.lessonId;
      if (course != null && lesson != null && result.skipped == 0) {
        await store.updateLesson(course, lesson, complete: true);
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Chưa lưu được kết quả. Hãy thử nộp lại.'),
        ),
      );
      return;
    }
    if (!mounted) return;
    Navigator.of(
      context,
    ).pushReplacement(AppSlideRoute(page: resultPage(result)));
  }
}

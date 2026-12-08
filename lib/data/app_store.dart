import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'assessment.dart';
import 'study_schedule.dart';

class AppStore extends ChangeNotifier {
  AppStore({SharedPreferences? preferences}) : _preferences = preferences {
    final encoded = preferences?.getString(_storageKey);
    if (encoded != null) {
      try {
        _data = Map<String, dynamic>.from(jsonDecode(encoded) as Map);
      } on FormatException {
        _data = {};
      } on TypeError {
        _data = {};
      }
    }
  }

  static const _storageKey = 'edupath.local.v1';
  static const _demoSessionKey = 'edupath-demo-session';
  static const demoEmail = 'haily@student.edu.vn';
  static const demoPassword = 'EduPath2026';

  final SharedPreferences? _preferences;
  Map<String, dynamic> _data = {};
  Future<void> _pending = Future.value();

  static AppStore watch(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppStoreScope>()!.notifier!;

  static AppStore read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppStoreScope>()!.notifier!;

  bool get isDemoSession => _data['activeEmail'] == _demoSessionKey;
  String? get activeEmail =>
      isDemoSession ? demoEmail : _data['activeEmail'] as String?;
  bool get isSignedIn => activeEmail != null;

  Map<String, dynamic> _map(Object? value) =>
      value is Map ? Map<String, dynamic>.from(value) : <String, dynamic>{};

  Map<String, dynamic> _accountData(Map<String, dynamic> root) =>
      _map(_map(root['users'])[root['activeEmail'] ?? demoEmail]);

  Map<String, dynamic> get profile => {
    'name': 'Hồ Thị Hải Ly',
    'personalEmail': 'haily@gmail.com',
    'phone': '+84 123456789',
    'birthday': '15/10/2005',
    'gender': 1,
    ..._map(_accountData(_data)['profile']),
    'studentEmail': activeEmail ?? demoEmail,
  };

  String get name => profile['name'] as String;

  List<Map<String, dynamic>> _list(String name) {
    final items = _accountData(_data)[name];
    return items is List
        ? items.whereType<Map>().map(_map).toList()
        : _initialPlans(name, activeEmail ?? demoEmail);
  }

  List<Map<String, dynamic>> _initialPlans(String name, String email) {
    if (email != demoEmail) return [];
    final now = DateTime.now();
    return switch (name) {
      'goals' => [
        {
          'id': 'goal-sample-1',
          'title': 'Hoàn thành 3 môn trong tháng',
          'notes': '2 / 3 môn',
          'date': DateTime(now.year, now.month + 1, 0).toIso8601String(),
          'progress': 2 / 3,
        },
        {
          'id': 'goal-sample-2',
          'title': 'Học 20 giờ mỗi tuần',
          'notes': '18 / 20 giờ',
          'date': now.add(const Duration(days: 7)).toIso8601String(),
          'progress': 0.9,
          'type': 1,
        },
      ],
      'schedule' => [
        {
          'id': 'schedule-sample-1',
          'title': 'Ôn Chương 4 – Bảng tính',
          'subject': 'Tin học đại cương',
          'notes': 'Ôn các hàm Excel và luyện 10 câu hỏi',
          'date': DateTime(now.year, now.month, now.day).toIso8601String(),
          'start': 1170,
          'end': 1215,
          'repeat': 0,
        },
      ],
      _ => [],
    };
  }

  List<Map<String, dynamic>> get goals => _list('goals');
  List<Map<String, dynamic>> get schedule => _list('schedule');
  List<Map<String, dynamic>> get assessmentHistory => _list('assessments');

  List<Map<String, dynamic>> courseDiscussion(String courseId) => _list(
    'discussion',
  ).where((item) => item['courseId'] == courseId).toList();

  Future<void> addDiscussionPost({
    required String courseId,
    required int category,
    required String message,
  }) => _updateAccount((account) {
    account['discussion'] = [
      {
        'id': DateTime.now().microsecondsSinceEpoch.toString(),
        'courseId': courseId,
        'category': category,
        'message': message.trim(),
        'author': _map(account['profile'])['name'] ?? 'Hồ Thị Hải Ly',
        'date': DateTime.now().toIso8601String(),
      },
      ...(account['discussion'] as List? ?? []),
    ];
  });

  Future<void> updateDiscussion(String id, {String? reply}) =>
      _updateAccount((account) {
        final posts = (account['discussion'] as List? ?? [])
            .whereType<Map>()
            .map(_map)
            .toList();
        final post = posts.where((item) => item['id'] == id).firstOrNull;
        if (post == null) return;
        if (reply == null) {
          post['liked'] = post['liked'] != true;
        } else if (reply.trim().isNotEmpty) {
          post['replies'] = [...(post['replies'] as List? ?? []), reply.trim()];
        }
        account['discussion'] = posts;
      });

  List<String> get recentSearches {
    final searches = _accountData(_data)['searches'];
    return searches is List ? searches.whereType<String>().toList() : [];
  }

  List<String> completedLessons(String courseId) {
    final lessons = _map(_accountData(_data)['completedLessons'])[courseId];
    return lessons is List
        ? lessons.whereType<String>().toList()
        : _seedLessons(courseId);
  }

  List<String> _seedLessons(String courseId) =>
      activeEmail != null && activeEmail != demoEmail
      ? []
      : switch (courseId) {
          'course_1' => const ['lesson-1', 'lesson-2', 'lesson-3'],
          'course_2' || 'course_3' => const ['lesson-1'],
          _ => const [],
        };

  String? lastLesson(String courseId) =>
      _map(_accountData(_data)['lastLessons'])[courseId] as String?;

  Set<String> get studyDays => {
    ...(_accountData(_data)['studyDays'] as List? ?? []).whereType<String>(),
    for (final result in assessmentHistory)
      if (DateTime.tryParse(result['date'] as String? ?? '') case final day?)
        scheduleDateKey(day.toLocal()),
  };

  bool noticeRead(String id) =>
      (_accountData(_data)['readNotices'] as List? ?? []).contains(id);

  bool noticeDismissed(String id) =>
      (_accountData(_data)['dismissedNotices'] as List? ?? []).contains(id);

  Future<void> markNoticesRead(Iterable<String> ids) => _updateAccount(
    (account) => account['readNotices'] = {
      ...(account['readNotices'] as List? ?? []),
      ...ids,
    }.toList(),
  );

  Future<void> dismissNotice(String id) => _updateAccount((account) {
    account['dismissedNotices'] = {
      ...(account['dismissedNotices'] as List? ?? []),
      id,
    }.toList();
  });

  Future<void> _update(void Function(Map<String, dynamic>) change) {
    final result = _pending.then((_) async {
      final next = Map<String, dynamic>.from(
        jsonDecode(jsonEncode(_data)) as Map,
      );
      change(next);
      final saved = await _preferences?.setString(
        _storageKey,
        jsonEncode(next),
      );
      if (saved == false) {
        throw StateError('Không thể lưu dữ liệu trên thiết bị.');
      }
      _data = next;
      notifyListeners();
    });
    _pending = result.catchError((Object _) {});
    return result;
  }

  Future<void> _updateAccount(void Function(Map<String, dynamic>) change) =>
      _update((root) {
        final users = _map(root['users']);
        final email = root['activeEmail'] as String? ?? demoEmail;
        final account = _map(users[email]);
        change(account);
        root['users'] = users..[email] = account;
      });

  static bool validEmail(String email) =>
      RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email.trim());

  String _digest(String salt, String password) =>
      sha256.convert(utf8.encode('$salt:$password')).toString();

  Map<String, String> _credential(String password) {
    final random = Random.secure();
    final salt = base64Url.encode(
      List.generate(24, (_) => random.nextInt(256)),
    );
    return {'salt': salt, 'digest': _digest(salt, password)};
  }

  Future<bool> signIn(String email, String password) async {
    final key = email.trim().toLowerCase();
    final credential = _map(_map(_map(_data['users'])[key])['credential']);
    final salt = credential['salt'] as String?;
    final matches = salt == null
        ? key == demoEmail && password == demoPassword
        : credential['digest'] == _digest(salt, password);
    if (!matches) return false;
    await _update((root) => root['activeEmail'] = key);
    return true;
  }

  Future<void> startDemoSession() =>
      _update((root) => root['activeEmail'] = _demoSessionKey);

  Future<bool> register(
    String name,
    String email,
    String password, {
    Map<String, dynamic> initialProfile = const {},
  }) async {
    final key = email.trim().toLowerCase();
    if (key == demoEmail ||
        key == _demoSessionKey ||
        _map(_data['users']).containsKey(key)) {
      return false;
    }
    await _update((root) {
      final users = _map(root['users']);
      if (users.containsKey(key)) {
        throw StateError('Email này đã được sử dụng.');
      }
      users[key] = {
        'credential': _credential(password),
        'profile': {
          'name': name.trim(),
          'personalEmail': '',
          'phone': '',
          'birthday': '',
          ...initialProfile,
        },
      };
      root['users'] = users;
      root['activeEmail'] = key;
    });
    return true;
  }

  Future<void> signOut() => _update((root) => root.remove('activeEmail'));

  Future<void> resetDemoPassword(String replacement) => _update((root) {
    final users = _map(root['users']);
    users[demoEmail] = {
      ..._map(users[demoEmail]),
      'credential': _credential(replacement),
    };
    root['users'] = users;
  });

  Future<bool> changePassword(String current, String replacement) async {
    final email = activeEmail;
    if (email == null || isDemoSession) return false;
    final credential = _map(_accountData(_data)['credential']);
    final salt = credential['salt'] as String?;
    final verified = salt == null
        ? email == demoEmail && current == demoPassword
        : credential['digest'] == _digest(salt, current);
    if (!verified) return false;
    await _updateAccount(
      (account) => account['credential'] = _credential(replacement),
    );
    return true;
  }

  Future<void> saveProfile(Map<String, dynamic> changes) => _updateAccount(
    (account) => account['profile'] = {..._map(account['profile']), ...changes},
  );

  Future<void> rememberSearch(String query) {
    final value = query.trim();
    if (value.isEmpty) return Future.value();
    return _updateAccount((account) {
      final recent = (account['searches'] as List?) ?? [];
      account['searches'] = [
        value,
        ...recent.where(
          (item) => item.toString().toLowerCase() != value.toLowerCase(),
        ),
      ].take(8).toList();
    });
  }

  Future<void> clearSearchHistory() =>
      _updateAccount((account) => account['searches'] = <String>[]);

  bool isQuestionSaved(String id) =>
      ((_accountData(_data)['savedQuestions'] as List?) ?? []).contains(id);

  Future<void> toggleSavedQuestion(String id) => _updateAccount((account) {
    final saved = {...(account['savedQuestions'] as List? ?? [])};
    if (!saved.remove(id)) saved.add(id);
    account['savedQuestions'] = saved.toList();
  });

  bool isSaved(String key) =>
      ((_accountData(_data)['savedContent'] as List?) ?? []).contains(key);

  Future<void> toggleSaved(String key) => _updateAccount((account) {
    final saved = {...(account['savedContent'] as List? ?? [])};
    if (!saved.remove(key)) saved.add(key);
    account['savedContent'] = saved.toList();
  });

  Future<void> updateLesson(
    String courseId,
    String lessonId, {
    bool complete = false,
  }) => _updateAccount((account) {
    account['lastLessons'] = _map(account['lastLessons'])
      ..[courseId] = lessonId;
    if (complete) {
      final lessons = _map(account['completedLessons']);
      lessons[courseId] = {
        ...(lessons[courseId] as List? ?? _seedLessons(courseId)),
        lessonId,
      }.toList();
      account['completedLessons'] = lessons;
      account['studyDays'] = {
        ...(account['studyDays'] as List? ?? []),
        scheduleDateKey(DateTime.now()),
      }.toList();
    }
  });

  Future<void> recordAssessment(AssessmentResult result) =>
      _updateAccount((account) {
        final history = (account['assessments'] as List?) ?? [];
        final id =
            '${result.kind.name}-${result.completedAt.microsecondsSinceEpoch}';
        account['assessments'] = [
          {
            'id': id,
            'kind': result.kind.name,
            'title': result.title,
            'subject': result.subject,
            'date': result.completedAt.toIso8601String(),
            'correct': result.correct,
            'incorrect': result.incorrect,
            'skipped': result.skipped,
            'total': result.questions.length,
            'seconds': result.duration.inSeconds,
            'percent': result.percent,
            'questions': result.questions
                .map((question) => question.toJson())
                .toList(),
            'answers': result.answers,
          },
          ...history.where((item) => item is! Map || item['id'] != id),
        ];
      });

  Future<void> savePlan(String collection, Map<String, dynamic> plan) =>
      _updateAccount((account) {
        final items =
            (account[collection] as List?) ??
            _initialPlans(collection, activeEmail ?? demoEmail);
        final id =
            plan['id'] ?? DateTime.now().microsecondsSinceEpoch.toString();
        account[collection] = [
          {...plan, 'id': id},
          ...items.where((item) => item is! Map || item['id'] != id),
        ];
      });

  Future<void> editScheduleOccurrence({
    required String id,
    required DateTime occurrence,
    required Map<String, dynamic> edit,
  }) => _updateAccount((account) {
    final originalDate = scheduleDateKey(occurrence);
    final plans =
        (account['schedule'] as List? ??
                _initialPlans('schedule', activeEmail ?? demoEmail))
            .whereType<Map>()
            .map(_map)
            .toList();
    final original = plans.where((plan) => plan['id'] == id).firstOrNull;
    if (original == null || !scheduleOccurs(original, occurrence)) {
      throw StateError('Buổi học đã thay đổi.');
    }
    final editedDate = edit['date'] as String;
    final completion = _map(original['completion']);
    final tasks = completion.remove(originalDate);
    final done = {...(original['completedDates'] as List? ?? [])};
    final wasCompleted = done.remove(originalDate);
    original
      ..['completion'] = completion
      ..['completedDates'] = done.toList()
      ..['excludedDates'] = {
        ...(original['excludedDates'] as List? ?? []),
        originalDate,
      }.toList();
    account['schedule'] = [
      {
        ...edit,
        'id': '$id-$originalDate',
        'repeat': 0,
        'weekdays': <int>[],
        'excludedDates': <String>[],
        'completion': {editedDate: ?tasks},
        'completedDates': [if (wasCompleted) editedDate],
      },
      ...plans,
    ];
  });

  Future<void> toggleScheduleComplete(String id, DateTime day) =>
      _updateAccount((account) {
        final plans =
            (account['schedule'] as List? ??
                    _initialPlans('schedule', activeEmail ?? demoEmail))
                .whereType<Map>()
                .map(_map)
                .toList();
        final plan = plans.where((item) => item['id'] == id).firstOrNull;
        if (plan == null || !scheduleOccurs(plan, day)) return;
        final date = scheduleDateKey(day);
        final done = {...(plan['completedDates'] as List? ?? [])};
        if (!done.remove(date)) done.add(date);
        plan['completedDates'] = done.toList();
        account['schedule'] = plans;
      });

  Future<void> deletePlan(String collection, String id) =>
      _updateAccount((account) {
        final items =
            (account[collection] as List?) ??
            _initialPlans(collection, activeEmail ?? demoEmail);
        account[collection] = items
            .where((item) => item is! Map || item['id'] != id)
            .toList();
      });
}

class AppStoreScope extends InheritedNotifier<AppStore> {
  const AppStoreScope({
    super.key,
    required AppStore store,
    required super.child,
  }) : super(notifier: store);
}

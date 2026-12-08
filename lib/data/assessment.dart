class StudyQuestion {
  const StudyQuestion({
    required this.id,
    required this.prompt,
    required this.options,
    required this.correctIndex,
    required this.explanation,
    required this.topic,
    required this.difficulty,
  });

  final String id;
  final String prompt;
  final List<String> options;
  final int correctIndex;
  final String explanation;
  final String topic;
  final int difficulty;

  String get correctAnswer => options[correctIndex];

  Map<String, dynamic> toJson() => {
    'id': id,
    'prompt': prompt,
    'options': options,
    'correctIndex': correctIndex,
    'explanation': explanation,
    'topic': topic,
    'difficulty': difficulty,
  };

  factory StudyQuestion.fromJson(Map<String, dynamic> json) => StudyQuestion(
    id: json['id'] as String,
    prompt: json['prompt'] as String,
    options: List<String>.from(json['options'] as List),
    correctIndex: json['correctIndex'] as int,
    explanation: json['explanation'] as String,
    topic: json['topic'] as String,
    difficulty: json['difficulty'] as int,
  );
}

enum AssessmentKind { practice, quiz, exam }

class AssessmentSession {
  AssessmentSession({
    required this.kind,
    required this.title,
    required this.subject,
    required List<StudyQuestion> questions,
    this.timeLimit,
    this.showFeedback = true,
    this.courseId,
    this.lessonId,
    DateTime? startedAt,
  }) : questions = List.unmodifiable(questions),
       startedAt = startedAt ?? DateTime.now() {
    if (questions.isEmpty) throw ArgumentError('A session needs questions.');
    if (questions.map((question) => question.id).toSet().length !=
        questions.length) {
      throw ArgumentError('Question IDs must be unique within a session.');
    }
  }

  final AssessmentKind kind;
  final String title;
  final String subject;
  final List<StudyQuestion> questions;
  final Duration? timeLimit;
  final bool showFeedback;
  final String? courseId;
  final String? lessonId;
  final DateTime startedAt;
  final Map<String, int> _answers = {};
  final Set<String> _flags = {};
  final Set<String> _checked = {};
  int _index = 0;
  AssessmentResult? _result;

  StudyQuestion get current => questions[_index];
  int get index => _index;
  bool get isLast => _index == questions.length - 1;
  bool get isFinished => _result != null;
  int get answeredCount => _answers.length;
  int get unansweredCount => questions.length - answeredCount;
  int? answerFor(StudyQuestion question) => _answers[question.id];
  bool isFlagged(StudyQuestion question) => _flags.contains(question.id);
  bool isChecked(StudyQuestion question) => _checked.contains(question.id);

  Duration? remainingAt(DateTime now) {
    final limit = timeLimit;
    if (limit == null) return null;
    final remaining = startedAt.add(limit).difference(now);
    if (remaining.isNegative) return Duration.zero;
    return remaining > limit ? limit : remaining;
  }

  bool expiredAt(DateTime now) => remainingAt(now) == Duration.zero;

  void moveTo(int index) {
    if (!isFinished && index >= 0 && index < questions.length) _index = index;
  }

  void select(int option, {DateTime? now}) {
    if (isFinished || expiredAt(now ?? DateTime.now()) || isChecked(current)) {
      return;
    }
    if (option >= 0 && option < current.options.length) {
      _answers[current.id] = option;
    }
  }

  void toggleFlag() {
    if (isFinished) return;
    if (!_flags.remove(current.id)) _flags.add(current.id);
  }

  bool checkCurrent() {
    if (isFinished || answerFor(current) == null) return false;
    _checked.add(current.id);
    return answerFor(current) == current.correctIndex;
  }

  AssessmentSession retry({List<StudyQuestion>? questions}) =>
      AssessmentSession(
        kind: kind,
        title: title,
        subject: subject,
        questions: questions ?? this.questions,
        timeLimit: timeLimit,
        showFeedback: showFeedback,
        courseId: courseId,
        lessonId: lessonId,
      );

  AssessmentResult finish({DateTime? now}) {
    final endedAt = now ?? DateTime.now();
    final elapsed = endedAt.difference(startedAt);
    final limit = timeLimit;
    return _result ??= AssessmentResult(
      kind: kind,
      title: title,
      subject: subject,
      questions: questions,
      answers: Map.unmodifiable(_answers),
      completedAt: endedAt,
      duration: elapsed.isNegative
          ? Duration.zero
          : limit != null && elapsed > limit
          ? limit
          : elapsed,
    );
  }
}

class AssessmentResult {
  const AssessmentResult({
    required this.kind,
    required this.title,
    required this.subject,
    required this.questions,
    required this.answers,
    required this.completedAt,
    required this.duration,
  });

  final AssessmentKind kind;
  final String title;
  final String subject;
  final List<StudyQuestion> questions;
  final Map<String, int> answers;
  final DateTime completedAt;
  final Duration duration;

  List<StudyQuestion> get incorrectQuestions => questions
      .where((question) => answers[question.id] != question.correctIndex)
      .toList(growable: false);
  int get correct => questions.length - incorrectQuestions.length;
  int get skipped => questions.length - answers.length;
  int get incorrect => answers.length - correct;
  double get score => 10 * correct / questions.length;
  int get percent => (100 * correct / questions.length).round();

  static AssessmentResult? fromRecord(Map<String, dynamic> record) {
    final questions = record['questions'];
    if (questions is! List || questions.isEmpty) return null;
    return AssessmentResult(
      kind: AssessmentKind.values.byName(record['kind'] as String),
      title: record['title'] as String,
      subject: record['subject'] as String,
      questions: questions
          .map(
            (value) =>
                StudyQuestion.fromJson(Map<String, dynamic>.from(value as Map)),
          )
          .toList(),
      answers: Map<String, int>.from(record['answers'] as Map),
      completedAt: DateTime.parse(record['date'] as String),
      duration: Duration(seconds: record['seconds'] as int),
    );
  }
}

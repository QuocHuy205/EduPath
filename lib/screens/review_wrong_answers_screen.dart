import 'package:flutter/material.dart';

import '../data/assessment.dart';
import '../data/question_bank.dart';
import 'assessment_review_screen.dart';

class ReviewWrongAnswersScreen extends StatelessWidget {
  const ReviewWrongAnswersScreen({super.key, this.result});

  final AssessmentResult? result;

  @override
  Widget build(BuildContext context) => AssessmentReviewScreen(
    result:
        result ??
        AssessmentSession(
          kind: AssessmentKind.practice,
          title: 'Luyện tập',
          subject: QuestionBank.computing,
          questions: QuestionBank.questionsFor(
            QuestionBank.computing,
          ).take(10).toList(),
        ).finish(),
    wrongOnly: true,
  );
}

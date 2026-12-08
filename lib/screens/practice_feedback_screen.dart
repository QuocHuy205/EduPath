import 'package:flutter/material.dart';

import 'practice_question_screen.dart';

class PracticeFeedbackScreen extends StatelessWidget {
  const PracticeFeedbackScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      const PracticeQuestionScreen(previewFeedback: true);
}

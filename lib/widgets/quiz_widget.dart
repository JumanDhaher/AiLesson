import 'package:flutter/material.dart';
import '../models/quiz_model.dart';
import '../theme/app_theme.dart';

class QuizWidget extends StatefulWidget {
  final List<QuizQuestion> questions;
  final VoidCallback onRestart;

  const QuizWidget({
    super.key,
    required this.questions,
    required this.onRestart,
  });

  @override
  State<QuizWidget> createState() => _QuizWidgetState();
}

class _QuizWidgetState extends State<QuizWidget> {
  @override
  Widget build(BuildContext context) {
    final answered = widget.questions.where((q) => q.answered).length;
    final correct = widget.questions.where((q) => q.isCorrect).length;
    final allDone = answered == widget.questions.length;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        // Header
        Text(
          '❓ كويز الدرس',
          style: const TextStyle(
              fontSize: 20, fontWeight: FontWeight.w800,
              color: AppColors.textPrimary),
        ),
        const SizedBox(height: 6),
        Text(
          '$answered من ${widget.questions.length} سؤال',
          style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
        ),
        const SizedBox(height: 16),

        // Score card
        if (allDone) ...[
          Container(
            padding: const EdgeInsets.all(20),
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: AppColors.s1,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: [
                Text(
                  '$correct/${widget.questions.length}',
                  style: const TextStyle(
                    fontSize: 48, fontWeight: FontWeight.w900,
                    color: AppColors.gold2,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  correct >= widget.questions.length * 0.8
                      ? 'ممتاز! 🌟'
                      : correct >= widget.questions.length * 0.6
                          ? 'جيد 👍'
                          : 'راجع الدرس 📖',
                  style: const TextStyle(
                      fontSize: 14, color: AppColors.textMuted),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      for (var q in widget.questions) q.userAnswer = -1;
                      setState(() {});
                    },
                    child: const Text('↺ إعادة الكويز'),
                  ),
                ),
              ],
            ),
          ),
        ],

        // Questions
        ...widget.questions.asMap().entries.map((e) {
          final q = e.value;
          return _QuestionCard(
            question: q,
            index: e.key,
            onAnswer: (oi) => setState(() => q.userAnswer = oi),
          );
        }),
      ],
    );
  }
}

class _QuestionCard extends StatelessWidget {
  final QuizQuestion question;
  final int index;
  final ValueChanged<int> onAnswer;

  const _QuestionCard({
    required this.question,
    required this.index,
    required this.onAnswer,
  });

  @override
  Widget build(BuildContext context) {
    final labels = ['أ', 'ب', 'ج', 'د'];
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.s1,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'سؤال ${index + 1}',
            style: const TextStyle(
              fontSize: 10, fontWeight: FontWeight.w700,
              color: AppColors.textMuted, letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            question.q,
            style: const TextStyle(
              fontSize: 14, fontWeight: FontWeight.w700,
              height: 1.7, color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 14),
          ...question.options.asMap().entries.map((e) {
            final oi = e.key;
            final isCorrect = oi == question.correct;
            final isSelected = oi == question.userAnswer;
            final answered = question.answered;

            Color borderColor = AppColors.border;
            Color bgColor = AppColors.s2;
            Color textColor = AppColors.textPrimary;

            if (answered) {
              if (isCorrect) {
                borderColor = AppColors.green;
                bgColor = AppColors.green.withValues(alpha: 0.1);
                textColor = AppColors.green;
              } else if (isSelected) {
                borderColor = AppColors.red;
                bgColor = AppColors.red.withValues(alpha: 0.1);
                textColor = AppColors.red;
              }
            }

            return GestureDetector(
              onTap: answered ? null : () => onAnswer(oi),
              child: Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 11),
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(11),
                  border: Border.all(color: borderColor, width: 1.5),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 26, height: 26,
                      decoration: BoxDecoration(
                        color: answered && isCorrect
                            ? AppColors.green
                            : answered && isSelected
                                ? AppColors.red
                                : AppColors.s3,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: borderColor),
                      ),
                      child: Center(
                        child: Text(
                          labels[oi],
                          style: TextStyle(
                            fontSize: 11, fontWeight: FontWeight.w900,
                            color: answered && (isCorrect || isSelected)
                                ? Colors.white
                                : AppColors.textMuted,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        e.value,
                        style: TextStyle(
                          fontSize: 13, color: textColor, height: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),

          // Explanation
          if (question.answered && question.explain.isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 13, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.accent.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(9),
                border: Border.all(
                    color: AppColors.accent.withValues(alpha: 0.2)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('💡 ', style: TextStyle(fontSize: 13)),
                  Expanded(
                    child: Text(
                      question.explain,
                      style: const TextStyle(
                        fontSize: 12, color: AppColors.accent2, height: 1.6,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

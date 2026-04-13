class QuizQuestion {
  final String q;
  final List<String> options;
  final int correct;
  final String explain;
  int userAnswer;

  QuizQuestion({
    required this.q,
    required this.options,
    required this.correct,
    required this.explain,
    this.userAnswer = -1,
  });

  factory QuizQuestion.fromJson(Map<String, dynamic> j) => QuizQuestion(
    q: j['q'] ?? '',
    options: List<String>.from(j['options'] ?? []),
    correct: j['correct'] ?? 0,
    explain: j['explain'] ?? '',
  );

  bool get answered => userAnswer != -1;
  bool get isCorrect => userAnswer == correct;
}

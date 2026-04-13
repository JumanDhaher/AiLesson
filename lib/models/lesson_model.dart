class LessonSlide {
  final int id;
  final String title;
  final String keypoint;
  final List<String> bullets;
  final String formula;
  final String narration;

  LessonSlide({
    required this.id,
    required this.title,
    required this.keypoint,
    required this.bullets,
    required this.formula,
    required this.narration,
  });

  factory LessonSlide.fromJson(Map<String, dynamic> j) => LessonSlide(
    id: j['id'] ?? 0,
    title: j['title'] ?? '',
    keypoint: j['keypoint'] ?? '',
    bullets: List<String>.from(j['bullets'] ?? []),
    formula: j['formula'] ?? '',
    narration: j['narration'] ?? '',
  );
}

class LessonData {
  final String title;
  final List<LessonSlide> slides;

  LessonData({required this.title, required this.slides});
}

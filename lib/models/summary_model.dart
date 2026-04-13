class SummaryData {
  final String overview;
  final List<String> highlights;
  final List<MindMapItem> mindmap;
  final String takeaway;

  SummaryData({
    required this.overview,
    required this.highlights,
    required this.mindmap,
    required this.takeaway,
  });

  factory SummaryData.fromJson(Map<String, dynamic> j) => SummaryData(
    overview: j['overview'] ?? '',
    highlights: List<String>.from(j['highlights'] ?? []),
    mindmap: (j['mindmap'] as List? ?? [])
        .map((e) => MindMapItem.fromJson(e))
        .toList(),
    takeaway: j['takeaway'] ?? '',
  );
}

class MindMapItem {
  final String icon;
  final String title;
  final String summary;

  MindMapItem({required this.icon, required this.title, required this.summary});

  factory MindMapItem.fromJson(Map<String, dynamic> j) => MindMapItem(
    icon: j['icon'] ?? '📌',
    title: j['title'] ?? '',
    summary: j['summary'] ?? '',
  );
}

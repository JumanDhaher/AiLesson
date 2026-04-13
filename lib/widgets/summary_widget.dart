import 'package:flutter/material.dart';
import '../models/summary_model.dart';
import '../theme/app_theme.dart';

class SummaryWidget extends StatelessWidget {
  final SummaryData data;
  const SummaryWidget({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        _SumCard(
          icon: '📖', title: 'نظرة عامة',
          child: Text(data.overview,
              style: const TextStyle(
                  fontSize: 13, height: 1.9, color: AppColors.textPrimary)),
        ),
        const SizedBox(height: 14),
        if (data.highlights.isNotEmpty)
          _SumCard(
            icon: '⭐', title: 'أبرز النقاط',
            child: Column(
              children: data.highlights.map((h) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 6, height: 6, margin: const EdgeInsets.only(top: 6, left: 9),
                      decoration: const BoxDecoration(
                        color: AppColors.gold, shape: BoxShape.circle),
                    ),
                    Expanded(
                      child: Text(h,
                          style: const TextStyle(
                              fontSize: 13, height: 1.7,
                              color: AppColors.textPrimary)),
                    ),
                  ],
                ),
              )).toList(),
            ),
          ),
        const SizedBox(height: 14),
        if (data.mindmap.isNotEmpty)
          _SumCard(
            icon: '🗺️', title: 'خريطة المحتوى',
            child: GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1.4,
              children: data.mindmap.map((m) => Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.s2,
                  borderRadius: BorderRadius.circular(11),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(m.icon, style: const TextStyle(fontSize: 18)),
                    const SizedBox(height: 6),
                    Text(m.title,
                        style: const TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w700,
                            color: AppColors.accent2)),
                    const SizedBox(height: 3),
                    Expanded(
                      child: Text(m.summary,
                          overflow: TextOverflow.ellipsis,
                          maxLines: 2,
                          style: const TextStyle(
                              fontSize: 11, color: AppColors.textMuted,
                              height: 1.5)),
                    ),
                  ],
                ),
              )).toList(),
            ),
          ),
        const SizedBox(height: 14),
        if (data.takeaway.isNotEmpty)
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.gold.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.gold.withValues(alpha: 0.3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  const Text('🎯', style: TextStyle(fontSize: 20)),
                  const SizedBox(width: 9),
                  const Text('أهم درس',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800,
                          color: AppColors.gold2)),
                ]),
                const SizedBox(height: 10),
                Text(data.takeaway,
                    style: const TextStyle(
                        fontSize: 14, fontWeight: FontWeight.w700,
                        color: AppColors.gold2, height: 1.7)),
              ],
            ),
          ),
      ],
    );
  }
}

class _SumCard extends StatelessWidget {
  final String icon, title;
  final Widget child;
  const _SumCard({required this.icon, required this.title, required this.child});

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: AppColors.s1,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: AppColors.border),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
          child: Row(children: [
            Text(icon, style: const TextStyle(fontSize: 20)),
            const SizedBox(width: 9),
            Text(title, style: const TextStyle(
                fontSize: 14, fontWeight: FontWeight.w800,
                color: AppColors.textPrimary)),
          ]),
        ),
        const Divider(color: AppColors.border, height: 18),
        Padding(padding: const EdgeInsets.fromLTRB(16, 0, 16, 16), child: child),
      ],
    ),
  );
}

import 'package:flutter/material.dart';
import '../models/lesson_model.dart';
import '../theme/app_theme.dart';

/// Lesson outline — table of contents sidebar
class OutlineWidget extends StatelessWidget {
  final LessonData lesson;
  final int currentSlide;
  final ValueChanged<int> onSlideSelected;

  const OutlineWidget({
    super.key,
    required this.lesson,
    required this.currentSlide,
    required this.onSlideSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.s1,
        border: Border(
          left: BorderSide(color: AppColors.border),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 12),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppColors.border)),
            ),
            child: Row(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: AppColors.accent.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.list_rounded,
                    color: AppColors.accent2,
                    size: 16,
                  ),
                ),
                const SizedBox(width: 10),
                const Text(
                  'فهرس الدرس',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),

          // Lesson title
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
            child: Text(
              lesson.title,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.gold2,
                height: 1.5,
              ),
            ),
          ),

          const Divider(color: AppColors.border, height: 1),
          const SizedBox(height: 6),

          // Slides list
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 10),
              itemCount: lesson.slides.length,
              itemBuilder: (ctx, i) {
                final slide = lesson.slides[i];
                final isActive = i == currentSlide;
                return _SlideItem(
                  slide: slide,
                  index: i,
                  isActive: isActive,
                  onTap: () => onSlideSelected(i),
                );
              },
            ),
          ),

          // Progress footer
          Container(
            padding: const EdgeInsets.all(14),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'التقدم',
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textMuted,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      '${currentSlide + 1} / ${lesson.slides.length}',
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.accent2,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: LinearProgressIndicator(
                    value: (currentSlide + 1) / lesson.slides.length,
                    backgroundColor: AppColors.s3,
                    valueColor: const AlwaysStoppedAnimation(AppColors.accent),
                    minHeight: 4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SlideItem extends StatelessWidget {
  final LessonSlide slide;
  final int index;
  final bool isActive;
  final VoidCallback onTap;

  const _SlideItem({
    required this.slide,
    required this.index,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        margin: const EdgeInsets.only(bottom: 4),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: isActive
              ? AppColors.accent.withValues(alpha: 0.12)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isActive
                ? AppColors.accent.withValues(alpha: 0.3)
                : Colors.transparent,
          ),
        ),
        child: Row(
          children: [
            // Slide number
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: isActive
                    ? AppColors.accent
                    : AppColors.s3,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Center(
                child: Text(
                  '${index + 1}',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    color: isActive ? Colors.white : AppColors.textMuted,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            // Slide title
            Expanded(
              child: Text(
                slide.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                  color: isActive ? AppColors.accent2 : AppColors.textMuted,
                  height: 1.4,
                ),
              ),
            ),
            if (isActive)
              const Icon(
                Icons.play_arrow_rounded,
                color: AppColors.accent,
                size: 14,
              ),
          ],
        ),
      ),
    );
  }
}

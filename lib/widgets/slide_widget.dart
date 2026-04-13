import 'package:flutter/material.dart';
import '../models/lesson_model.dart';
import '../theme/app_theme.dart';

class SlideWidget extends StatefulWidget {
  final LessonSlide slide;
  final int index;
  final int total;

  const SlideWidget({
    super.key,
    required this.slide,
    required this.index,
    required this.total,
  });

  @override
  State<SlideWidget> createState() => _SlideWidgetState();
}

class _SlideWidgetState extends State<SlideWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late List<Animation<double>> _bulletAnims;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 300 + widget.slide.bullets.length * 120),
    )..forward();

    final count = widget.slide.bullets.length;
    _bulletAnims = List.generate(count, (i) {
      final start = (i / count) * 0.5;
      final end = start + 0.5;
      return Tween<double>(begin: 0, end: 1).animate(
        CurvedAnimation(
          parent: _ctrl,
          curve: Interval(start.clamp(0, 1), end.clamp(0, 1),
              curve: Curves.easeOut),
        ),
      );
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Right accent bar
        Positioned(
          top: 0, right: 0, bottom: 0,
          child: Container(
            width: 4,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [AppColors.accent, AppColors.accent.withValues(alpha: 0)],
              ),
            ),
          ),
        ),
        SingleChildScrollView(
          padding: const EdgeInsets.all(32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Slide number badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                decoration: BoxDecoration(
                  color: AppColors.accent.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(99),
                  border: Border.all(color: AppColors.accent.withValues(alpha: 0.22)),
                ),
                child: Text(
                  '📌  ${widget.index + 1} / ${widget.total}',
                  style: const TextStyle(
                    color: AppColors.accent2,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(height: 18),

              // Title
              ShaderMask(
                shaderCallback: (b) => const LinearGradient(
                  colors: [AppColors.textPrimary, Color(0xA0F0EEF8)],
                ).createShader(b),
                child: Text(
                  widget.slide.title,
                  style: TextStyle(
                    fontSize: _titleSize(context),
                    fontWeight: FontWeight.w900,
                    height: 1.2,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Keypoint
              if (widget.slide.keypoint.isNotEmpty) ...[
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppColors.gold.withValues(alpha: 0.1),
                        AppColors.gold.withValues(alpha: 0.04),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(13),
                    border: Border.all(color: AppColors.gold.withValues(alpha: 0.25)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('💡', style: TextStyle(fontSize: 17)),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Text(
                          widget.slide.keypoint,
                          style: const TextStyle(
                            color: AppColors.gold2,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            height: 1.6,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // Bullets
              if (widget.slide.bullets.isNotEmpty)
                Column(
                  children: widget.slide.bullets.asMap().entries.map((e) {
                    final anim = e.key < _bulletAnims.length
                        ? _bulletAnims[e.key]
                        : const AlwaysStoppedAnimation(1.0);
                    return AnimatedBuilder(
                      animation: anim,
                      builder: (_, __) => Opacity(
                        opacity: anim.value,
                        child: Transform.translate(
                          offset: Offset((1 - anim.value) * 14, 0),
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 9),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 13, vertical: 11),
                            decoration: BoxDecoration(
                              color: AppColors.s2,
                              borderRadius: BorderRadius.circular(11),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 22, height: 22,
                                  decoration: BoxDecoration(
                                    color: AppColors.accent.withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(
                                        color: AppColors.accent.withValues(alpha: 0.3)),
                                  ),
                                  child: Center(
                                    child: Text(
                                      '${e.key + 1}',
                                      style: const TextStyle(
                                        color: AppColors.accent2,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 11),
                                Expanded(
                                  child: Text(
                                    e.value,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      height: 1.7,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),

              // Formula
              if (widget.slide.formula.isNotEmpty) ...[
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 13),
                  decoration: BoxDecoration(
                    color: AppColors.blue.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(13),
                    border: Border.all(color: AppColors.blue.withValues(alpha: 0.25)),
                  ),
                  child: Text(
                    widget.slide.formula,
                    textAlign: TextAlign.center,
                    textDirection: TextDirection.ltr,
                    style: const TextStyle(
                      fontFamily: 'Courier',
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.blue,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  double _titleSize(BuildContext ctx) {
    final w = MediaQuery.of(ctx).size.width;
    if (w > 1200) return 38;
    if (w > 800) return 30;
    return 22;
  }
}

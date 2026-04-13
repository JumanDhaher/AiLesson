import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class AudioWaveWidget extends StatefulWidget {
  final bool isPlaying;
  const AudioWaveWidget({super.key, required this.isPlaying});

  @override
  State<AudioWaveWidget> createState() => _AudioWaveWidgetState();
}

class _AudioWaveWidgetState extends State<AudioWaveWidget>
    with TickerProviderStateMixin {
  late List<AnimationController> _controllers;
  late List<Animation<double>> _anims;

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(5, (i) {
      final c = AnimationController(
        vsync: this,
        duration: Duration(milliseconds: 600 + i * 80),
      )..repeat(reverse: true);
      return c;
    });
    _anims = _controllers
        .map((c) => Tween<double>(begin: 0.2, end: 1.0).animate(
              CurvedAnimation(parent: c, curve: Curves.easeInOut),
            ))
        .toList();
    if (!widget.isPlaying) {
      for (var c in _controllers) c.stop();
    }
  }

  @override
  void didUpdateWidget(AudioWaveWidget old) {
    super.didUpdateWidget(old);
    if (widget.isPlaying != old.isPlaying) {
      if (widget.isPlaying) {
        for (var c in _controllers) c.repeat(reverse: true);
      } else {
        for (var c in _controllers) c.stop();
      }
    }
  }

  @override
  void dispose() {
    for (var c in _controllers) c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final heights = [4.0, 10.0, 6.0, 13.0, 5.0];
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: List.generate(5, (i) {
        return AnimatedBuilder(
          animation: _anims[i],
          builder: (_, __) => Container(
            width: 3,
            height: widget.isPlaying ? heights[i] * _anims[i].value : 3,
            margin: const EdgeInsets.symmetric(horizontal: 1.5),
            decoration: BoxDecoration(
              color: AppColors.accent,
              borderRadius: BorderRadius.circular(99),
            ),
          ),
        );
      }),
    );
  }
}

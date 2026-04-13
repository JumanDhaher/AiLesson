import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import '../models/lesson_model.dart';
import '../models/quiz_model.dart';
import '../models/summary_model.dart';
import '../services/gemini_service.dart';
import '../services/audio_service.dart';
import '../widgets/slide_widget.dart';
import '../widgets/quiz_widget.dart';
import '../widgets/summary_widget.dart';
import '../widgets/audio_wave.dart';
import '../theme/app_theme.dart';

enum LessonMode { slides, quiz, summary }

class LessonScreen extends StatefulWidget {
  final LessonData lesson;
  final Map<int, Uint8List> audioClips;
  final List<Uint8List> images;
  final GeminiService gemini;

  const LessonScreen({
    super.key,
    required this.lesson,
    required this.audioClips,
    required this.images,
    required this.gemini,
  });

  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> {
  LessonMode _mode = LessonMode.slides;
  int _cur = 0;
  bool _playing = false;
  final _audio = AudioService();
  Duration _elapsed = Duration.zero;

  List<QuizQuestion>? _quiz;
  bool _quizLoading = false;
  SummaryData? _summary;
  bool _sumLoading = false;

  @override
  void initState() {
    super.initState();
    _audio.playerStateStream.listen((state) {
      if (state.processingState == ProcessingState.completed && _playing) {
        _onDone();
      }
    });
    _audio.positionStream.listen((pos) {
      if (pos != null) setState(() => _elapsed = pos);
    });
  }

  @override
  void dispose() {
    _audio.dispose();
    super.dispose();
  }

  // ── AUDIO ──
  Future<void> _playSlide(int idx) async {
    final clip = widget.audioClips[idx];
    if (clip == null) {
      await Future.delayed(const Duration(seconds: 3));
      _onDone();
      return;
    }
    try {
      await _audio.playWav(clip);
    } catch (e) {
      _onDone();
    }
  }

  void _onDone() {
    if (!_playing) return;
    if (_cur < widget.lesson.slides.length - 1) {
      setState(() => _cur++);
      _playSlide(_cur);
    } else {
      setState(() => _playing = false);
    }
  }

  void _togglePlay() {
    if (_playing) {
      _audio.pause();
      setState(() => _playing = false);
    } else {
      setState(() => _playing = true);
      _playSlide(_cur);
    }
  }

  void _prev() {
    if (_cur <= 0) return;
    _audio.stop();
    setState(() => _cur--);
    if (_playing) _playSlide(_cur);
  }

  void _next() {
    if (_cur >= widget.lesson.slides.length - 1) return;
    _audio.stop();
    setState(() => _cur++);
    if (_playing) _playSlide(_cur);
  }

  void _jumpTo(int i) {
    _audio.stop();
    setState(() => _cur = i);
    if (_playing) _playSlide(i);
  }

  void _reset() {
    _audio.stop();
    setState(() { _cur = 0; _playing = false; _elapsed = Duration.zero; });
  }

  // ── QUIZ ──
  Future<void> _genQuiz() async {
    setState(() => _quizLoading = true);
    try {
      final q = await widget.gemini.buildQuiz(widget.images);
      setState(() => _quiz = q);
    } catch (e) {
      _snack(e.toString().replaceAll('Exception:', '').trim());
    } finally {
      setState(() => _quizLoading = false);
    }
  }

  // ── SUMMARY ──
  Future<void> _genSummary() async {
    setState(() => _sumLoading = true);
    try {
      final s = await widget.gemini.buildSummary(widget.images);
      setState(() => _summary = s);
    } catch (e) {
      _snack(e.toString().replaceAll('Exception:', '').trim());
    } finally {
      setState(() => _sumLoading = false);
    }
  }

  void _snack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: AppColors.red));
  }

  String get _timeStr {
    final m = _elapsed.inMinutes;
    final s = _elapsed.inSeconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  double get _progress => widget.lesson.slides.length > 1
      ? _cur / (widget.lesson.slides.length - 1)
      : 1.0;

  // ── BUILD ──
  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width > 700;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.bg,
        body: SafeArea(
          child: Column(children: [
            _TopBar(
              title: widget.lesson.title,
              badge: '${widget.lesson.slides.length} سلايد',
              mode: _mode,
              onModeChange: (m) {
                if (_playing && m != LessonMode.slides) {
                  _audio.pause();
                  setState(() => _playing = false);
                }
                setState(() => _mode = m);
              },
              onBack: () => Navigator.pop(context),
            ),
            Expanded(
              child: isWide
                  ? Row(children: [
                      _buildOutline(),
                      Expanded(child: _buildCenter()),
                    ])
                  : Column(children: [
                      Expanded(child: _buildCenter()),
                      if (_mode == LessonMode.slides) _MobileSlider(
                        count: widget.lesson.slides.length,
                        cur: _cur,
                        onTap: _jumpTo,
                      ),
                    ]),
            ),
          ]),
        ),
      ),
    );
  }

  // ── OUTLINE ──
  Widget _buildOutline() => Container(
    width: 220,
    color: AppColors.s1,
    child: Column(children: [
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        alignment: Alignment.centerRight,
        decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: AppColors.border))),
        child: const Text('المحتوى',
            style: TextStyle(fontSize: 9, fontWeight: FontWeight.w700,
                color: AppColors.textMuted, letterSpacing: 2.5)),
      ),
      Expanded(
        child: ListView.builder(
          padding: const EdgeInsets.all(8),
          itemCount: widget.lesson.slides.length,
          itemBuilder: (_, i) => _OutlineItem(
            title: widget.lesson.slides[i].title,
            index: i,
            cur: _cur,
            onTap: () => _jumpTo(i),
          ),
        ),
      ),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: AppColors.border))),
        child: Row(children: [
          Text(_playing ? 'يشرح ${_cur + 1}' : 'جاهز',
              style: const TextStyle(fontSize: 10, color: AppColors.textMuted)),
          const Spacer(),
          AudioWaveWidget(isPlaying: _playing),
        ]),
      ),
    ]),
  );

  // ── CENTER ──
  Widget _buildCenter() {
    switch (_mode) {
      case LessonMode.slides: return _buildSlides();
      case LessonMode.quiz:   return _buildQuiz();
      case LessonMode.summary: return _buildSummary();
    }
  }

  Widget _buildSlides() => Column(children: [
    Expanded(
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 450),
        transitionBuilder: (child, anim) => FadeTransition(
          opacity: anim,
          child: SlideTransition(
            position: Tween(begin: const Offset(0, 0.04), end: Offset.zero)
                .animate(CurvedAnimation(parent: anim, curve: Curves.easeOut)),
            child: child,
          ),
        ),
        child: SlideWidget(
          key: ValueKey(_cur),
          slide: widget.lesson.slides[_cur],
          index: _cur,
          total: widget.lesson.slides.length,
        ),
      ),
    ),
    LinearProgressIndicator(
      value: _progress,
      backgroundColor: AppColors.dim,
      color: AppColors.accent,
      minHeight: 3,
    ),
    _ControlBar(
      playing: _playing,
      canPrev: _cur > 0,
      canNext: _cur < widget.lesson.slides.length - 1,
      timeStr: _timeStr,
      progress: _progress,
      onPlay: _togglePlay,
      onPrev: _prev,
      onNext: _next,
      onReset: _reset,
    ),
  ]);

  Widget _buildQuiz() {
    if (_quizLoading) return _loadingView('⏳', 'Gemini يبني الكويز...');
    if (_quiz == null) return _emptyMode(
      icon: '❓', title: 'كويز الدرس',
      sub: 'اضغط لتوليد أسئلة من محتوى ملفك',
      btnLabel: '❓  توليد الكويز',
      btnColor: AppColors.accent,
      btnTextColor: Colors.white,
      onTap: _genQuiz,
    );
    return QuizWidget(
      questions: _quiz!,
      onRestart: () => setState(() {
        for (var q in _quiz!) q.userAnswer = -1;
      }),
    );
  }

  Widget _buildSummary() {
    if (_sumLoading) return _loadingView('⏳', 'Gemini يبني الملخص...');
    if (_summary == null) return _emptyMode(
      icon: '📋', title: 'ملخص الدرس',
      sub: 'اضغط لتوليد ملخص ذكي من محتوى ملفك',
      btnLabel: '📋  توليد الملخص',
      btnColor: AppColors.gold,
      btnTextColor: const Color(0xFF1A0800),
      onTap: _genSummary,
    );
    return SummaryWidget(data: _summary!);
  }

  Widget _loadingView(String ic, String msg) => Center(
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      Text(ic, style: const TextStyle(fontSize: 48)),
      const SizedBox(height: 14),
      Text(msg, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700,
          color: AppColors.textPrimary)),
      const SizedBox(height: 14),
      const SizedBox(width: 160, child: LinearProgressIndicator(
          backgroundColor: AppColors.dim, color: AppColors.accent)),
    ]),
  );

  Widget _emptyMode({
    required String icon, required String title, required String sub,
    required String btnLabel, required Color btnColor,
    required Color btnTextColor, required VoidCallback onTap,
  }) => Center(
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      Text(icon, style: const TextStyle(fontSize: 56)),
      const SizedBox(height: 16),
      Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800,
          color: AppColors.textPrimary)),
      const SizedBox(height: 8),
      Text(sub, style: const TextStyle(fontSize: 13, color: AppColors.textMuted),
          textAlign: TextAlign.center),
      const SizedBox(height: 20),
      ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
            backgroundColor: btnColor, foregroundColor: btnTextColor),
        child: Text(btnLabel),
      ),
    ]),
  );
}

// ══ SUB-WIDGETS ══

class _TopBar extends StatelessWidget {
  final String title, badge;
  final LessonMode mode;
  final ValueChanged<LessonMode> onModeChange;
  final VoidCallback onBack;

  const _TopBar({required this.title, required this.badge,
    required this.mode, required this.onModeChange, required this.onBack});

  @override
  Widget build(BuildContext context) => Container(
    height: 52, color: AppColors.s1,
    child: Row(children: [
      const SizedBox(width: 4),
      IconButton(
        icon: const Icon(Icons.arrow_back_ios, size: 16, color: AppColors.textMuted),
        onPressed: onBack,
      ),
      Flexible(child: Text(title,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700,
              color: AppColors.textPrimary),
          overflow: TextOverflow.ellipsis)),
      const SizedBox(width: 8),
      _Badge(badge),
      const Spacer(),
      _ModeTabs(mode: mode, onChange: onModeChange),
      const SizedBox(width: 12),
    ]),
  );
}

class _Badge extends StatelessWidget {
  final String text;
  const _Badge(this.text);
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
    decoration: BoxDecoration(
      color: AppColors.accent.withValues(alpha: 0.15),
      borderRadius: BorderRadius.circular(99),
      border: Border.all(color: AppColors.accent.withValues(alpha: 0.3)),
    ),
    child: Text(text, style: const TextStyle(fontSize: 10,
        color: AppColors.accent2, fontWeight: FontWeight.w700)),
  );
}

class _ModeTabs extends StatelessWidget {
  final LessonMode mode;
  final ValueChanged<LessonMode> onChange;
  const _ModeTabs({required this.mode, required this.onChange});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(3),
    decoration: BoxDecoration(color: AppColors.s2,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border)),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      _tab('📊', LessonMode.slides),
      _tab('❓', LessonMode.quiz),
      _tab('📋', LessonMode.summary),
    ]),
  );

  Widget _tab(String ic, LessonMode m) => GestureDetector(
    onTap: () => onChange(m),
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: mode == m ? AppColors.accent : Colors.transparent,
        borderRadius: BorderRadius.circular(7),
      ),
      child: Text(ic, style: const TextStyle(fontSize: 14)),
    ),
  );
}

class _OutlineItem extends StatelessWidget {
  final String title;
  final int index, cur;
  final VoidCallback onTap;
  const _OutlineItem({required this.title, required this.index,
    required this.cur, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final active = index == cur;
    final done = index < cur;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 3),
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 8),
        decoration: BoxDecoration(
          color: active ? AppColors.accent.withValues(alpha: 0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
          border: Border.all(
              color: active ? AppColors.accent.withValues(alpha: 0.2) : Colors.transparent),
        ),
        child: Row(children: [
          Container(
            width: 20, height: 20,
            decoration: BoxDecoration(
              color: done ? AppColors.green : active ? AppColors.accent : AppColors.dim,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Center(child: Text(done ? '✓' : '${index + 1}',
                style: TextStyle(fontSize: 9, fontWeight: FontWeight.w900,
                    color: (done || active) ? Colors.white : AppColors.textMuted))),
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(title,
              style: TextStyle(fontSize: 11,
                  color: active ? AppColors.accent2 : AppColors.textMuted,
                  fontWeight: active ? FontWeight.w700 : FontWeight.normal),
              maxLines: 2, overflow: TextOverflow.ellipsis)),
        ]),
      ),
    );
  }
}

class _MobileSlider extends StatelessWidget {
  final int count, cur;
  final ValueChanged<int> onTap;
  const _MobileSlider({required this.count, required this.cur, required this.onTap});

  @override
  Widget build(BuildContext context) => Container(
    height: 52, color: AppColors.s1,
    child: ListView.builder(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      itemCount: count,
      itemBuilder: (_, i) => GestureDetector(
        onTap: () => onTap(i),
        child: Container(
          margin: const EdgeInsets.only(left: 6),
          width: 36, height: 36,
          decoration: BoxDecoration(
            color: i == cur ? AppColors.accent
                : i < cur ? AppColors.green.withValues(alpha: 0.3) : AppColors.s2,
            borderRadius: BorderRadius.circular(9),
          ),
          child: Center(child: Text(i < cur ? '✓' : '${i + 1}',
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900,
                  color: i <= cur ? Colors.white : AppColors.textMuted))),
        ),
      ),
    ),
  );
}

class _ControlBar extends StatelessWidget {
  final bool playing, canPrev, canNext;
  final String timeStr;
  final double progress;
  final VoidCallback onPlay, onPrev, onNext, onReset;

  const _ControlBar({
    required this.playing, required this.canPrev, required this.canNext,
    required this.timeStr, required this.progress,
    required this.onPlay, required this.onPrev, required this.onNext, required this.onReset,
  });

  @override
  Widget build(BuildContext context) => Container(
    height: 52, color: AppColors.s1,
    padding: const EdgeInsets.symmetric(horizontal: 12),
    child: Row(children: [
      _Btn(label: playing ? '⏸' : '▶', primary: true, onTap: onPlay),
      const SizedBox(width: 6),
      _Btn(label: '‹', onTap: canPrev ? onPrev : null),
      const SizedBox(width: 6),
      _Btn(label: '›', onTap: canNext ? onNext : null),
      Expanded(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: LinearProgressIndicator(
            value: progress, backgroundColor: AppColors.dim,
            color: AppColors.gold, minHeight: 4,
          ),
        ),
      ),
      Text(timeStr,
          style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
      const SizedBox(width: 8),
      _Btn(label: '↺', onTap: onReset),
    ]),
  );
}

class _Btn extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final bool primary;
  const _Btn({required this.label, this.onTap, this.primary = false});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      decoration: BoxDecoration(
        gradient: primary ? const LinearGradient(
            colors: [AppColors.accent, Color(0xFF4A40CC)]) : null,
        color: primary ? null : AppColors.s2,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: primary ? Colors.transparent : AppColors.border),
      ),
      child: Text(label, style: TextStyle(
          fontSize: 12, fontWeight: FontWeight.w800,
          color: onTap == null ? AppColors.textMuted.withValues(alpha: 0.3)
              : primary ? Colors.white : AppColors.textMuted)),
    ),
  );
}

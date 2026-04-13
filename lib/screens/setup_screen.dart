import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/pdf_service.dart';
import '../services/gemini_service.dart';
import '../theme/app_theme.dart';
import 'lesson_screen.dart';

class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key});
  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  final _keyCtrl = TextEditingController();
  String? _fileName;
  Uint8List? _pdfBytes;
  bool _loading = false;
  String _loadingMsg = '';
  double _progress = 0;
  String? _error;
  bool _obscureKey = true;

  final _pdfSvc = PdfService();

  @override
  void initState() {
    super.initState();
    _loadSavedKey();
  }

  @override
  void dispose() {
    _keyCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadSavedKey() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('gemini_key') ?? '';
    if (saved.isNotEmpty) setState(() => _keyCtrl.text = saved);
  }

  Future<void> _saveKey() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('gemini_key', _keyCtrl.text.trim());
  }

  Future<void> _pickFile() async {
    final result = await _pdfSvc.pickPdf();
    if (result == null) return;
    setState(() {
      _pdfBytes = result.bytes;
      _fileName = result.name;
      _error = null;
    });
  }

  bool get _canStart =>
      _pdfBytes != null && _keyCtrl.text.trim().length > 10;

  void _setLov(String msg, double pct) =>
      setState(() { _loadingMsg = msg; _progress = pct; });

  Future<void> _start() async {
    await _saveKey();
    setState(() { _loading = true; _error = null; });
    _setLov('تحويل PDF لصور...', 0.05);

    try {
      // Step 1: PDF → images
      _setLov('قراءة صفحات الملف...', 0.10);
      final images = await _pdfSvc.pdfToImages(_pdfBytes!);
      if (images.isEmpty) throw Exception('فشل تحويل PDF — تأكد إن الملف سليم');

      final gemini = GeminiService(_keyCtrl.text.trim());

      // Step 2: Build lesson (Gemini Vision reads images)
      _setLov('Gemini يقرأ ويبني السلايدات...', 0.30);
      final lesson = await gemini.buildLesson(images);
      if (lesson.slides.isEmpty) throw Exception('لم يرجع Gemini محتوى');

      // Step 3: TTS for each slide
      final audioClips = <int, Uint8List>{};
      for (var i = 0; i < lesson.slides.length; i++) {
        _setLov(
          'صوت سلايد ${i + 1} من ${lesson.slides.length}...',
          0.55 + (i / lesson.slides.length) * 0.40,
        );
        final wav = await gemini.textToSpeech(lesson.slides[i].narration);
        if (wav != null) audioClips[i] = wav;
        // small delay to avoid rate limiting
        await Future.delayed(const Duration(milliseconds: 200));
      }

      _setLov('جاهز!', 1.0);
      await Future.delayed(const Duration(milliseconds: 400));

      if (!mounted) return;
      Navigator.of(context).pushReplacement(MaterialPageRoute(
        builder: (_) => LessonScreen(
          lesson: lesson,
          audioClips: audioClips,
          images: images,
          gemini: gemini,
        ),
      ));
    } catch (e) {
      setState(() {
        _error = e.toString().replaceAll('Exception: ', '');
      });
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Stack(
        children: [
          _Background(),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 500),
                  child: Column(
                    children: [
                      _buildBrand(),
                      const SizedBox(height: 28),
                      _buildCard(),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (_loading) _buildLoadingOverlay(),
        ],
      ),
    );
  }

  Widget _buildBrand() => Column(
    children: [
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.s1,
          borderRadius: BorderRadius.circular(99),
          border: Border.all(color: AppColors.accent.withValues(alpha: 0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 7, height: 7,
              decoration: const BoxDecoration(
                  color: AppColors.green, shape: BoxShape.circle),
            ),
            const SizedBox(width: 7),
            const Text('AI LESSON · درس ذكي',
                style: TextStyle(fontSize: 11, color: AppColors.textMuted,
                    fontWeight: FontWeight.w600, letterSpacing: 1.5)),
          ],
        ),
      ),
      const SizedBox(height: 20),
      RichText(
        textAlign: TextAlign.center,
        textDirection: TextDirection.rtl,
        text: const TextSpan(
          style: TextStyle(fontFamily: 'Tajawal', fontSize: 32,
              fontWeight: FontWeight.w900, height: 1.2),
          children: [
            TextSpan(text: 'ارفع ', style: TextStyle(color: AppColors.textPrimary)),
            TextSpan(text: 'ملفك\n', style: TextStyle(color: AppColors.gold2)),
            TextSpan(text: 'احصل على ', style: TextStyle(color: AppColors.textPrimary)),
            TextSpan(text: 'درس كامل', style: TextStyle(color: AppColors.accent2)),
          ],
        ),
      ),
      const SizedBox(height: 10),
      const Text('شرح + كويز + ملخص — كل شيء من ملف واحد',
          style: TextStyle(fontSize: 13, color: AppColors.textMuted),
          textAlign: TextAlign.center),
    ],
  );

  Widget _buildCard() => Container(
    padding: const EdgeInsets.all(22),
    decoration: BoxDecoration(
      color: AppColors.s1,
      borderRadius: BorderRadius.circular(22),
      border: Border.all(color: AppColors.border),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // File
        const _Label('الملف'),
        const SizedBox(height: 7),
        GestureDetector(
          onTap: _pickFile,
          child: _pdfBytes != null ? _fileChip() : _dropZone(),
        ),
        const SizedBox(height: 14),

        // API Key
        const _Label('🔑  Gemini API Key'),
        const SizedBox(height: 7),
        TextField(
          controller: _keyCtrl,
          obscureText: _obscureKey,
          textDirection: TextDirection.ltr,
          style: const TextStyle(fontSize: 12, color: AppColors.textPrimary),
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            hintText: 'AIzaSy...',
            hintStyle: const TextStyle(color: AppColors.dim, fontSize: 12),
            suffixIcon: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: Icon(
                    _obscureKey ? Icons.visibility_off : Icons.visibility,
                    size: 16, color: AppColors.textMuted,
                  ),
                  onPressed: () => setState(() => _obscureKey = !_obscureKey),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 6),
        GestureDetector(
          onTap: () {/* open URL */},
          child: const Text(
            'احصل على مفتاح مجاني من aistudio.google.com ←',
            style: TextStyle(fontSize: 11, color: AppColors.accent2,
                decoration: TextDecoration.underline,
                decorationColor: AppColors.accent2),
          ),
        ),
        const SizedBox(height: 14),

        // Note
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
          decoration: BoxDecoration(
            color: AppColors.green.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.green.withValues(alpha: 0.2)),
          ),
          child: const Text(
            '🎓 شرح بصوت عربي حقيقي\n'
            '❓ كويز تفاعلي مع شرح الإجابات\n'
            '📋 ملخص ذكي مع خريطة المحتوى\n'
            '✅ Gemini Vision يقرأ العربي المكسور',
            style: TextStyle(fontSize: 11, color: AppColors.green, height: 2.0),
          ),
        ),

        if (_error != null) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.red.withValues(alpha: 0.07),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.red.withValues(alpha: 0.25)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('❌ ', style: TextStyle(fontSize: 13)),
                Expanded(
                  child: Text(_error!,
                      style: const TextStyle(
                          fontSize: 12, color: AppColors.red, height: 1.7)),
                ),
              ],
            ),
          ),
        ],

        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _canStart ? _start : null,
            child: const Text('🚀  ابدأ الدرس'),
          ),
        ),
      ],
    ),
  );

  Widget _dropZone() => Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(vertical: 26, horizontal: 16),
    decoration: BoxDecoration(
      border: Border.all(
          color: AppColors.accent.withValues(alpha: 0.2),
          width: 2),
      borderRadius: BorderRadius.circular(14),
      color: AppColors.accent.withValues(alpha: 0.02),
    ),
    child: const Column(children: [
      Text('📄', style: TextStyle(fontSize: 30)),
      SizedBox(height: 8),
      Text('اختر ملف PDF',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700,
              color: AppColors.textPrimary)),
      SizedBox(height: 3),
      Text('كتاب · درس · مذكرة',
          style: TextStyle(fontSize: 11, color: AppColors.textMuted)),
    ]),
  );

  Widget _fileChip() => Container(
    padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
    decoration: BoxDecoration(
      color: AppColors.s2,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: AppColors.green.withValues(alpha: 0.3)),
    ),
    child: Row(children: [
      const Text('📄', style: TextStyle(fontSize: 19)),
      const SizedBox(width: 10),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(_fileName ?? '',
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary),
                overflow: TextOverflow.ellipsis),
            Text(
              '${(_pdfBytes!.length / 1024).toStringAsFixed(0)} KB',
              style: const TextStyle(fontSize: 10, color: AppColors.textMuted),
            ),
          ],
        ),
      ),
      GestureDetector(
        onTap: () => setState(() { _pdfBytes = null; _fileName = null; }),
        child: const Icon(Icons.close, size: 16, color: AppColors.red),
      ),
    ]),
  );

  Widget _buildLoadingOverlay() => Container(
    color: AppColors.bg.withValues(alpha: 0.96),
    child: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('📚', style: TextStyle(fontSize: 56)),
          const SizedBox(height: 18),
          Text(_loadingMsg,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800,
                  color: AppColors.gold2),
              textAlign: TextAlign.center),
          const SizedBox(height: 8),
          const Text('يرجى الانتظار',
              style: TextStyle(fontSize: 12, color: AppColors.textMuted)),
          const SizedBox(height: 20),
          SizedBox(
            width: 220,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: LinearProgressIndicator(
                value: _progress,
                backgroundColor: AppColors.dim,
                color: AppColors.accent,
                minHeight: 5,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _Label extends StatelessWidget {
  final String text;
  const _Label(this.text);
  @override
  Widget build(BuildContext context) => Text(text,
      style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700,
          color: AppColors.textMuted, letterSpacing: 2.5));
}

class _Background extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Stack(children: [
    Container(color: AppColors.bg),
    Positioned(top: -200, right: -200,
      child: Container(width: 600, height: 600,
        decoration: BoxDecoration(shape: BoxShape.circle,
            color: AppColors.accent.withValues(alpha: 0.07)))),
    Positioned(bottom: -100, left: -100,
      child: Container(width: 400, height: 400,
        decoration: BoxDecoration(shape: BoxShape.circle,
            color: AppColors.green.withValues(alpha: 0.05)))),
  ]);
}

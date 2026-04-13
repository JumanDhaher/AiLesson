import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import '../models/lesson_model.dart';
import '../models/quiz_model.dart';
import '../models/summary_model.dart';

class GeminiService {
  final String apiKey;
  static const _baseUrl =
      'https://generativelanguage.googleapis.com/v1beta/models';

  GeminiService(this.apiKey);

  // ── shared call ──
  Future<String> _call(String model, List<Map> parts,
      {int maxTokens = 3000, double temp = 0.4}) async {
    final url = Uri.parse('$_baseUrl/$model:generateContent?key=$apiKey');
    final res = await http.post(url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'contents': [
            {'parts': parts}
          ],
          'generationConfig': {
            'temperature': temp,
            'maxOutputTokens': maxTokens,
          }
        }));
    final d = jsonDecode(res.body);
    if (d['error'] != null) throw Exception(d['error']['message']);
    return d['candidates'][0]['content']['parts'][0]['text'] ?? '';
  }

  // ── parse JSON from raw text ──
  Map<String, dynamic> _parseJson(String raw) {
    final cleaned = raw
        .replaceAll('```json', '')
        .replaceAll('```', '')
        .trim();
    final s = cleaned.indexOf('{');
    final e = cleaned.lastIndexOf('}');
    if (s == -1 || e == -1) throw Exception('لم يرجع JSON صحيح');
    return jsonDecode(cleaned.substring(s, e + 1));
  }

  // ── image parts ──
  List<Map> _imgParts(List<Uint8List> images) => images
      .map((img) => {
            'inlineData': {
              'mimeType': 'image/jpeg',
              'data': base64Encode(img),
            }
          })
      .toList();

  // ── Build Lesson ──
  Future<LessonData> buildLesson(List<Uint8List> images) async {
    final parts = _imgParts(images);
    parts.add({
      'text':
          'أنت معلم AI احترافي. اقرأ هذه الصفحات وحوّلها لدرس.\nJSON فقط بدون markdown:\n{"title":"عنوان","slides":[{"id":1,"title":"عنوان السلايد","keypoint":"الفكرة الرئيسية","bullets":["نقطة","نقطة","نقطة"],"formula":"معادلة أو فارغ","narration":"شرح المعلم بالعربية الفصحى — جملتان أو ثلاث"}]}\n5-7 سلايدات. احترافي وواضح.'
    });
    final raw = await _call('gemini-2.5-flash', parts, maxTokens: 3000);
    final p = _parseJson(raw);
    return LessonData(
      title: p['title'] ?? '',
      slides: (p['slides'] as List)
          .map((s) => LessonSlide.fromJson(s))
          .toList(),
    );
  }

  // ── Build Quiz ──
  Future<List<QuizQuestion>> buildQuiz(List<Uint8List> images) async {
    final parts = _imgParts(images);
    parts.add({
      'text':
          'أنت معلم. اصنع كويز من هذا المحتوى.\nJSON فقط بدون markdown:\n{"questions":[{"q":"السؤال","options":["أ","ب","ج","د"],"correct":0,"explain":"شرح الإجابة"}]}\n8 أسئلة متنوعة. اختيار من متعدد.'
    });
    final raw = await _call('gemini-2.5-flash', parts, maxTokens: 2000);
    final p = _parseJson(raw);
    return (p['questions'] as List)
        .map((q) => QuizQuestion.fromJson(q))
        .toList();
  }

  // ── Build Summary ──
  Future<SummaryData> buildSummary(List<Uint8List> images) async {
    final parts = _imgParts(images);
    parts.add({
      'text':
          'أنت معلم. اصنع ملخصاً ذكياً احترافياً.\nJSON فقط بدون markdown:\n{"overview":"نظرة عامة","highlights":["نقطة","نقطة","نقطة","نقطة","نقطة"],"mindmap":[{"icon":"📌","title":"موضوع","summary":"وصف"}],"takeaway":"أهم درس"}'
    });
    final raw = await _call('gemini-2.5-flash', parts, maxTokens: 2000);
    final p = _parseJson(raw);
    return SummaryData.fromJson(p);
  }

  // ── TTS: returns WAV bytes ──
  Future<Uint8List?> textToSpeech(String text) async {
    final url = Uri.parse(
        '$_baseUrl/gemini-2.5-flash-preview-tts:generateContent?key=$apiKey');
    final res = await http.post(url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'contents': [
            {
              'parts': [
                {'text': text}
              ]
            }
          ],
          'generationConfig': {
            'responseModalities': ['AUDIO'],
            'speechConfig': {
              'voiceConfig': {
                'prebuiltVoiceConfig': {'voiceName': 'Charon'}
              }
            }
          }
        }));
    final d = jsonDecode(res.body);
    if (d['error'] != null) return null;
    try {
      final b64 =
          d['candidates'][0]['content']['parts'][0]['inlineData']['data'];
      final pcm = base64Decode(b64);
      return _pcmToWav(pcm);
    } catch (_) {
      return null;
    }
  }

  // ── PCM → WAV ──
  Uint8List _pcmToWav(Uint8List pcm) {
    const sr = 24000;
    final dataLen = pcm.length;
    final buf = ByteData(44 + dataLen);
    void ws(int off, String s) {
      for (var i = 0; i < s.length; i++) {
        buf.setUint8(off + i, s.codeUnitAt(i));
      }
    }
    ws(0, 'RIFF');
    buf.setUint32(4, 36 + dataLen, Endian.little);
    ws(8, 'WAVE');
    ws(12, 'fmt ');
    buf.setUint32(16, 16, Endian.little);
    buf.setUint16(20, 1, Endian.little);
    buf.setUint16(22, 1, Endian.little);
    buf.setUint32(24, sr, Endian.little);
    buf.setUint32(28, sr * 2, Endian.little);
    buf.setUint16(32, 2, Endian.little);
    buf.setUint16(34, 16, Endian.little);
    ws(36, 'data');
    buf.setUint32(40, dataLen, Endian.little);
    for (var i = 0; i < dataLen; i++) {
      buf.setUint8(44 + i, pcm[i]);
    }
    return buf.buffer.asUint8List();
  }
}

# 🎓 درس الذكاء — AI Lesson App

> مدرس AI يحوّل أي PDF لدرس تفاعلي: سلايدات + كويز + ملخص + صوت عربي

---

## ✨ المميزات

| الميزة | التفاصيل |
|--------|----------|
| 📊 **سلايدات ذكية** | يقرأ الـ PDF ويحوّله لـ 5-7 سلايدات مع نقاط رئيسية ومعادلات |
| 🔊 **صوت عربي** | شرح صوتي بالعربية الفصحى عبر Gemini TTS |
| ❓ **كويز تفاعلي** | 8 أسئلة اختيار متعدد مع شرح فوري للإجابة |
| 📋 **ملخص ذكي** | نظرة عامة + نقاط بارزة + خريطة مفاهيم |
| 📑 **فهرس الدرس** | شريط جانبي للتنقل بين السلايدات |
| 🌐 **متعدد المنصات** | Android • iOS • Web • Windows • macOS • Linux |

---

## 🚀 البدء السريع

### 1. احصل على Gemini API Key مجاناً
اذهب لـ [aistudio.google.com](https://aistudio.google.com) → **Get API key** → انسخ المفتاح

### 2. ثبّت Flutter
```bash
# تأكد من الإصدار
flutter --version  # يجب أن يكون 3.16+
```

### 3. نزّل الاعتماديات
```bash
cd ai_lesson
flutter pub get
```

### 4. شغّل التطبيق

**على المتصفح (Web):**
```bash
flutter run -d chrome
```

**على Android:**
```bash
flutter run -d android
```

**على iOS:**
```bash
flutter run -d ios
```

**على Windows:**
```bash
flutter run -d windows
```

**على macOS:**
```bash
flutter run -d macos
```

---

## 📦 بناء للإنتاج

### Android APK
```bash
flutter build apk --release
# الملف في: build/app/outputs/flutter-apk/app-release.apk
```

### Android App Bundle (للـ Play Store)
```bash
flutter build appbundle --release
```

### Web
```bash
flutter build web --release
# الملفات في: build/web/
```

### iOS (يحتاج macOS)
```bash
flutter build ios --release
```

### Windows
```bash
flutter build windows --release
```

---

## 🔧 إعداد المنصات

### Android
الإعداد موجود مسبقاً في `android/app/src/main/AndroidManifest.xml`
- صلاحيات الإنترنت ✅
- قراءة الملفات ✅
- targetSdk: 34 ✅

### iOS
الإعداد في `ios/Runner/Info.plist`
- صلاحيات المكتبة ✅
- iOS 14+ ✅

### Web
الإعداد في `web/index.html`
- pdfjs مضمّن ✅ (لقراءة PDF في المتصفح)
- Tajawal font ✅
- PWA manifest ✅

### macOS (إضافي)
في `macos/Runner/DebugProfile.entitlements` و `Release.entitlements`:
```xml
<key>com.apple.security.network.client</key>
<true/>
```

---

## 🏗️ هيكل المشروع

```
ai_lesson/
├── lib/
│   ├── main.dart              ← نقطة الدخول
│   ├── app.dart               ← MaterialApp + Google Fonts
│   ├── models/
│   │   ├── lesson_model.dart  ← بيانات الدرس والسلايدات
│   │   ├── quiz_model.dart    ← أسئلة الكويز
│   │   └── summary_model.dart ← بيانات الملخص
│   ├── services/
│   │   ├── gemini_service.dart ← استدعاء Gemini AI
│   │   ├── pdf_service.dart    ← قراءة PDF وتحويله لصور
│   │   └── audio_service.dart  ← تشغيل الصوت
│   ├── screens/
│   │   ├── setup_screen.dart   ← رفع PDF + إدخال API Key
│   │   └── lesson_screen.dart  ← الشاشة الرئيسية للدرس
│   ├── widgets/
│   │   ├── slide_widget.dart   ← عرض السلايد مع أنيميشن
│   │   ├── quiz_widget.dart    ← الكويز التفاعلي
│   │   ├── summary_widget.dart ← الملخص وخريطة المفاهيم
│   │   ├── outline_widget.dart ← الفهرس الجانبي
│   │   └── audio_wave.dart     ← موجة الصوت المتحركة
│   └── theme/
│       └── app_theme.dart      ← الألوان والـ theme
├── web/
│   ├── index.html             ← Flutter Web entry (pdfjs مضمّن)
│   └── manifest.json          ← PWA manifest
├── android/
│   ├── app/src/main/
│   │   ├── AndroidManifest.xml
│   │   └── kotlin/.../MainActivity.kt
│   ├── build.gradle
│   └── settings.gradle
├── ios/
│   └── Runner/Info.plist
└── pubspec.yaml
```

---

## 📦 المكتبات المستخدمة

| المكتبة | الغرض |
|---------|--------|
| `pdfx` | تحويل PDF لصور (Web + Mobile) |
| `file_picker` | اختيار ملف PDF |
| `http` | استدعاء Gemini API |
| `just_audio` | تشغيل الصوت |
| `shared_preferences` | حفظ API Key محلياً |
| `google_fonts` | خط Tajawal العربي |

---

## 🤝 كيف يعمل التطبيق

```
PDF → صور (pdfx) → Gemini Vision يقرأ العربي
                         ↓
              يولّد: سلايدات + كويز + ملخص
                         ↓
              TTS: شرح صوتي لكل سلايد
```

---

## 📝 ملاحظات

- **الحد الأقصى**: 6 صفحات من الـ PDF لكل جلسة
- **اللغة**: مصمم للمحتوى العربي (يدعم الإنجليزي أيضاً)
- **الخصوصية**: API Key محفوظ محلياً فقط، لا يُرسل لأي خادم خارجي

---

*بُني بـ Flutter + Gemini API*
# AiLesson

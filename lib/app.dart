import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'theme/app_theme.dart';
import 'screens/setup_screen.dart';

class AiLessonApp extends StatelessWidget {
  const AiLessonApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Use Tajawal from Google Fonts — works on all platforms including Web
    final textTheme = GoogleFonts.tajawalTextTheme(
      ThemeData.dark().textTheme,
    );

    return MaterialApp(
      title: 'درس الذكاء',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark.copyWith(textTheme: textTheme),
      builder: (context, child) {
        // Force RTL for the whole app
        return Directionality(
          textDirection: TextDirection.rtl,
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: const SetupScreen(),
    );
  }
}

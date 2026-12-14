import 'package:flutter/material.dart';

import 'app_shell.dart';

void main() {
  runApp(const JellyFitApp());
}

class JellyFitApp extends StatelessWidget {
  const JellyFitApp({super.key});

  @override
  Widget build(BuildContext context) {
    const accent = Color(0xFF2EAA57);

    return MaterialApp(
      title: 'JellyFit',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: accent,
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFF9FBF9),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFF9FBF9),
          foregroundColor: Color(0xFF171A18),
          centerTitle: true,
          elevation: 0,
          scrolledUnderElevation: 0,
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 0,
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: Color(0xFFE7ECE8)),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFDCE4DE)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFDCE4DE)),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 12,
          ),
        ),
        useMaterial3: true,
      ),
      home: const AppShell(),
    );
  }
}

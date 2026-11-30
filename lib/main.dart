import 'package:flutter/material.dart';

import 'auth/auth_wrapper.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const TeenightApp());
}

class TeenightApp extends StatelessWidget {
  const TeenightApp({super.key});

  @override
  Widget build(BuildContext context) {
    const bg = Color(0xFFFFFFFF);
    const surface = Color(0xFFF7F7F7);
    const primaryText = Color(0xFF111111);
    const secondaryText = Color(0xFF6B6B6B);
    const border = Color(0xFFE5E5E5);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'TEENIGHT',
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        scaffoldBackgroundColor: bg,
        cardColor: Colors.white,
        dividerColor: border,
        colorScheme: const ColorScheme.light(
          surface: bg,
          onSurface: primaryText,
          primary: primaryText,
          onPrimary: Colors.white,
          secondary: surface,
          onSecondary: primaryText,
        ),
        textTheme: const TextTheme(
          bodyLarge: TextStyle(color: primaryText),
          bodyMedium: TextStyle(color: primaryText),
          bodySmall: TextStyle(color: secondaryText),
          titleLarge: TextStyle(color: primaryText, fontSize: 22, fontWeight: FontWeight.w700),
          titleMedium: TextStyle(color: primaryText, fontSize: 16, fontWeight: FontWeight.w600),
          labelLarge: TextStyle(color: primaryText),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: bg,
          foregroundColor: primaryText,
          elevation: 0,
          scrolledUnderElevation: 0,
          centerTitle: true,
          titleTextStyle: TextStyle(
            color: primaryText,
            fontSize: 18,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.2,
          ),
          iconTheme: IconThemeData(color: primaryText),
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: border),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: primaryText, width: 1.2),
          ),
          labelStyle: const TextStyle(color: secondaryText),
          hintStyle: const TextStyle(color: secondaryText),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: primaryText,
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            textStyle: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: primaryText,
            side: const BorderSide(color: border),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        ),
        chipTheme: ChipThemeData(
          backgroundColor: surface,
          side: const BorderSide(color: border),
          labelStyle: const TextStyle(color: primaryText, fontSize: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        ),
      ),
      home: const AuthWrapper(),
    );
  }
}

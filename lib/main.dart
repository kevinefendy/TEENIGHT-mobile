import 'package:flutter/material.dart';

import 'auth/auth_wrapper.dart';

/// Warna desain TEENIGHT (dark mode, modern minimalis fashion commerce).
const _kBg = Color(0xFF0A0A0A);
const _kCard = Color(0xFF141414);
const _kPrimaryText = Color(0xFFFFFFFF);
const _kSecondaryText = Color(0xFFA0A0A0);
const _kBorder = Color(0xFF292929);
const _kAccent = Color(0xFFFFFFFF);

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const TeenightApp());
}

class TeenightApp extends StatelessWidget {
  const TeenightApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'TEENIGHT',
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: _kBg,
        cardColor: _kCard,
        dividerColor: _kBorder,
        colorScheme: const ColorScheme.dark(
          surface: _kCard,
          onSurface: _kPrimaryText,
          primary: _kAccent,
          onPrimary: _kBg,
        ),
        textTheme: const TextTheme(
          bodyLarge: TextStyle(color: _kPrimaryText),
          bodyMedium: TextStyle(color: _kPrimaryText),
          titleLarge: TextStyle(
            color: _kPrimaryText,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
          titleMedium: TextStyle(
            color: _kPrimaryText,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
          labelLarge: TextStyle(color: _kPrimaryText),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: _kCard,
          foregroundColor: _kPrimaryText,
          elevation: 0,
          centerTitle: true,
          iconTheme: IconThemeData(color: _kPrimaryText),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: _kCard,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: _kBorder),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: _kBorder),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: _kPrimaryText),
          ),
          labelStyle: const TextStyle(color: _kSecondaryText),
          hintStyle: const TextStyle(color: _kSecondaryText),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: _kPrimaryText,
            foregroundColor: _kBg,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),
      ),
      home: const AuthWrapper(),
    );
  }
}

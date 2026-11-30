import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'login_screen.dart';
import 'web_portada.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  if (kIsWeb) {
    await Firebase.initializeApp(options: DefaultFirebaseOptions.web);
  } else {
    await Firebase.initializeApp();
  }

  runApp(const StyloChronosApp());
}

class StyloChronosApp extends StatelessWidget {
  const StyloChronosApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Stylo Chronos',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: const Color(0xFF111111),
        scaffoldBackgroundColor: const Color(0xFFF7F5F0),
        // 1. Color base para el texto
        textTheme: GoogleFonts.montserratTextTheme().copyWith(
          titleLarge: GoogleFonts.cormorantGaramond(fontSize: 28, fontWeight: FontWeight.bold, color: const Color(0xFF171717)),
          bodyMedium: GoogleFonts.montserrat(fontSize: 14, color: const Color(0xFF77736D)),
        ),
        // 2. Tarjetas redondeadas y con sombra suave
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 2,
          shadowColor: Colors.black.withOpacity(0.05),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        // 3. Botones redondeados y elegantes
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF111111),
            foregroundColor: const Color(0xFFC6A66A),
            elevation: 0,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            textStyle: GoogleFonts.montserrat(fontWeight: FontWeight.w600, letterSpacing: 1),
          ),
        ),
        // 4. Campos de texto modernos (Rellenos y sin bordes duros)
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFFF7F5F0),
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFC6A66A), width: 1.5),
          ),
          labelStyle: GoogleFonts.montserrat(color: const Color(0xFF77736D)),
        ),
        // 5. Diálogos con esquinas redondeadas
        dialogTheme: DialogThemeData(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          backgroundColor: Colors.white,
        ),
      ),
      home: kIsWeb ? const WebPortada() : const LoginScreen(),
    );
  }
}
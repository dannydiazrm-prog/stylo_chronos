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
        useMaterial3: false, // <--- ESTO ELIMINA LOS COLORES RAROS DE ANDROID
        primaryColor: const Color(0xFF111111),
        scaffoldBackgroundColor: const Color(0xFFF7F5F0),
        
        // Forzamos la AppBar a ser negra con letras blancas
        appBarTheme: AppBarTheme(
          backgroundColor: const Color(0xFF111111),
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: true,
          titleTextStyle: GoogleFonts.montserrat(fontSize: 20, fontWeight: FontWeight.w500, color: Colors.white, letterSpacing: 1),
          iconTheme: const IconThemeData(color: Color(0xFFC6A66A)),
        ),
        
        // Forzamos los diálogos a ser blancos con bordes redondeados
        dialogTheme: DialogThemeData(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        ),

        textTheme: GoogleFonts.montserratTextTheme().copyWith(
          titleLarge: GoogleFonts.cormorantGaramond(fontSize: 26, fontWeight: FontWeight.bold, color: const Color(0xFF171717)),
          bodyMedium: GoogleFonts.montserrat(fontSize: 14, color: const Color(0xFF77736D)),
        ),
        
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF111111),
            foregroundColor: const Color(0xFFC6A66A),
            elevation: 0,
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            textStyle: GoogleFonts.montserrat(fontWeight: FontWeight.bold, letterSpacing: 1),
          ),
        ),
        
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFFF7F5F0),
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFC6A66A), width: 1.5)),
        ),
      ),
      home: kIsWeb ? const WebPortada() : const LoginScreen(),
    );
  }
}
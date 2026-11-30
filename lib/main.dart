import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'login_screen.dart';
import 'web_portada.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // LA MAGIA ESTÁ AQUÍ:
  if (kIsWeb) {
    // En Web usamos las claves del archivo
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.web,
    );
  } else {
    // En Android usamos el google-services.json automáticamente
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
        textTheme: TextTheme(
          titleLarge: GoogleFonts.cormorantGaramond(fontSize: 28, fontWeight: FontWeight.bold, color: const Color(0xFF171717)),
          bodyMedium: GoogleFonts.montserrat(fontSize: 14, color: const Color(0xFF77736D)),
        ),
      ),
      home: kIsWeb ? const WebPortada() : const LoginScreen(),
    );
  }
}
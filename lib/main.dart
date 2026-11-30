import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'login_screen.dart';
import 'web_portada.dart'; // <-- Importamos la portada web

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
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
      ),
      // LA MAGIA: Si es Web va a la portada, si es App va al Login
      home: kIsWeb ? const WebPortada() : const LoginScreen(),
    );
  }
}
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:go_router/go_router.dart'; // <-- IMPORT DE GO_ROUTER
import 'firebase_options.dart';
import 'login_screen.dart';
import 'dashboard_screen.dart';
import 'web_portada.dart';
import 'catalogo_screen.dart'; // <-- IMPORT NECESARIO PARA LAS RUTAS
import 'web_detalle_producto.dart'; // <-- IMPORT NECESARIO PARA LAS RUTAS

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
    // Configuración de las rutas para la WEB y la APP
    final GoRouter _router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) {
            // Si es Web, muestra la portada
            if (kIsWeb) {
              return const WebPortada();
            } 
            // Si es Android, mantiene la lógica de Login/Dashboard
            else {
              return StreamBuilder<User?>(
                stream: FirebaseAuth.instance.authStateChanges(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Scaffold(
                      body: Center(child: CircularProgressIndicator(color: Color(0xFFC6A66A))),
                    );
                  }
                  if (snapshot.hasData) {
                    return const DashboardScreen();
                  }
                  return const LoginScreen();
                },
              );
            }
          },
        ),
        // Rutas que solo usa la Web
        GoRoute(
          path: '/catalogo',
          builder: (context, state) => const CatalogoScreen(),
        ),
        GoRoute(
          path: '/producto',
          builder: (context, state) {
            final producto = state.extra as Map<String, dynamic>;
            return WebDetalleProducto(producto: producto);
          },
        ),
      ],
    );

    return MaterialApp.router( // <-- CAMBIAMOS A MaterialApp.router
      title: 'Stylo Chronos',
      debugShowCheckedModeBanner: false,
      routerConfig: _router, // <-- AQUÍ LE PASAMOS LAS RUTAS
      theme: ThemeData(
        useMaterial3: false, 
        primaryColor: const Color(0xFF010101),
        scaffoldBackgroundColor: const Color(0xFFF7F5F0),
        appBarTheme: AppBarTheme(
          backgroundColor: const Color(0xFF010101),
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: true,
          titleTextStyle: GoogleFonts.montserrat(fontSize: 20, fontWeight: FontWeight.w500, color: Colors.white, letterSpacing: 1),
          iconTheme: const IconThemeData(color: Color(0xFFC6A66A)),
        ),
        dialogTheme: DialogThemeData(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        ),
        textTheme: GoogleFonts.montserratTextTheme().copyWith(
          titleLarge: GoogleFonts.cormorantGaramond(fontSize: 26, fontWeight: FontWeight.bold, color: const Color(0xFF171717)),
          bodyMedium: GoogleFonts.montserrat(fontSize: 14, color: const Color(0xFF77736D)),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFC6A66A), width: 1.5)),
        ),
      ),
    );
  }
}
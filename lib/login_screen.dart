import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dashboard_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passController = TextEditingController();
  
  bool _isLoading = false;
  bool _obscureText = true;
  String _error = '';

  Future<void> _login() async {
    setState(() { _isLoading = true; _error = ''; });
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passController.text.trim(),
      );
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const DashboardScreen()),
        );
      }
    } on FirebaseAuthException catch (e) {
      setState(() { _error = 'Credenciales incorrectas. Intenta de nuevo.'; });
    } finally {
      if (mounted) setState(() { _isLoading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF010101), // Fondo Negro Puro
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(30),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // LOGO DE LA MARCA
                Image.asset(
                  'assets/logo.png', 
                  height: 130, 
                  fit: BoxFit.contain
                ),
                const SizedBox(height: 10),
                
                // Línea decorativa dorada
                Center(
                  child: Container(
                    width: 50, 
                    height: 2, 
                    color: const Color(0xFFC6A66A),
                    margin: const EdgeInsets.symmetric(vertical: 20),
                  ),
                ),
                
                Text(
                  'Acceso Administrativo', 
                  textAlign: TextAlign.center,
                  style: GoogleFonts.cormorantGaramond(
                    fontSize: 22, 
                    color: Colors.white.withOpacity(0.7), 
                    letterSpacing: 1
                  )
                ),
                const SizedBox(height: 40),

                // CAMPO DE CORREO (Estilo oscuro)
                TextField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    labelText: 'Correo electrónico',
                    labelStyle: const TextStyle(color: Color(0xFF77736D)),
                    filled: true,
                    fillColor: const Color(0xFF1A1A1A), // Gris muy oscuro
                    prefixIcon: const Icon(Icons.email_outlined, color: Color(0xFFC6A66A)),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: const Color(0xFFC6A66A).withOpacity(0.3)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFFC6A66A), width: 1.5),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // CAMPO DE CONTRASEÑA CON EL OJITO
                TextField(
                  controller: _passController,
                  obscureText: _obscureText,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    labelText: 'Contraseña',
                    labelStyle: const TextStyle(color: Color(0xFF77736D)),
                    filled: true,
                    fillColor: const Color(0xFF1A1A1A),
                    prefixIcon: const Icon(Icons.lock_outline, color: Color(0xFFC6A66A)),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscureText ? Icons.visibility_off_outlined : Icons.visibility_outlined, 
                        color: const Color(0xFFC6A66A)
                      ),
                      onPressed: () => setState(() { _obscureText = !_obscureText; }),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: const Color(0xFFC6A66A).withOpacity(0.3)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFFC6A66A), width: 1.5),
                    ),
                  ),
                ),

                if (_error.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 15),
                    child: Text(_error, style: GoogleFonts.montserrat(color: Colors.redAccent, fontSize: 13), textAlign: TextAlign.center),
                  ),
                
                const SizedBox(height: 40),

                // BOTÓN DORADO PREMIUM
                Container(
                  height: 55,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFD4B87A), Color(0xFFC6A66A)], // Gradiente Dorado
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: [
                      BoxShadow(color: const Color(0xFFC6A66A).withOpacity(0.2), blurRadius: 15, offset: const Offset(0, 5))
                    ]
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(15),
                      onTap: _isLoading ? null : _login,
                      child: Center(
                        child: _isLoading 
                          ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(color: Color(0xFF010101), strokeWidth: 2))
                          : Text('INGRESAR', style: GoogleFonts.montserrat(fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 2, color: const Color(0xFF010101))),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
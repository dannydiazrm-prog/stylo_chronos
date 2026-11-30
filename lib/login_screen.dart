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
  bool _obscureText = true; // <-- Variable para el ojito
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
      setState(() { _error = 'Error: ${e.message}'; });
    } finally {
      if (mounted) setState(() { _isLoading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F5F0),
      body: Center( // <-- Centrado vertical y horizontalmente
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(30),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400), // Para que no se estire de más en tablets
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Icono o Logo
                const Icon(Icons.lock_outline, size: 70, color: Color(0xFFC6A66A)),
                const SizedBox(height: 20),
                Text(
                  'Stylo Chronos', 
                  textAlign: TextAlign.center,
                  style: GoogleFonts.cormorantGaramond(fontSize: 36, fontWeight: FontWeight.bold, color: const Color(0xFF171717))
                ),
                const SizedBox(height: 40),

                // Campo de correo
                TextField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Correo electrónico',
                    prefixIcon: Icon(Icons.email_outlined, color: Color(0xFFC6A66A)),
                  ),
                ),
                const SizedBox(height: 15),

                // Campo de contraseña con el ojito
                TextField(
                  controller: _passController,
                  obscureText: _obscureText, // <-- Usa la variable
                  decoration: InputDecoration(
                    labelText: 'Contraseña',
                    prefixIcon: const Icon(Icons.lock_outline, color: Color(0xFFC6A66A)),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscureText ? Icons.visibility_off_outlined : Icons.visibility_outlined, 
                        color: const Color(0xFFC6A66A)
                      ),
                      onPressed: () {
                        setState(() { _obscureText = !_obscureText; }); // <-- Cambia el estado
                      },
                    ),
                  ),
                ),

                if (_error.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 15),
                    child: Text(_error, style: GoogleFonts.montserrat(color: Colors.redAccent, fontSize: 13), textAlign: TextAlign.center),
                  ),
                
                const SizedBox(height: 30),

                // BOTÓN CON GRADIENTE PREMIUM
                Container(
                  height: 55,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF2A2A2A), Color(0xFF010101)], // Degradado de gris oscuro a negro
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: const Color(0xFFC6A66A), width: 1.5),
                    boxShadow: [
                      BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 10, offset: const Offset(0, 5))
                    ]
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(15),
                      onTap: _isLoading ? null : _login,
                      child: Center(
                        child: _isLoading 
                          ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(color: Color(0xFFC6A66A), strokeWidth: 2))
                          : Text('INGRESAR', style: GoogleFonts.montserrat(fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 2, color: const Color(0xFFC6A66A))),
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
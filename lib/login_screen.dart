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

  // --- NUEVA FUNCIÓN PARA RECUPERAR CONTRASEÑA ---
  Future<void> _recuperarPassword() async {
    final emailCtrl = TextEditingController(text: _emailController.text.trim());
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Recuperar Contraseña', style: GoogleFonts.cormorantGaramond(fontSize: 24, fontWeight: FontWeight.bold, color: const Color(0xFF010101))),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Ingresa tu correo y te enviaremos un enlace para restablecer tu contraseña.', style: GoogleFonts.montserrat(fontSize: 13, color: const Color(0xFF77736D))),
            const SizedBox(height: 15),
            TextField(
              controller: emailCtrl,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(labelText: 'Correo electrónico'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text('Cancelar', style: GoogleFonts.montserrat(color: Colors.grey))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFC6A66A)),
            onPressed: () async {
              final email = emailCtrl.text.trim();
              if (email.isEmpty) return;
              
              try {
                await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Revisa tu bandeja de entrada (y spam)'), backgroundColor: Colors.green));
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e'), backgroundColor: Colors.redAccent));
                }
              }
            },
            child: const Text('Enviar Enlace', style: TextStyle(color: Color(0xFF010101), fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF010101), 
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(30),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Image.asset('assets/logo.png', height: 130, fit: BoxFit.contain),
                const SizedBox(height: 10),
                Center(child: Container(width: 50, height: 2, color: const Color(0xFFC6A66A), margin: const EdgeInsets.symmetric(vertical: 20))),
                Text('Acceso Administrativo', textAlign: TextAlign.center, style: GoogleFonts.cormorantGaramond(fontSize: 22, color: Colors.white.withOpacity(0.7), letterSpacing: 1)),
                const SizedBox(height: 40),

                TextField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    labelText: 'Correo electrónico',
                    labelStyle: const TextStyle(color: Color(0xFF77736D)),
                    filled: true,
                    fillColor: const Color(0xFF1A1A1A),
                    prefixIcon: const Icon(Icons.email_outlined, color: Color(0xFFC6A66A)),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: const Color(0xFFC6A66A).withOpacity(0.3))),
                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFC6A66A), width: 1.5)),
                  ),
                ),
                const SizedBox(height: 20),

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
                      icon: Icon(_obscureText ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: const Color(0xFFC6A66A)),
                      onPressed: () => setState(() { _obscureText = !_obscureText; }),
                    ),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: const Color(0xFFC6A66A).withOpacity(0.3))),
                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFC6A66A), width: 1.5)),
                  ),
                ),

                // BOTÓN DE OLVIDÉ CONTRASEÑA
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: _recuperarPassword,
                    child: Text('¿Olvidaste tu contraseña?', style: GoogleFonts.montserrat(fontSize: 12, color: const Color(0xFFC6A66A))),
                  ),
                ),

                if (_error.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 10, bottom: 10),
                    child: Text(_error, style: GoogleFonts.montserrat(color: Colors.redAccent, fontSize: 13), textAlign: TextAlign.center),
                  ),
                
                const SizedBox(height: 20),

                Container(
                  height: 55,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [Color(0xFFD4B87A), Color(0xFFC6A66A)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: [BoxShadow(color: const Color(0xFFC6A66A).withOpacity(0.2), blurRadius: 15, offset: const Offset(0, 5))]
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
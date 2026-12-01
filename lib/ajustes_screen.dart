import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'widgets/glass_app_bar.dart'; // <-- IMPORT DEL GLASS APP BAR

class AjustesScreen extends StatefulWidget {
  const AjustesScreen({super.key});

  @override
  State<AjustesScreen> createState() => _AjustesScreenState();
}

class _AjustesScreenState extends State<AjustesScreen> {
  final _waController = TextEditingController();
  final _passController = TextEditingController();
  
  bool _cargandoWa = false;
  bool _cargandoPass = false;
  bool _obscureText = true;

  @override
  void initState() {
    super.initState();
    FirebaseFirestore.instance.collection('ajustes').doc('tienda').get().then((doc) {
      if (doc.exists && doc.data() != null) {
        setState(() {
          _waController.text = doc.data()!['whatsapp'] ?? '';
        });
      }
    });
  }

  Future<void> _guardarWhatsApp() async {
    final numero = _waController.text.trim().replaceAll(RegExp(r'[^0-9]'), '');
    if (numero.isEmpty) return;

    setState(() => _cargandoWa = true);
    try {
      await FirebaseFirestore.instance.collection('ajustes').doc('tienda').set({
        'whatsapp': numero,
      }, SetOptions(merge: true));
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Número guardado'), backgroundColor: Colors.green));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e'), backgroundColor: Colors.redAccent));
      }
    } finally {
      if (mounted) setState(() => _cargandoWa = false);
    }
  }

  Future<void> _cambiarPassword() async {
    final nuevaPass = _passController.text.trim();
    if (nuevaPass.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Escribe la nueva contraseña'), backgroundColor: Colors.redAccent));
      return;
    }

    setState(() => _cargandoPass = true);
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        await user.updatePassword(nuevaPass);
        if (mounted) {
          _passController.clear();
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Contraseña actualizada correctamente'), backgroundColor: Colors.green));
        }
      }
    } on FirebaseAuthException catch (e) {
      if (e.code == 'requires-recent-login') {
        if (mounted) {
          _mostrarDialogoReautenticacion(nuevaPass);
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: ${e.message}'), backgroundColor: Colors.redAccent));
        }
      }
    } finally {
      if (mounted) setState(() => _cargandoPass = false);
    }
  }

  void _mostrarDialogoReautenticacion(String nuevaPass) {
    final passActualCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Confirmar identidad', style: GoogleFonts.cormorantGaramond(fontSize: 24, fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Por seguridad, ingresa tu contraseña actual para poder cambiarla.', style: GoogleFonts.montserrat(fontSize: 13)),
            const SizedBox(height: 15),
            TextField(
              controller: passActualCtrl,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Contraseña actual'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () async {
              try {
                final user = FirebaseAuth.instance.currentUser!;
                final cred = EmailAuthProvider.credential(email: user.email!, password: passActualCtrl.text.trim());
                await user.reauthenticateWithCredential(cred);
                await user.updatePassword(nuevaPass);
                if (context.mounted) {
                  Navigator.pop(context);
                  _passController.clear();
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Contraseña actualizada'), backgroundColor: Colors.green));
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Contraseña actual incorrecta'), backgroundColor: Colors.redAccent));
                }
              }
            },
            child: const Text('Confirmar'),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Calculamos el espacio del AppBar para que el contenido no quede oculto
    final topPadding = kToolbarHeight + MediaQuery.of(context).padding.top + 20;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F5F0),
      extendBodyBehindAppBar: true, // <-- CRUCIAL PARA EL GLASS
      appBar: GlassAppBar( // <-- NUEVO HEADER
        title: Text('Ajustes', style: GoogleFonts.cormorantGaramond(fontSize: 24, fontWeight: FontWeight.bold, color: const Color(0xFFC6A66A), letterSpacing: 1)),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: SingleChildScrollView(
            padding: EdgeInsets.only(top: topPadding, left: 20, right: 20, bottom: 40),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                
                _buildSeccionTitulo('Contacto de la Tienda'),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: _buildCardDecoration(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Número de WhatsApp', style: GoogleFonts.montserrat(fontWeight: FontWeight.w600, fontSize: 14)),
                      const SizedBox(height: 5),
                      Text('Ingresa el número con código de país, sin el signo + (Ej: 595981123456)', style: GoogleFonts.montserrat(fontSize: 11, color: const Color(0xFF77736D))),
                      const SizedBox(height: 15),
                      TextField(
                        controller: _waController,
                        keyboardType: TextInputType.phone,
                        style: GoogleFonts.montserrat(),
                        decoration: const InputDecoration(labelText: 'Número de WhatsApp', prefixIcon: Icon(Icons.phone, color: Color(0xFFC6A66A))),
                      ),
                      const SizedBox(height: 15),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _cargandoWa ? null : _guardarWhatsApp,
                          child: _cargandoWa ? const CircularProgressIndicator(color: Color(0xFFC6A66A)) : const Text('GUARDAR NÚMERO'),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),

                _buildSeccionTitulo('Seguridad'),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: _buildCardDecoration(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Cambiar Contraseña', style: GoogleFonts.montserrat(fontWeight: FontWeight.w600, fontSize: 14)),
                      const SizedBox(height: 15),
                      TextField(
                        controller: _passController,
                        obscureText: _obscureText,
                        style: GoogleFonts.montserrat(),
                        decoration: InputDecoration(
                          labelText: 'Nueva contraseña',
                          prefixIcon: const Icon(Icons.lock_outline, color: Color(0xFFC6A66A)),
                          suffixIcon: IconButton(
                            icon: Icon(_obscureText ? Icons.visibility_off : Icons.visibility, color: const Color(0xFFC6A66A)),
                            onPressed: () => setState(() => _obscureText = !_obscureText),
                          ),
                        ),
                      ),
                      const SizedBox(height: 15),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _cargandoPass ? null : _cambiarPassword,
                          child: _cargandoPass ? const CircularProgressIndicator(color: Color(0xFFC6A66A)) : const Text('CAMBIAR CONTRASEÑA'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSeccionTitulo(String titulo) {
    return Row(
      children: [
        Container(width: 4, height: 18, color: const Color(0xFFC6A66A)),
        const SizedBox(width: 10),
        Text(titulo.toUpperCase(), style: GoogleFonts.montserrat(fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.5, color: const Color(0xFF77736D))),
      ],
    );
  }

  BoxDecoration _buildCardDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4))],
      border: Border.all(color: const Color(0xFFC6A66A).withOpacity(0.1), width: 1),
    );
  }
}
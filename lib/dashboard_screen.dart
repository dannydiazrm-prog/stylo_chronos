import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'categorias_screen.dart';
import 'productos_screen.dart';
import 'ajustes_screen.dart';
import 'widgets/glass_app_bar.dart'; // <-- IMPORTAMOS EL NUEVO HEADER

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F5F0),
      extendBodyBehindAppBar: true, // <-- CRUCIAL PARA EL EFECTO GLASS
      appBar: GlassAppBar( // <-- USAMOS EL NUEVO HEADER
        title: Text('PANEL DE CONTROL', style: GoogleFonts.cormorantGaramond(color: const Color(0xFFC6A66A), fontSize: 20, fontWeight: FontWeight.bold, letterSpacing: 2)),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined, color: Color(0xFFC6A66A), size: 24),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const AjustesScreen())),
          ),
          IconButton(
            icon: const Icon(Icons.logout_rounded, color: Color(0xFFC6A66A), size: 24),
            onPressed: () async {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  title: Text('Cerrar Sesión', style: GoogleFonts.cormorantGaramond(fontSize: 24, fontWeight: FontWeight.bold)),
                  content: Text('¿Estás seguro que deseas salir?', style: GoogleFonts.montserrat()),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(context), child: Text('Cancelar', style: GoogleFonts.montserrat(color: Colors.grey))),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF010101)),
                      onPressed: () async {
                        await FirebaseAuth.instance.signOut();
                        if (context.mounted) Navigator.pop(context);
                      },
                      child: const Text('Salir'),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(width: 5),
        ],
      ),
      body: SingleChildScrollView( // <-- SCROLL POR SI LA PANTALLA ES MUY CHICA
        padding: EdgeInsets.only(
          top: kToolbarHeight + MediaQuery.of(context).padding.top + 30, // Evita que el contenido quede tapado por el AppBar
          left: 25, 
          right: 25, 
          bottom: 30
        ),
        child: Column(
          children: [
            Text('Bienvenido al sistema de gestión', style: GoogleFonts.montserrat(fontSize: 13, color: const Color(0xFF77736D), letterSpacing: 1)),
            const SizedBox(height: 25),
            
            // TARJETA CATEGORÍAS (Achicada)
            _buildTarjetaPremium(
              context,
              titulo: 'Categorías', 
              subtitulo: 'Agregar, editar u ordenar categorías',
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const CategoriasScreen())),
            ),
            
            const SizedBox(height: 20), // Menos espacio entre tarjetas
            
            // TARJETA PRODUCTOS (Achicada)
            _buildTarjetaPremium(
              context,
              titulo: 'Productos', 
              subtitulo: 'Ver, editar o borrar productos',
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ProductosScreen())),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTarjetaPremium(BuildContext context, {required String titulo, required String subtitulo, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20), // <-- ACHICADO AQUÍ
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFC6A66A).withOpacity(0.3), width: 1),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 15, offset: const Offset(0, 8))],
        ),
        child: Column(
          children: [
            Text(titulo, style: GoogleFonts.cormorantGaramond(fontSize: 26, fontWeight: FontWeight.bold, color: const Color(0xFF010101), letterSpacing: 1)), // <-- TEXTO MÁS CHICO
            const SizedBox(height: 8), // <-- ESPACIO MÁS CHICO
            Container(width: 30, height: 2, color: const Color(0xFFC6A66A)),
            const SizedBox(height: 10),
            Text(subtitulo, textAlign: TextAlign.center, style: GoogleFonts.montserrat(fontSize: 12, color: const Color(0xFF77736D), letterSpacing: 0.5)),
          ],
        ),
      ),
    );
  }
}
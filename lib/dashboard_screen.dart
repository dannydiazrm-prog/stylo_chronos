import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF111111),
        title: Text('Panel Admin', style: GoogleFonts.montserrat(color: Colors.white, fontSize: 18)),
        actions: [
          IconButton(
            icon: const Icon(Icons.exit_to_app, color: Color(0xFFC6A66A)),
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
              if (context.mounted) Navigator.pop(context);
            },
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _buildBotonMenu(
              titulo: 'Nueva Categoría', subtitulo: 'Agregar o editar categorías',
              icono: Icons.category, onTap: () { /* Próximamente */ },
            ),
            const SizedBox(height: 20),
            _buildBotonMenu(
              titulo: 'Productos', subtitulo: 'Ver, editar o borrar productos',
              icono: Icons.watch, onTap: () { /* Próximamente */ },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBotonMenu({required String titulo, required String subtitulo, required IconData icono, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFC6A66A), width: 1),
        ),
        child: Row(
          children: [
            Icon(icono, size: 40, color: const Color(0xFFC6A66A)),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(titulo, style: GoogleFonts.cormorantGaramond(fontSize: 22, fontWeight: FontWeight.bold, color: const Color(0xFF171717))),
                  Text(subtitulo, style: GoogleFonts.montserrat(fontSize: 12, color: const Color(0xFF77736D))),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 16, color: Color(0xFFC6A66A)),
          ],
        ),
      ),
    );
  }
}
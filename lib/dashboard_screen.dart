import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'categorias_screen.dart';
import 'productos_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F5F0),
      appBar: AppBar(
        // TÍTULO MEJORADO
        title: Text(
          'PANEL DE CONTROL', 
          style: GoogleFonts.cormorantGaramond(
            color: const Color(0xFFC6A66A), 
            fontSize: 24, 
            fontWeight: FontWeight.bold, 
            letterSpacing: 2
          )
        ),
        centerTitle: true,
        // ICONO DE CERRAR SESIÓN MEJORADO
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded, color: Color(0xFFC6A66A), size: 28),
            tooltip: 'Cerrar Sesión',
            onPressed: () async {
              // Confirmación antes de salir
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: Text('Cerrar Sesión', style: GoogleFonts.cormorantGaramond(fontSize: 24, fontWeight: FontWeight.bold)),
                  content: Text('¿Estás seguro que deseas salir?', style: GoogleFonts.montserrat()),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text('Cancelar', style: GoogleFonts.montserrat(color: Colors.grey)),
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF010101)),
                      onPressed: () async {
                        await FirebaseAuth.instance.signOut();
                        if (context.mounted) Navigator.pop(context); // Cierra el diálogo
                      },
                      child: const Text('Salir'),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(width: 10),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600), // Para que no se vea gigante en tablets
          child: Padding(
            padding: const EdgeInsets.all(25),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Texto de bienvenida sutil
                Text(
                  'Bienvenido al sistema de gestión',
                  style: GoogleFonts.montserrat(fontSize: 14, color: const Color(0xFF77736D), letterSpacing: 1),
                ),
                const SizedBox(height: 40),

                // TARJETA CATEGORÍAS
                _buildTarjetaPremium(
                  context,
                  titulo: 'Categorías', 
                  subtitulo: 'Agregar, editar u ordenar categorías',
                  onTap: () {
                    Navigator.push(context, MaterialPageRoute(builder: (context) => const CategoriasScreen()));
                  },
                ),
                
                const SizedBox(height: 25),

                // TARJETA PRODUCTOS
                _buildTarjetaPremium(
                  context,
                  titulo: 'Productos', 
                  subtitulo: 'Ver, editar o borrar productos',
                  onTap: () { 
                    Navigator.push(context, MaterialPageRoute(builder: (context) => const ProductosScreen()));
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // --- DISEÑO DE LA TARJETA PREMIUM ---
  Widget _buildTarjetaPremium(BuildContext context, {required String titulo, required String subtitulo, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 35, horizontal: 25),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFC6A66A).withOpacity(0.3), width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04), 
              blurRadius: 15, 
              offset: const Offset(0, 8)
            )
          ],
        ),
        child: Column(
          children: [
            // Texto principal (Sin iconos, letra elegante)
            Text(
              titulo, 
              style: GoogleFonts.cormorantGaramond(
                fontSize: 32, 
                fontWeight: FontWeight.bold, 
                color: const Color(0xFF171717),
                letterSpacing: 1
              )
            ),
            const SizedBox(height: 10),
            // Línea decorativa dorada
            Container(width: 40, height: 2, color: const Color(0xFFC6A66A)),
            const SizedBox(height: 15),
            // Subtítulo
            Text(
              subtitulo, 
              textAlign: TextAlign.center,
              style: GoogleFonts.montserrat(
                fontSize: 13, 
                color: const Color(0xFF77736D),
                letterSpacing: 0.5
              )
            ),
          ],
        ),
      ),
    );
  }
}
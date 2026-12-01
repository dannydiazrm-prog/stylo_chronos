import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'catalogo_screen.dart';
import 'web_detalle_producto.dart';
import 'utils.dart'; 

class WebPortada extends StatelessWidget {
  const WebPortada({super.key});

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 800;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F5F0),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // HEADER RESPONSIVE
            Container(
              color: const Color(0xFF010101), 
              padding: const EdgeInsets.symmetric(vertical: 15), 
              width: double.infinity,
              child: Center(
                child: Image.asset(
                  'assets/logo.png', 
                  height: isDesktop ? 100 : 70, // Más grande en PC
                  fit: BoxFit.contain
                )
              )
            ),
            Container(height: 2, color: const Color(0xFFC6A66A)),
            
            // BANNER
            Image.asset('assets/banner.jpg', width: double.infinity, fit: BoxFit.fitWidth),
            
            const SizedBox(height: 50),
            
            // TÍTULO "NUESTROS PRODUCTOS" RESPONSIVE
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (isDesktop) Expanded(child: Container(height: 1, color: const Color(0xFFC6A66A))),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Text('Nuestros productos', style: GoogleFonts.cormorantGaramond(fontSize: isDesktop ? 42 : 32, fontWeight: FontWeight.bold, color: const Color(0xFF010101))),
                  ),
                  if (isDesktop) Expanded(child: Container(height: 1, color: const Color(0xFFC6A66A))),
                ],
              ),
            ),
            
            const SizedBox(height: 40),
            
            // GRILLA DE PRODUCTOS
            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('productos').where('en_dashboard', isEqualTo: true).limit(10).snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) return const CircularProgressIndicator(color: Color(0xFFC6A66A));
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) return const Text('Próximamente nuevos productos');

                return Wrap(
                  spacing: 25, 
                  runSpacing: 25, 
                  alignment: WrapAlignment.center,
                  children: snapshot.data!.docs.map((doc) {
                    final p = doc.data() as Map<String, dynamic>;
                    return _buildTarjeta(context, p, isDesktop);
                  }).toList(),
                );
              },
            ),
            
            const SizedBox(height: 50),
            
            // BOTÓN VER CATÁLOGO (AHORA NEGRO Y DORADO)
            ElevatedButton(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const CatalogoScreen())),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF010101), // Fondo Negro
                foregroundColor: const Color(0xFFC6A66A), // Texto Dorado
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20), 
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30), 
                  side: const BorderSide(color: Color(0xFFC6A66A), width: 1.5) // Borde Dorado
                )
              ),
              child: Text('VER CATÁLOGO COMPLETO  ›', style: GoogleFonts.montserrat(fontSize: 14, fontWeight: FontWeight.bold, letterSpacing: 1)),
            ),
            
            const SizedBox(height: 80),
            
            // FOOTER
            Container(
              color: const Color(0xFF010101), 
              width: double.infinity, 
              padding: const EdgeInsets.symmetric(vertical: 50),
              child: Column(
                children: [
                  Image.asset('assets/logo.png', height: 80, fit: BoxFit.contain), // Logo más grande en el footer
                  const SizedBox(height: 20),
                  Text('ESTILO · CALIDAD · DISTINCIÓN', style: GoogleFonts.montserrat(color: Colors.white, letterSpacing: 4, fontSize: 12)),
                  const SizedBox(height: 30),
                  Text('Desarrollado por JPLABS', style: GoogleFonts.montserrat(color: const Color(0xFFC6A66A), fontSize: 12)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // TARJETA REDISEÑADA
  Widget _buildTarjeta(BuildContext context, Map<String, dynamic> prod, bool isDesktop) {
    return Container(
      width: 380, 
      height: 160, // Un poco más de altura para que respire mejor
      decoration: BoxDecoration(
        color: Colors.white, 
        borderRadius: BorderRadius.circular(12), 
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 15, offset: const Offset(0, 5))]
      ),
      child: Row(
        children: [
          // Imagen de la izquierda (más ancha)
          SizedBox(
            width: 140,
            child: ClipRRect(
              borderRadius: const BorderRadius.horizontal(left: Radius.circular(12)),
              child: Image.network(
                getOptimizedImageUrl(prod['imagen_url'], width: 400), 
                fit: BoxFit.cover, 
                height: double.infinity
              ),
            ),
          ),
          // Información de la derecha
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    prod['nombre'] ?? '', 
                    style: GoogleFonts.cormorantGaramond(fontSize: 22, fontWeight: FontWeight.bold, color: const Color(0xFF010101)), 
                    maxLines: 2, // Ahora permite 2 líneas para no cortar tanto el nombre
                    overflow: TextOverflow.ellipsis
                  ),
                  const SizedBox(height: 5),
                  Text(
                    formatGs(prod['precio']), 
                    style: GoogleFonts.montserrat(fontSize: 13, fontWeight: FontWeight.w600, color: const Color(0xFF171717))
                  ),
                  const Spacer(),
                  OutlinedButton(
                    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => WebDetalleProducto(producto: prod))),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFFC6A66A), 
                      side: const BorderSide(color: Color(0xFFC6A66A)), 
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)), 
                      minimumSize: const Size(0, 32), 
                      padding: const EdgeInsets.symmetric(horizontal: 16)
                    ),
                    child: const Text('Ver producto →', style: TextStyle(fontSize: 12)),
                  )
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}
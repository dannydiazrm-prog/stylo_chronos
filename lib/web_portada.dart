import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'catalogo_screen.dart';
import 'web_detalle_producto.dart';
import 'utils.dart'; // <-- NUEVO IMPORT

class WebPortada extends StatelessWidget {
  const WebPortada({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F5F0),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // HEADER (Mantenemos el que ya tenías)
            Container(
              color: const Color(0xFF111111),
              padding: const EdgeInsets.symmetric(vertical: 15),
              child: Center(child: Image.asset('assets/logo.png', height: 70)),
            ),
            Container(height: 2, color: const Color(0xFFC6A66A)),
            
            // BANNER
            Image.asset('assets/banner.jpg', width: double.infinity, fit: BoxFit.fitWidth),
            
            const SizedBox(height: 40),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Expanded(child: Container(height: 1, color: const Color(0xFFC6A66A), margin: const EdgeInsets.symmetric(horizontal: 20))),
                Text('Nuestros productos', style: GoogleFonts.cormorantGaramond(fontSize: 36, fontWeight: FontWeight.bold)),
                Expanded(child: Container(height: 1, color: const Color(0xFFC6A66A), margin: const EdgeInsets.symmetric(horizontal: 20))),
              ],
            ),
            const SizedBox(height: 30),
            
            // GRILLA DE PRODUCTOS CON EL DISEÑO QUE PEDISTE
            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('productos').where('en_dashboard', isEqualTo: true).limit(10).snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) return const CircularProgressIndicator(color: Color(0xFFC6A66A));
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) return const Text('Próximamente nuevos productos');

                return Wrap(
                  spacing: 20, runSpacing: 20, alignment: WrapAlignment.center,
                  children: snapshot.data!.docs.map((doc) {
                    final p = doc.data() as Map<String, dynamic>;
                    return _buildTarjeta(context, p);
                  }).toList(),
                );
              },
            ),
            
            const SizedBox(height: 40),
            
            // BOTÓN VER CATÁLOGO
            ElevatedButton(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const CatalogoScreen())),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30), side: const BorderSide(color: Color(0xFFC6A66A))),
              ),
              child: const Text('VER CATÁLOGO COMPLETO  ›'),
            ),
            const SizedBox(height: 60),
            // FOOTER (Mantenemos el que ya tenías)
            Container(
              color: const Color(0xFF111111),
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 40),
              child: Column(
                children: [
                  Image.asset('assets/logo.png', height: 60),
                  const SizedBox(height: 20),
                  Text('ESTILO · CALIDAD · DISTINCIÓN', style: GoogleFonts.montserrat(color: Colors.white, letterSpacing: 3, fontSize: 12)),
                  const SizedBox(height: 20),
                  Text('Desarrollado por JPLABS', style: GoogleFonts.montserrat(color: const Color(0xFFC6A66A), fontSize: 12)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- LA TARJETA REDISEÑADA ---
  Widget _buildTarjeta(BuildContext context, Map<String, dynamic> prod) {
    return Container(
      width: 380,
      height: 150,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
      ),
      child: Row(
        children: [
          Expanded(
            flex: 4,
            child: ClipRRect(
              borderRadius: const BorderRadius.horizontal(left: Radius.circular(12)),
              child: Image.network(prod['imagen_url'] ?? '', fit: BoxFit.cover, height: double.infinity),
            ),
          ),
          Expanded(
            flex: 6,
            child: Padding(
              padding: const EdgeInsets.all(15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(prod['nombre'] ?? '', style: GoogleFonts.cormorantGaramond(fontSize: 22, fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 4),
                  // AQUÍ VA EL PRECIO CON EL FORMATO GS.
                  Text(formatGs(prod['precio']), style: GoogleFonts.montserrat(fontSize: 14, fontWeight: FontWeight.w600, color: const Color(0xFF171717))),
                  const Spacer(),
                  // BOTÓN VER PRODUCTO QUE NAVEGA AL DETALLE
                  OutlinedButton(
                    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => WebDetalleProducto(producto: prod))),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFFC6A66A),
                      side: const BorderSide(color: Color(0xFFC6A66A)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      minimumSize: const Size(0, 32),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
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
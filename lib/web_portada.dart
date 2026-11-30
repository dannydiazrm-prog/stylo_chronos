import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'catalogo_screen.dart';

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
            _buildHeader(context),
            // BANNER
            Image.asset('assets/banner.jpg', width: double.infinity, fit: BoxFit.fitWidth),
            
            const SizedBox(height: 40),
            // TÍTULO
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Expanded(child: Container(height: 1, color: const Color(0xFFC6A66A), margin: const EdgeInsets.symmetric(horizontal: 20))),
                Text('Nuestros productos', style: GoogleFonts.cormorantGaramond(fontSize: 32, fontWeight: FontWeight.bold, color: const Color(0xFF171717))),
                Expanded(child: Container(height: 1, color: const Color(0xFFC6A66A), margin: const EdgeInsets.symmetric(horizontal: 20))),
              ],
            ),
            const SizedBox(height: 30),

            // LISTA DE PRODUCTOS (Máximo 10 en el dashboard)
            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('productos')
                  .where('en_dashboard', isEqualTo: true)
                  .limit(10)
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator(color: Color(0xFFC6A66A)));
                final docs = snapshot.data!.docs;

                if (docs.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.all(40),
                    child: Text('Próximamente nuevos productos...', style: GoogleFonts.montserrat(color: Colors.grey)),
                  );
                }

                return Wrap(
                  spacing: 20,
                  runSpacing: 20,
                  alignment: WrapAlignment.center,
                  children: docs.map((doc) {
                    final prod = doc.data() as Map<String, dynamic>;
                    return _buildTarjeta(prod);
                  }).toList(),
                );
              },
            ),

            const SizedBox(height: 40),
            
            // BOTÓN VER CATÁLOGO COMPLETO
            ElevatedButton(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const CatalogoScreen())),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF111111),
                foregroundColor: const Color(0xFFC6A66A),
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30), side: const BorderSide(color: Color(0xFFC6A66A))),
              ),
              child: Text('VER CATÁLOGO COMPLETO  ›', style: GoogleFonts.montserrat(letterSpacing: 2, fontWeight: FontWeight.bold)),
            ),
            
            const SizedBox(height: 60),
            _buildFooter(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      color: const Color(0xFF111111),
      padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 20),
      child: Stack(
        alignment: Alignment.center,
        children: [
          const Align(
            alignment: Alignment.centerLeft,
            child: Icon(Icons.menu, color: Colors.white, size: 30),
          ),
          Image.asset('assets/logo.png', height: 70, fit: BoxFit.contain),
        ],
      ),
    ).withBottomBorder();
  }

  Widget _buildTarjeta(Map<String, dynamic> prod) {
    return Container(
      width: 360,
      height: 140,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.horizontal(left: Radius.circular(12)),
            child: Image.network(prod['imagen_url'] ?? '', width: 140, height: 140, fit: BoxFit.cover),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(prod['nombre'] ?? '', style: GoogleFonts.cormorantGaramond(fontSize: 20, fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 4),
                  Text(prod['descripcion'] ?? '', style: GoogleFonts.montserrat(fontSize: 11, color: const Color(0xFF77736D)), maxLines: 2, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 10),
                  OutlinedButton(
                    onPressed: () {}, // Aquí podrías abrir un diálogo con el producto
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFFC6A66A),
                      side: const BorderSide(color: Color(0xFFC6A66A)),
                      minimumSize: const Size(0, 30),
                    ),
                    child: const Text('Ver producto →', style: TextStyle(fontSize: 11)),
                  )
                ],
              ),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildFooter() {
    return Container(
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
    );
  }
}

extension on Container {
  Widget withBottomBorder() {
    return Stack(
      children: [
        this,
        Positioned(bottom: 0, left: 0, right: 0, child: Container(height: 2, color: const Color(0xFFC6A66A))),
      ],
    );
  }
}
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'catalogo_screen.dart';
import 'web_detalle_producto.dart';

class WebPortada extends StatelessWidget {
  const WebPortada({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F5F0),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              color: const Color(0xFF111111),
              padding: const EdgeInsets.symmetric(vertical: 15),
              child: Center(child: Image.asset('assets/logo.png', height: 70)),
            ),
            Container(height: 2, color: const Color(0xFFC6A66A)),
            Image.asset('assets/banner.jpg', width: double.infinity, fit: BoxFit.fitWidth),
            const SizedBox(height: 40),
            Text('Nuestros productos', style: GoogleFonts.cormorantGaramond(fontSize: 36, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            
            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('productos').where('en_dashboard', isEqualTo: true).limit(10).snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) return const CircularProgressIndicator(color: Color(0xFFC6A66A));
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) return const Text('Próximamente nuevos productos');

                return Wrap(
                  spacing: 20, runSpacing: 20, alignment: WrapAlignment.center,
                  children: snapshot.data!.docs.map((doc) {
                    final p = doc.data() as Map<String, dynamic>;
                    return GestureDetector(
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => WebDetalleProducto(producto: p))),
                      child: Container(
                        width: 300,
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
                        child: Column(
                          children: [
                            ClipRRect(borderRadius: const BorderRadius.vertical(top: Radius.circular(10)), child: Image.network(p['imagen_url'] ?? '', height: 200, width: 300, fit: BoxFit.cover)),
                            Padding(
                              padding: const EdgeInsets.all(15),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(p['nombre'] ?? '', style: GoogleFonts.cormorantGaramond(fontSize: 20, fontWeight: FontWeight.bold)),
                                  Text('\$${p['precio']}', style: GoogleFonts.montserrat(color: const Color(0xFFC6A66A), fontWeight: FontWeight.bold)),
                                ],
                              ),
                            )
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
            ),
            
            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const CatalogoScreen())),
              style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20)),
              child: const Text('VER CATÁLOGO COMPLETO'),
            ),
            const SizedBox(height: 60),
          ],
        ),
      ),
    );
  }
}
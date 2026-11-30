import 'package:flutter/material.dart';

class WebPortada extends StatelessWidget {
  const WebPortada({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F5F0),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // HEADER
            Container(
              color: const Color(0xFF111111),
              padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Icon(Icons.menu, color: Colors.white, size: 30),
                  Image.network(
                    'https://raw.githubusercontent.com/dannydiazrm-prog/stylo_chronos/main/assets/logo.png',
                    height: 50,
                    errorBuilder: (context, error, stackTrace) => const Text('LOGO', style: TextStyle(color: Colors.white)),
                  ),
                  const SizedBox(width: 30), // Espaciador para centrar el logo
                ],
              ),
            ),
            // LÍNEA DORADA
            Container(height: 2, color: const Color(0xFFC6A66A)),

            // BANNER (Tu imagen de portada)
            Container(
              width: double.infinity,
              height: 500, // Altura fija para el banner
              decoration: const BoxDecoration(
                image: DecorationImage(
                  // Aquí va tu imagen de portada
                  image: NetworkImage('https://raw.githubusercontent.com/dannydiazrm-prog/stylo_chronos/main/assets/banner.jpg'),
                  fit: BoxFit.cover,
                ),
              ),
            ),

            // CATÁLOGO DE PRUEBA
            Padding(
              padding: const EdgeInsets.all(40),
              child: Column(
                children: [
                  const Text(
                    'Nuestros productos',
                    style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Color(0xFF171717)),
                  ),
                  const SizedBox(height: 40),
                  Wrap(
                    spacing: 20,
                    runSpacing: 20,
                    alignment: WrapAlignment.center,
                    children: [
                      _buildTarjeta('Reloj Clásico', 'Estilo y precisión.', 'https://images.unsplash.com/photo-1523275335684-37898b6baf30?w=500'),
                      _buildTarjeta('Lentes Premium', 'Visión con estilo.', 'https://images.unsplash.com/photo-1511499767150-a48a237f0083?w=500'),
                      _buildTarjeta('Billetera Elegante', 'Diseño y calidad.', 'https://images.unsplash.com/photo-1627123424574-724758594e93?w=500'),
                      _buildTarjeta('Perfume Exclusivo', 'Distinción en cada aroma.', 'https://images.unsplash.com/photo-1541643600914-78b084683601?w=500'),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTarjeta(String nombre, String desc, String imgUrl) {
    return Container(
      width: 350,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.horizontal(left: Radius.circular(10)),
            child: Image.network(imgUrl, width: 120, height: 120, fit: BoxFit.cover),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(nombre, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  Text(desc, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                  const SizedBox(height: 10),
                  OutlinedButton(
                    onPressed: () {},
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFFC6A66A),
                      side: const BorderSide(color: Color(0xFFC6A66A)),
                    ),
                    child: const Text('Ver →'),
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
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
            // HEADER MEJORADO
            Container(
              color: const Color(0xFF111111),
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Menú a la izquierda
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Icon(Icons.menu, color: Colors.white, size: 30),
                  ),
                  // Logo más grande y centrado
                  Image.network(
                    'https://raw.githubusercontent.com/dannydiazrm-prog/stylo_chronos/main/assets/logo.png',
                    height: 80, // Más grande
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) => const Text('LOGO', style: TextStyle(color: Colors.white)),
                  ),
                ],
              ),
            ),
            // LÍNEA DORADA
            Container(height: 2, color: const Color(0xFFC6A66A)),

            // BANNER RESPONSIVE (No se corta)
            AspectRatio(
              aspectRatio: 16 / 9, // Mantiene la proporción de la imagen
              child: Image.network(
                'https://raw.githubusercontent.com/dannydiazrm-prog/stylo_chronos/main/assets/banner.jpg',
                fit: BoxFit.cover,
              ),
            ),

            // CATÁLOGO DE PRUEBA
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  const Text(
                    'Nuestros productos',
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF171717)),
                  ),
                  const SizedBox(height: 20),
                  Wrap(
                    spacing: 15,
                    runSpacing: 15,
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
      width: 340,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.horizontal(left: Radius.circular(10)),
            child: Image.network(imgUrl, width: 110, height: 110, fit: BoxFit.cover),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(nombre, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  Text(desc, style: const TextStyle(fontSize: 11, color: Colors.grey)),
                  const SizedBox(height: 8),
                  OutlinedButton(
                    onPressed: () {},
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFFC6A66A),
                      side: const BorderSide(color: Color(0xFFC6A66A)),
                      minimumSize: const Size(0, 30),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                    ),
                    child: const Text('Ver →', style: TextStyle(fontSize: 12)),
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
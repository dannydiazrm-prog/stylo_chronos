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
              child: Stack(
                alignment: Alignment.center,
                children: [
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Icon(Icons.menu, color: Colors.white, size: 30),
                  ),
                  Image.network(
                    'https://raw.githubusercontent.com/dannydiazrm-prog/stylo_chronos/main/assets/logo.png',
                    height: 70, // Tamaño ideal
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) => const Text('LOGO', style: TextStyle(color: Colors.white)),
                  ),
                ],
              ),
            ),
            Container(height: 2, color: const Color(0xFFC6A66A)),

            // BANNER RESPONSIVE (Usamos ConstrainedBox para que no se desborde)
            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.6, // Máximo 60% del alto de la pantalla
              ),
              child: Image.network(
                'https://raw.githubusercontent.com/dannydiazrm-prog/stylo_chronos/main/assets/banner.jpg',
                width: double.infinity,
                fit: BoxFit.contain, // 'contain' muestra TODA la imagen sin recortar
              ),
            ),

            // CATÁLOGO
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  const Text('Nuestros productos', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 20),
                  Wrap(
                    spacing: 15,
                    runSpacing: 15,
                    alignment: WrapAlignment.center,
                    children: [
                      _buildTarjeta('Reloj Clásico', 'Estilo y precisión.', 'https://images.unsplash.com/photo-1523275335684-37898b6baf30?w=500'),
                      _buildTarjeta('Lentes Premium', 'Visión con estilo.', 'https://images.unsplash.com/photo-1511499767150-a48a237f0083?w=500'),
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
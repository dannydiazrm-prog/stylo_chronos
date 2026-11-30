import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class WebDetalleProducto extends StatelessWidget {
  final Map<String, dynamic> producto;
  const WebDetalleProducto({super.key, required this.producto});

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 800;
    return Scaffold(
      backgroundColor: const Color(0xFFF7F5F0),
      appBar: AppBar(
        backgroundColor: const Color(0xFF111111),
        iconTheme: const IconThemeData(color: Color(0xFFC6A66A)),
        title: Text('Detalle del Producto', style: GoogleFonts.montserrat(color: Colors.white)),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(30),
          child: isDesktop 
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: ClipRRect(borderRadius: BorderRadius.circular(20), child: Image.network(producto['imagen_url'] ?? '', fit: BoxFit.cover))),
                  const SizedBox(width: 40),
                  Expanded(child: _buildInfo(context)),
                ],
              )
            : Column(
                children: [
                  ClipRRect(borderRadius: BorderRadius.circular(20), child: Image.network(producto['imagen_url'] ?? '', fit: BoxFit.cover)),
                  const SizedBox(height: 20),
                  _buildInfo(context),
                ],
              ),
        ),
      ),
    );
  }

  Widget _buildInfo(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(producto['nombre'] ?? '', style: GoogleFonts.cormorantGaramond(fontSize: 40, fontWeight: FontWeight.bold, color: const Color(0xFF171717))),
        const SizedBox(height: 10),
        Text('\$${producto['precio']}', style: GoogleFonts.montserrat(fontSize: 24, color: const Color(0xFFC6A66A), fontWeight: FontWeight.bold)),
        const SizedBox(height: 30),
        Text(producto['descripcion'] ?? 'Sin descripción', style: GoogleFonts.montserrat(fontSize: 16, color: const Color(0xFF77736D), height: 1.5)),
      ],
    );
  }
}
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:url_launcher/url_launcher.dart';
import 'utils.dart';

class WebDetalleProducto extends StatelessWidget {
  final Map<String, dynamic> producto;

  const WebDetalleProducto({
    super.key,
    required this.producto,
  });

  // PLACEHOLDER PARA PRODUCTOS SIN IMAGEN
  Widget _imagenVacia({double? height}) {
    return Container(
      width: double.infinity,
      height: height,
      color: const Color(0xFFF7F5F0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: const Color(0xFFC6A66A).withOpacity(0.5),
                width: 1.5,
              ),
            ),
            child: const Icon(
              Icons.inventory_2_outlined,
              size: 45,
              color: Color(0xFFC6A66A),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'SIN FOTOGRAFÍA',
            style: GoogleFonts.montserrat(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 2,
              color: const Color(0xFF77736D),
            ),
          ),
        ],
      ),
    );
  }

  // IMAGEN PRINCIPAL CON CONTROL DE ERRORES
  Widget _construirImagenPrincipal() {
    final imagenUrl = producto['imagen_url'];

    if (imagenUrl == null || imagenUrl.toString().trim().isEmpty) {
      return _imagenVacia(height: 400);
    }

    return Image.network(
      getOptimizedImageUrl(imagenUrl.toString(), width: 1000),
      fit: BoxFit.contain,
      width: double.infinity,
      height: 400,
      errorBuilder: (context, error, stackTrace) {
        return _imagenVacia(height: 400);
      },
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;

        return Container(
          height: 400,
          color: const Color(0xFFF7F5F0),
          child: const Center(
            child: CircularProgressIndicator(
              color: Color(0xFFC6A66A),
              strokeWidth: 2,
            ),
          ),
        );
      },
    );
  }

  // IMAGEN PARA PRODUCTOS RELACIONADOS
  Widget _construirImagenRelacionado(dynamic imagenUrl) {
    if (imagenUrl == null || imagenUrl.toString().trim().isEmpty) {
      return _imagenVacia(height: 150);
    }

    return Image.network(
      getOptimizedImageUrl(imagenUrl.toString(), width: 400),
      height: 150,
      width: double.infinity,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) {
        return _imagenVacia(height: 150);
      },
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;

        return Container(
          height: 150,
          color: const Color(0xFFF7F5F0),
          child: const Center(
            child: CircularProgressIndicator(
              color: Color(0xFFC6A66A),
              strokeWidth: 2,
            ),
          ),
        );
      },
    );
  }

  Future<void> _abrirWhatsApp(BuildContext context) async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection('ajustes')
          .doc('tienda')
          .get();

      if (doc.exists &&
          doc.data() != null &&
          doc.data()!['whatsapp'] != null) {
        final numero = doc.data()!['whatsapp'];

        final mensaje = Uri.encodeComponent(
          'Hola! Estoy interesado en el producto: ${producto['nombre']} (${formatGs(producto['precio'])})',
        );

        final url = Uri.parse(
          'https://wa.me/$numero?text=$mensaje',
        );

        if (!await launchUrl(
          url,
          mode: LaunchMode.externalApplication,
        )) {
          throw Exception('No se pudo abrir WhatsApp');
        }
      } else {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'El número de contacto no está configurado.',
              ),
              backgroundColor: Colors.redAccent,
            ),
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 800;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F5F0),
      appBar: AppBar(
        title: Text(
          'Detalle del Producto',
          style: GoogleFonts.montserrat(
            color: Colors.white,
            fontSize: 16,
            letterSpacing: 1,
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1200),
            child: Padding(
              padding: const EdgeInsets.all(30),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // RUTA DE NAVEGACIÓN
                  Row(
                    children: [
                      Text(
                        'Inicio',
                        style: GoogleFonts.montserrat(
                          fontSize: 12,
                          color: const Color(0xFF77736D),
                        ),
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 8),
                        child: Icon(
                          Icons.chevron_right,
                          size: 14,
                          color: Color(0xFFC6A66A),
                        ),
                      ),
                      Text(
                        'Catálogo',
                        style: GoogleFonts.montserrat(
                          fontSize: 12,
                          color: const Color(0xFF77736D),
                        ),
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 8),
                        child: Icon(
                          Icons.chevron_right,
                          size: 14,
                          color: Color(0xFFC6A66A),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          producto['nombre'] ?? '',
                          style: GoogleFonts.montserrat(
                            fontSize: 12,
                            color: const Color(0xFFC6A66A),
                            fontWeight: FontWeight.bold,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 30),

                  // DISTRIBUCIÓN SEGÚN PANTALLA
                  isDesktop
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 5,
                              child: _buildImagen(),
                            ),
                            const SizedBox(width: 50),
                            Expanded(
                              flex: 5,
                              child: _buildInfo(context),
                            ),
                          ],
                        )
                      : Column(
                          children: [
                            _buildImagen(),
                            const SizedBox(height: 30),
                            _buildInfo(context),
                          ],
                        ),

                  const SizedBox(height: 60),

                  // PRODUCTOS RELACIONADOS
                  _buildRelacionados(context),

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildImagen() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(15),
        child: _construirImagenPrincipal(),
      ),
    );
  }

  Widget _buildInfo(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 6,
          ),
          decoration: BoxDecoration(
            color: const Color(0xFFC6A66A).withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: const Color(0xFFC6A66A).withOpacity(0.3),
            ),
          ),
          child: Text(
            'PRODUCTO EXCLUSIVO',
            style: GoogleFonts.montserrat(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: const Color(0xFFC6A66A),
              letterSpacing: 1,
            ),
          ),
        ),

        const SizedBox(height: 15),

        Text(
          producto['nombre'] ?? '',
          style: GoogleFonts.cormorantGaramond(
            fontSize: 42,
            fontWeight: FontWeight.bold,
            color: const Color(0xFF010101),
            height: 1.1,
          ),
        ),

        const SizedBox(height: 15),

        Text(
          formatGs(producto['precio']),
          style: GoogleFonts.montserrat(
            fontSize: 28,
            color: const Color(0xFFC6A66A),
            fontWeight: FontWeight.w600,
          ),
        ),

        const SizedBox(height: 25),

        Container(
          height: 1,
          width: double.infinity,
          color: const Color(0xFFC6A66A).withOpacity(0.3),
        ),

        const SizedBox(height: 25),

        Text(
          'Descripción',
          style: GoogleFonts.montserrat(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: const Color(0xFF010101),
          ),
        ),

        const SizedBox(height: 10),

        Text(
          producto['descripcion'] ?? 'Sin descripción',
          style: GoogleFonts.montserrat(
            fontSize: 15,
            color: const Color(0xFF77736D),
            height: 1.6,
          ),
        ),

        const SizedBox(height: 40),

        SizedBox(
          width: double.infinity,
          height: 55,
          child: ElevatedButton.icon(
            onPressed: () => _abrirWhatsApp(context),
            icon: const Icon(
              Icons.chat_bubble_outline,
              color: Color(0xFFC6A66A),
            ),
            label: Text(
              'CONSULTAR DISPONIBILIDAD',
              style: GoogleFonts.montserrat(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF010101),
              foregroundColor: const Color(0xFFC6A66A),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: const BorderSide(
                  color: Color(0xFFC6A66A),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRelacionados(BuildContext context) {
    if (producto['categoria_id'] == null) {
      return const SizedBox();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 4,
              height: 24,
              color: const Color(0xFFC6A66A),
            ),
            const SizedBox(width: 12),
            Text(
              'También te puede interesar',
              style: GoogleFonts.cormorantGaramond(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF010101),
              ),
            ),
          ],
        ),

        const SizedBox(height: 20),

        StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('productos')
              .where(
                'categoria_id',
                isEqualTo: producto['categoria_id'],
              )
              .limit(4)
              .snapshots(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const SizedBox();
            }

            final relacionados = snapshot.data!.docs
                .where((doc) {
                  final data = doc.data() as Map<String, dynamic>;

                  return doc.id != producto['id'] &&
                      data['nombre'] != producto['nombre'];
                })
                .toList();

            if (relacionados.isEmpty) {
              return const SizedBox();
            }

            return Wrap(
              spacing: 20,
              runSpacing: 20,
              children: relacionados.map((doc) {
                final prod =
                    doc.data() as Map<String, dynamic>;

                // Conservamos el ID para identificar el producto actual.
                prod['id'] = doc.id;

                return GestureDetector(
                  onTap: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            WebDetalleProducto(producto: prod),
                      ),
                    );
                  },
                  child: Container(
                    width: 220,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.03),
                          blurRadius: 10,
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.stretch,
                      children: [
                        ClipRRect(
                          borderRadius:
                              const BorderRadius.vertical(
                            top: Radius.circular(12),
                          ),
                          child: _construirImagenRelacionado(
                            prod['imagen_url'],
                          ),
                        ),

                        Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              Text(
                                prod['nombre'] ?? '',
                                style:
                                    GoogleFonts.cormorantGaramond(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                formatGs(prod['precio']),
                                style: GoogleFonts.montserrat(
                                  fontSize: 12,
                                  color: const Color(0xFFC6A66A),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }
}
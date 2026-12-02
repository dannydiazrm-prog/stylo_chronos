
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

  static const Color fondo = Color(0xFFF7F5F0);
  static const Color dorado = Color(0xFFC6A66A);
  static const Color negro = Color(0xFF010101);
  static const Color gris = Color(0xFF77736D);

  Widget _imagenVacia({double? height}) {
    return Container(
      width: double.infinity,
      height: height,
      color: fondo,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: dorado.withOpacity(0.5),
                width: 1.5,
              ),
            ),
            child: const Icon(
              Icons.inventory_2_outlined,
              size: 45,
              color: dorado,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'SIN FOTOGRAFÍA',
            style: GoogleFonts.montserrat(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 2,
              color: gris,
            ),
          ),
        ],
      ),
    );
  }

  Widget _construirImagenPrincipal(double alto) {
    final imagenUrl = producto['imagen_url'];

    if (imagenUrl == null || imagenUrl.toString().trim().isEmpty) {
      return _imagenVacia(height: alto);
    }

    return Image.network(
      getOptimizedImageUrl(imagenUrl.toString(), width: 1000),
      fit: BoxFit.contain,
      width: double.infinity,
      height: alto,
      errorBuilder: (context, error, stackTrace) {
        return _imagenVacia(height: alto);
      },
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;

        return Container(
          height: alto,
          color: fondo,
          child: const Center(
            child: CircularProgressIndicator(
              color: dorado,
              strokeWidth: 2,
            ),
          ),
        );
      },
    );
  }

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
          color: fondo,
          child: const Center(
            child: CircularProgressIndicator(
              color: dorado,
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
          'Hola! Estoy interesado en el producto: '
          '${producto['nombre']} (${formatGs(producto['precio'])})',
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
    return LayoutBuilder(
      builder: (context, constraints) {
        final ancho = constraints.maxWidth;

        final bool esEscritorio = ancho >= 1000;
        final bool esTablet = ancho >= 600 && ancho < 1000;

        final double margen = ancho < 400
            ? 16
            : ancho < 600
                ? 20
                : ancho < 1000
                    ? 28
                    : 35;

        final double espacioColumnas = ancho >= 1200 ? 55 : 30;

        return Scaffold(
          backgroundColor: fondo,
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
                  padding: EdgeInsets.symmetric(
                    horizontal: margen,
                    vertical: ancho < 600 ? 20 : 30,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildRuta(),

                      SizedBox(height: ancho < 600 ? 20 : 30),

                      if (esEscritorio)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 5,
                              child: _buildImagen(
                                ancho >= 1200 ? 440 : 380,
                              ),
                            ),
                            SizedBox(width: espacioColumnas),
                            Expanded(
                              flex: 5,
                              child: _buildInfo(context, false),
                            ),
                          ],
                        )
                      else if (esTablet)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 5,
                              child: _buildImagen(340),
                            ),
                            const SizedBox(width: 24),
                            Expanded(
                              flex: 5,
                              child: _buildInfo(context, true),
                            ),
                          ],
                        )
                      else
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildImagen(
                              ancho < 400 ? 280 : 340,
                            ),
                            const SizedBox(height: 25),
                            _buildInfo(context, true),
                          ],
                        ),

                      SizedBox(height: ancho < 600 ? 40 : 60),

                      _buildRelacionados(context, ancho),

                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildRuta() {
    return Row(
      children: [
        Text(
          'Inicio',
          style: GoogleFonts.montserrat(
            fontSize: 12,
            color: gris,
          ),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 8),
          child: Icon(
            Icons.chevron_right,
            size: 14,
            color: dorado,
          ),
        ),
        Text(
          'Catálogo',
          style: GoogleFonts.montserrat(
            fontSize: 12,
            color: gris,
          ),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 8),
          child: Icon(
            Icons.chevron_right,
            size: 14,
            color: dorado,
          ),
        ),
        Expanded(
          child: Text(
            producto['nombre'] ?? '',
            style: GoogleFonts.montserrat(
              fontSize: 12,
              color: dorado,
              fontWeight: FontWeight.bold,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildImagen(double alto) {
    return Container(
      width: double.infinity,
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
      padding: const EdgeInsets.all(16),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(15),
        child: _construirImagenPrincipal(alto),
      ),
    );
  }

  Widget _buildInfo(BuildContext context, bool compacto) {
    final double tamTitulo = compacto ? 34 : 42;
    final double tamPrecio = compacto ? 24 : 28;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 6,
          ),
          decoration: BoxDecoration(
            color: dorado.withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: dorado.withOpacity(0.3),
            ),
          ),
          child: Text(
            'PRODUCTO EXCLUSIVO',
            style: GoogleFonts.montserrat(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: dorado,
              letterSpacing: 1,
            ),
          ),
        ),

        const SizedBox(height: 15),

        Text(
          producto['nombre'] ?? '',
          style: GoogleFonts.cormorantGaramond(
            fontSize: tamTitulo,
            fontWeight: FontWeight.bold,
            color: negro,
            height: 1.1,
          ),
        ),

        const SizedBox(height: 15),

        Text(
          formatGs(producto['precio']),
          style: GoogleFonts.montserrat(
            fontSize: tamPrecio,
            color: dorado,
            fontWeight: FontWeight.w600,
          ),
        ),

        const SizedBox(height: 25),

        Container(
          height: 1,
          width: double.infinity,
          color: dorado.withOpacity(0.3),
        ),

        const SizedBox(height: 25),

        Text(
          'Descripción',
          style: GoogleFonts.montserrat(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: negro,
          ),
        ),

        const SizedBox(height: 10),

        Text(
          producto['descripcion'] ?? 'Sin descripción',
          style: GoogleFonts.montserrat(
            fontSize: 15,
            color: gris,
            height: 1.6,
          ),
        ),

        const SizedBox(height: 30),

        SizedBox(
          width: double.infinity,
          height: 55,
          child: ElevatedButton.icon(
            onPressed: () => _abrirWhatsApp(context),
            icon: const Icon(
              Icons.chat_bubble_outline,
              color: dorado,
            ),
            label: Text(
              'CONSULTAR POR WHATSAPP',
              textAlign: TextAlign.center,
              style: GoogleFonts.montserrat(
                fontSize: compacto ? 11 : 14,
                fontWeight: FontWeight.bold,
                letterSpacing: compacto ? 0.5 : 1,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: negro,
              foregroundColor: dorado,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: const BorderSide(color: dorado),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRelacionados(BuildContext context, double ancho) {
    final categoriaId = producto['categoria_id'];

    if (categoriaId == null) {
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
              color: dorado,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'También te puede interesar',
                style: GoogleFonts.cormorantGaramond(
                  fontSize: ancho < 400 ? 24 : 28,
                  fontWeight: FontWeight.bold,
                  color: negro,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 20),

        StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('productos')
              .where('categoria_id', isEqualTo: categoriaId)
              .snapshots(),
          builder: (context, snapshot) {
            if (!snapshot.hasData || snapshot.hasError) {
              return const SizedBox();
            }

            final productoActualId = producto['id'];
            final nombreActual = producto['nombre'];

            final relacionados = snapshot.data!.docs.where((doc) {
              final data = doc.data() as Map<String, dynamic>;

              if (productoActualId != null) {
                return doc.id != productoActualId;
              }

              return data['nombre'] != nombreActual;
            }).take(4).toList();

            if (relacionados.isEmpty) {
              return const SizedBox();
            }

            final double anchoTarjeta = ancho < 380
                ? (ancho - 32 - 12) / 2
                : ancho < 600
                    ? (ancho - 40 - 16) / 2
                    : ancho < 900
                        ? 200
                        : 220;

            return Wrap(
              spacing: 16,
              runSpacing: 20,
              children: relacionados.map((doc) {
                final prod = Map<String, dynamic>.from(
                  doc.data() as Map<String, dynamic>,
                );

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
                    width: anchoTarjeta,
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
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ClipRRect(
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(12),
                          ),
                          child: _construirImagenRelacionado(
                            prod['imagen_url'],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                prod['nombre'] ?? '',
                                style: GoogleFonts.cormorantGaramond(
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
                                  color: dorado,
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

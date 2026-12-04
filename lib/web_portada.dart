import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:url_launcher/url_launcher.dart';
import 'catalogo_screen.dart';
import 'web_detalle_producto.dart';
import 'utils.dart';

class WebPortada extends StatelessWidget {
  const WebPortada({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isDesktop = screenWidth > 800;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F5F0),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // HEADER
            Container(
              color: const Color(0xFF010101),
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 15),
              child: Center(
                child: Image.asset(
                  'assets/logo.png',
                  height: isDesktop ? 100 : 70,
                  fit: BoxFit.contain,
                ),
              ),
            ),

            Container(
              height: 2,
              color: const Color(0xFFC6A66A),
            ),

            // BANNER
            Image.asset(
              'assets/banner.jpg',
              width: double.infinity,
              fit: BoxFit.fitWidth,
            ),

            SizedBox(height: isDesktop ? 50 : 35),

            // TÍTULO
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  if (isDesktop)
                    Expanded(
                      child: Container(
                        height: 1,
                        color: const Color(0xFFC6A66A),
                      ),
                    ),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Text(
                      'Nuestros productos',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.cormorantGaramond(
                        fontSize: isDesktop ? 42 : 32,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF010101),
                      ),
                    ),
                  ),

                  if (isDesktop)
                    Expanded(
                      child: Container(
                        height: 1,
                        color: const Color(0xFFC6A66A),
                      ),
                    ),
                ],
              ),
            ),

            const SizedBox(height: 35),

            // PRODUCTOS DESTACADOS RESPONSIVE
            LayoutBuilder(
              builder: (context, constraints) {
                final availableWidth = constraints.maxWidth;

                final horizontalPadding =
                    availableWidth < 600 ? 18.0 : 30.0;

                final contentWidth =
                    availableWidth - horizontalPadding * 2;

                final columns = contentWidth < 600
                    ? 1
                    : contentWidth < 950
                        ? 2
                        : 3;

                const spacing = 20.0;

                final cardWidth = columns == 1
                    ? contentWidth
                    : (contentWidth -
                            spacing * (columns - 1)) /
                        columns;

                return Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: horizontalPadding,
                  ),
                  child: StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('productos')
                        .where(
                          'en_dashboard',
                          isEqualTo: true,
                        )
                        .limit(10)
                        .snapshots(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState ==
                          ConnectionState.waiting) {
                        return const Center(
                          child: CircularProgressIndicator(
                            color: Color(0xFFC6A66A),
                          ),
                        );
                      }

                      if (snapshot.hasError) {
                        return const Center(
                          child: Text(
                            'No se pudieron cargar los productos.',
                          ),
                        );
                      }

                      if (!snapshot.hasData ||
                          snapshot.data!.docs.isEmpty) {
                        return const Center(
                          child: Text(
                            'Próximamente nuevos productos',
                          ),
                        );
                      }

                      final docs =
                          snapshot.data!.docs.toList();

                      // RESPETAR EL ORDEN MANUAL DE PORTADA
                      docs.sort((a, b) {
                        final dataA =
                            a.data() as Map<String, dynamic>;
                        final dataB =
                            b.data() as Map<String, dynamic>;

                        final ordenA =
                            dataA['orden_dashboard'] is num
                                ? (dataA['orden_dashboard'] as num)
                                    .toInt()
                                : 9999;

                        final ordenB =
                            dataB['orden_dashboard'] is num
                                ? (dataB['orden_dashboard'] as num)
                                    .toInt()
                                : 9999;

                        return ordenA.compareTo(ordenB);
                      });

                      return Wrap(
                        spacing: spacing,
                        runSpacing: spacing,
                        alignment: WrapAlignment.center,
                        children: docs.map((doc) {
                          final prod = Map<String, dynamic>.from(
                            doc.data() as Map<String, dynamic>,
                          );

                          prod['id'] = doc.id;

                          return _buildTarjeta(
                            context,
                            prod,
                            cardWidth,
                          );
                        }).toList(),
                      );
                    },
                  ),
                );
              },
            ),

            SizedBox(height: isDesktop ? 50 : 40),

            // BOTÓN CATÁLOGO
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          const CatalogoScreen(),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF010101),
                  foregroundColor: const Color(0xFFC6A66A),
                  padding: EdgeInsets.symmetric(
                    horizontal: isDesktop ? 40 : 25,
                    vertical: 20,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                    side: const BorderSide(
                      color: Color(0xFFC6A66A),
                      width: 1.5,
                    ),
                  ),
                ),
                child: Text(
                  'VER CATÁLOGO COMPLETO  ›',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.montserrat(
                    fontSize: isDesktop ? 14 : 12,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
              ),
            ),

            SizedBox(height: isDesktop ? 24 : 16),

            // TIKTOK DESPUÉS DE VER CATÁLOGO COMPLETO
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 900),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: screenWidth < 600 ? 18.0 : 30.0,
                ),
                child: _buildTikTok(),
              ),
            ),

            SizedBox(height: isDesktop ? 60 : 45),

            // FOOTER
            Container(
              color: const Color(0xFF010101),
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                vertical: 50,
                horizontal: 15,
              ),
              child: Column(
                children: [
                  Image.asset(
                    'assets/logo2.png',
                    height: 80,
                    fit: BoxFit.contain,
                  ),

                  const SizedBox(height: 25),

                  Text(
                    'ESTILO · CALIDAD · DISTINCIÓN',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.montserrat(
                      color: Colors.white,
                      letterSpacing: 3,
                      fontSize: 11,
                    ),
                  ),

                  const SizedBox(height: 30),

                  Text(
                    'Desarrollado por JPLABS',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.montserrat(
                      color: const Color(0xFFC6A66A),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  
Widget _buildTikTok() {
  const urlTikTok = 'https://www.tiktok.com/@stylochronos.import';

  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 30),
    child: LayoutBuilder(
      builder: (context, constraints) {
        final compacto = constraints.maxWidth < 450;

        return Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(
            horizontal: compacto ? 16 : 28,
            vertical: compacto ? 18 : 22,
          ),
          decoration: BoxDecoration(
            color: const Color(0xFFEDE0CF),
            borderRadius: BorderRadius.circular(28),
          ),
          child: Row(
            children: [
              Container(
                width: compacto ? 44 : 54,
                height: compacto ? 44 : 54,
                decoration: const BoxDecoration(
                  color: Color(0xFF080808),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.music_note,
                  color: Colors.white,
                  size: 30,
                ),
              ),

              SizedBox(width: compacto ? 12 : 20),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Seguinos en TikTok',
                      style: GoogleFonts.cormorantGaramond(
                        fontSize: compacto ? 19 : 25,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF171512),
                      ),
                    ),
                    Text(
                      'Contenido, novedades y mucho más',
                      style: GoogleFonts.montserrat(
                        fontSize: compacto ? 9 : 12,
                        color: const Color(0xFF65594C),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 8),

              InkWell(
                borderRadius: BorderRadius.circular(30),
                onTap: () async {
                  final uri = Uri.parse(urlTikTok);

                  try {
                    final abierto = await launchUrl(
                      uri,
                      mode: LaunchMode.platformDefault,
                    );

                    if (!abierto && context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'No se pudo abrir TikTok. Intentá nuevamente.',
                          ),
                        ),
                      );
                    }
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Error al abrir TikTok.'),
                        ),
                      );
                    }
                  }
                },
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: compacto ? 10 : 18,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: const Color(0xFF171512),
                    ),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        compacto ? 'TikTok' : '@stylochronos.import',
                        style: GoogleFonts.montserrat(
                          fontSize: compacto ? 9 : 11,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF171512),
                        ),
                      ),
                      const SizedBox(width: 5),
                      const Icon(
                        Icons.arrow_outward,
                        size: 14,
                        color: Color(0xFF171512),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    ),
  );
}


  // TARJETA RESPONSIVE
  Widget _buildTarjeta(
    BuildContext context,
    Map<String, dynamic> prod,
    double width,
  ) {
    final imagenUrl = prod['imagen_url'];

    return SizedBox(
      width: width,
      height: 160,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          children: [
            // IMAGEN
            SizedBox(
              width: width * 0.38,
              height: double.infinity,
              child: ClipRRect(
                borderRadius: const BorderRadius.horizontal(
                  left: Radius.circular(12),
                ),
                child: Container(
                  color: const Color(0xFFF7F5F0),
                  child: imagenUrl == null ||
                          imagenUrl.toString().trim().isEmpty
                      ? _imagenVacia()
                      : Image.network(
                          getOptimizedImageUrl(
                            imagenUrl.toString(),
                            width: 400,
                          ),
                          fit: BoxFit.contain,
                          errorBuilder: (
                            context,
                            error,
                            stackTrace,
                          ) {
                            return _imagenVacia();
                          },
                          loadingBuilder: (
                            context,
                            child,
                            loadingProgress,
                          ) {
                            if (loadingProgress == null) {
                              return child;
                            }

                            return const Center(
                              child: CircularProgressIndicator(
                                color: Color(0xFFC6A66A),
                                strokeWidth: 2,
                              ),
                            );
                          },
                        ),
                ),
              ),
            ),

            // INFORMACIÓN
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      prod['nombre'] ?? '',
                      style: GoogleFonts.cormorantGaramond(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF010101),
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),

                    const SizedBox(height: 5),

                    Text(
                      formatGs(prod['precio']),
                      style: GoogleFonts.montserrat(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF171717),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),

                    const Spacer(),

                    SizedBox(
                      height: 32,
                      child: OutlinedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  WebDetalleProducto(
                                producto: prod,
                              ),
                            ),
                          );
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor:
                              const Color(0xFFC6A66A),
                          side: const BorderSide(
                            color: Color(0xFFC6A66A),
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                          ),
                          minimumSize: const Size(0, 32),
                        ),
                        child: const FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            'Ver producto →',
                            style: TextStyle(fontSize: 12),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // PLACEHOLDER DE IMAGEN
  Widget _imagenVacia() {
    return const Center(
      child: Icon(
        Icons.watch_outlined,
        size: 35,
        color: Color(0xFFC6A66A),
      ),
    );
  }
}

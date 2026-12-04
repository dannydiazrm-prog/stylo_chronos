
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:url_launcher/url_launcher.dart';
import 'utils.dart';
import 'catalogo_screen.dart';

class WebDetalleProducto extends StatefulWidget {
  final Map<String, dynamic> producto;

  const WebDetalleProducto({
    super.key,
    required this.producto,
  });

  @override
  State<WebDetalleProducto> createState() => _WebDetalleProductoState();
}

class _WebDetalleProductoState extends State<WebDetalleProducto> {
  static const Color fondo = Color(0xFFF7F5F0);
  static const Color dorado = Color(0xFFC6A66A);
  static const Color negro = Color(0xFF010101);
  static const Color gris = Color(0xFF77736D);

  final PageController _pageController = PageController();
  Timer? _timer;

  late List<Map<String, dynamic>> _imagenes;

  int _indiceImagen = 0;
  bool _carruselPausado = false;

  Map<String, dynamic> get producto => widget.producto;

  @override
  void initState() {
    super.initState();
    _prepararImagenes();
    _iniciarCarrusel();
  }

  void _prepararImagenes() {
    final lista = producto['imagenes'];

    if (lista is List && lista.isNotEmpty) {
      _imagenes = lista
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .where((item) =>
              item['url'] != null &&
              item['url'].toString().trim().isNotEmpty)
          .take(5)
          .toList();
    } else {
      _imagenes = [];
    }

    // Compatibilidad con productos antiguos.
    if (_imagenes.isEmpty) {
      final imagenAnterior = producto['imagen_url'];

      if (imagenAnterior != null &&
          imagenAnterior.toString().trim().isNotEmpty) {
        _imagenes.add({
          'url': imagenAnterior.toString(),
          'color': null,
        });
      }
    }
  }

  void _iniciarCarrusel() {
    if (_imagenes.length <= 1) return;

    _timer = Timer.periodic(
      const Duration(seconds: 2),
      (timer) {
        if (!mounted || _carruselPausado) return;

        final siguiente = (_indiceImagen + 1) % _imagenes.length;

        _pageController.animateToPage(
          siguiente,
          duration: const Duration(milliseconds: 450),
          curve: Curves.easeInOut,
        );
      },
    );
  }

  void _pausarCarrusel() {
    if (_carruselPausado) return;

    setState(() {
      _carruselPausado = true;
    });

    _timer?.cancel();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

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

  Widget _construirImagenPrincipal(
    dynamic imagenUrl,
    double alto,
  ) {
    if (imagenUrl == null ||
        imagenUrl.toString().trim().isEmpty) {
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

  Widget _construirImagenRelacionado(
    dynamic imagenUrl, {
    required double alto,
  }) {
    if (imagenUrl == null ||
        imagenUrl.toString().trim().isEmpty) {
      return _imagenVacia(height: alto);
    }

    return Image.network(
      getOptimizedImageUrl(imagenUrl.toString(), width: 400),
      height: alto,
      width: double.infinity,
      fit: BoxFit.contain,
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

  Widget _buildCarrusel(double alto) {
    if (_imagenes.isEmpty) {
      return _imagenVacia(height: alto);
    }

    return Column(
      children: [
        Listener(
          onPointerDown: (_) => _pausarCarrusel(),
          child: SizedBox(
            height: alto,
            child: Stack(
              children: [
                PageView.builder(
                  controller: _pageController,
                  itemCount: _imagenes.length,
                  onPageChanged: (index) {
                    setState(() {
                      _indiceImagen = index;
                    });
                  },
                  itemBuilder: (context, index) {
                    final imagen = _imagenes[index];

                    return _construirImagenPrincipal(
                      imagen['url'],
                      alto,
                    );
                  },
                ),

                if (_imagenes.length > 1) ...[
                  Positioned(
                    left: 8,
                    top: 0,
                    bottom: 0,
                    child: Center(
                      child: _botonCarrusel(
                        icono: Icons.chevron_left,
                        onPressed: () {
                          _pausarCarrusel();

                          final anterior =
                              (_indiceImagen - 1 + _imagenes.length) %
                                  _imagenes.length;

                          _pageController.animateToPage(
                            anterior,
                            duration:
                                const Duration(milliseconds: 350),
                            curve: Curves.easeInOut,
                          );
                        },
                      ),
                    ),
                  ),
                  Positioned(
                    right: 8,
                    top: 0,
                    bottom: 0,
                    child: Center(
                      child: _botonCarrusel(
                        icono: Icons.chevron_right,
                        onPressed: () {
                          _pausarCarrusel();

                          final siguiente =
                              (_indiceImagen + 1) % _imagenes.length;

                          _pageController.animateToPage(
                            siguiente,
                            duration:
                                const Duration(milliseconds: 350),
                            curve: Curves.easeInOut,
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),

        if (_imagenes.length > 1) ...[
          const SizedBox(height: 15),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              _imagenes.length,
              (index) {
                final seleccionado = index == _indiceImagen;

                return GestureDetector(
                  onTap: () {
                    _pausarCarrusel();

                    _pageController.animateToPage(
                      index,
                      duration: const Duration(milliseconds: 350),
                      curve: Curves.easeInOut,
                    );
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: seleccionado ? 22 : 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: seleccionado ? dorado : dorado.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                );
              },
            ),
          ),
        ],

        if (_coloresDisponibles.isNotEmpty) ...[
          const SizedBox(height: 16),
          _buildSelectorColores(),
        ],
      ],
    );
  }

  // Colores visuales para las variantes asignadas a cada fotografía.
  static const Map<String, Color> _paletaColores = {
    'blanco': Color(0xFFF5F5F2),
    'negro': Color(0xFF171717),
    'rojo': Color(0xFFC62828),
    'azul': Color(0xFF2463A6),
    'azul marino': Color(0xFF172B4D),
    'celeste': Color(0xFF81C9E8),
    'verde': Color(0xFF398653),
    'verde oscuro': Color(0xFF24543A),
    'rosa': Color(0xFFE7A4B5),
    'rosado': Color(0xFFE7A4B5),
    'gris': Color(0xFF929292),
    'plateado': Color(0xFFC0C0C0),
    'dorado': Color(0xFFC6A66A),
    'amarillo': Color(0xFFF2D34F),
    'naranja': Color(0xFFE58A35),
    'marrón': Color(0xFF795548),
    'marron': Color(0xFF795548),
    'beige': Color(0xFFD8C5A5),
    'violeta': Color(0xFF8055A5),
    'bordó': Color(0xFF702638),
    'bordo': Color(0xFF702638),
  };

  List<String> get _coloresDisponibles {
    final colores = <String>[];

    for (final imagen in _imagenes) {
      final valor = imagen['color']?.toString().trim() ?? '';
      if (valor.isNotEmpty &&
          !colores.any((color) => color.toLowerCase() == valor.toLowerCase())) {
        colores.add(valor);
      }
    }

    return colores;
  }

  Color _obtenerColorMuestra(String nombre) {
    return _paletaColores[nombre.trim().toLowerCase()] ??
        const Color(0xFFB8AFA3);
  }

  Widget _buildSelectorColores() {
    final colorActual = _imagenes[_indiceImagen]['color']?.toString();

    return Column(
      children: [
        Text(
          'ELEGÍ UN COLOR',
          style: GoogleFonts.montserrat(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.5,
            color: gris,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 10,
          runSpacing: 10,
          children: _coloresDisponibles.map((nombre) {
            final seleccionado = colorActual != null &&
                colorActual.toLowerCase() == nombre.toLowerCase();

            return Tooltip(
              message: nombre,
              child: GestureDetector(
                onTap: () {
                  _pausarCarrusel();

                  final indice = _imagenes.indexWhere((imagen) {
                    final color = imagen['color']?.toString() ?? '';
                    return color.toLowerCase() == nombre.toLowerCase();
                  });

                  if (indice >= 0) {
                    _pageController.animateToPage(
                      indice,
                      duration: const Duration(milliseconds: 350),
                      curve: Curves.easeInOut,
                    );
                  }
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 27,
                  height: 27,
                  decoration: BoxDecoration(
                    color: _obtenerColorMuestra(nombre),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: seleccionado ? dorado : Colors.black12,
                      width: seleccionado ? 2.5 : 1,
                    ),
                    boxShadow: seleccionado
                        ? [
                            BoxShadow(
                              color: dorado.withOpacity(0.25),
                              blurRadius: 5,
                              spreadRadius: 1,
                            ),
                          ]
                        : null,
                  ),
                  child: seleccionado
                      ? Icon(
                          Icons.check,
                          size: 16,
                          color: nombre.toLowerCase() == 'blanco' ||
                                  nombre.toLowerCase() == 'amarillo' ||
                                  nombre.toLowerCase() == 'beige'
                              ? negro
                              : Colors.white,
                        )
                      : null,
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _botonCarrusel({
    required IconData icono,
    required VoidCallback onPressed,
  }) {
    return Material(
      color: Colors.white.withOpacity(0.9),
      shape: const CircleBorder(),
      elevation: 2,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onPressed,
        child: SizedBox(
          width: 36,
          height: 36,
          child: Icon(
            icono,
            color: negro,
            size: 22,
          ),
        ),
      ),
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
                            const SizedBox(width: 40),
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

                      const SizedBox(height: 35),

                      _buildVolverCatalogo(context),

                      const SizedBox(height: 40),

                      _buildFooter(ancho),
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
        child: _buildCarrusel(alto),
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

  // PRODUCTOS RELACIONADOS EN CUADRÍCULA RESPONSIVE
  Widget _buildRelacionados(BuildContext context, double ancho) {
    final categoriaId = producto['categoria_id'];

    if (categoriaId == null) {
      return const SizedBox();
    }

    final int columnas = ancho < 600
        ? 2
        : ancho < 1000
            ? 3
            : 4;

    final double altoImagen = ancho < 600
        ? 125
        : ancho < 1000
            ? 145
            : 155;

    final double proporcion = ancho < 600
        ? 0.78
        : ancho < 1000
            ? 0.88
            : 0.95;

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

        const SizedBox(height: 22),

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

            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: relacionados.length,
              gridDelegate:
                  SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: columnas,
                crossAxisSpacing: 16,
                mainAxisSpacing: 18,
                childAspectRatio: proporcion,
              ),
              itemBuilder: (context, index) {
                final doc = relacionados[index];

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
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.035),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(14),
                            ),
                            child: _construirImagenRelacionado(
                              (prod['imagenes'] is List &&
                                      (prod['imagenes'] as List).isNotEmpty)
                                  ? (prod['imagenes'][0] is Map
                                      ? prod['imagenes'][0]['url']
                                      : prod['imagen_url'])
                                  : prod['imagen_url'],
                              alto: altoImagen,
                            ),
                          ),
                        ),

                        Padding(
                          padding: const EdgeInsets.fromLTRB(
                            10,
                            9,
                            10,
                            12,
                          ),
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                prod['nombre'] ?? '',
                                style:
                                    GoogleFonts.cormorantGaramond(
                                  fontSize: ancho < 600 ? 16 : 19,
                                  fontWeight: FontWeight.bold,
                                  color: negro,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 3),
                              Text(
                                formatGs(prod['precio']),
                                style: GoogleFonts.montserrat(
                                  fontSize: ancho < 600 ? 10 : 12,
                                  color: dorado,
                                  fontWeight: FontWeight.bold,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ],
    );
  }

  // ACCESO PARA VOLVER AL CATÁLOGO
  Widget _buildVolverCatalogo(BuildContext context) {
    return Column(
      children: [
        Text(
          '¿Buscás algo diferente?',
          textAlign: TextAlign.center,
          style: GoogleFonts.cormorantGaramond(
            fontSize: 30,
            fontWeight: FontWeight.bold,
            color: negro,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Descubrí todos los productos disponibles en nuestro catálogo.',
          textAlign: TextAlign.center,
          style: GoogleFonts.montserrat(
            fontSize: 13,
            color: gris,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 22),
        Center(
          child: ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const CatalogoScreen(),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: negro,
              foregroundColor: dorado,
              side: const BorderSide(color: dorado),
              padding: const EdgeInsets.symmetric(
                horizontal: 28,
                vertical: 16,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
              ),
            ),
            child: Text(
              'VER CATÁLOGO COMPLETO',
              style: GoogleFonts.montserrat(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // FOOTER
  Widget _buildFooter(double ancho) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        vertical: 40,
        horizontal: 15,
      ),
      decoration: const BoxDecoration(
        color: negro,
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
        ],
      ),
    );
  }
}


import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'web_detalle_producto.dart';
import 'utils.dart';

class CatalogoScreen extends StatefulWidget {
  const CatalogoScreen({super.key});

  @override
  State<CatalogoScreen> createState() => _CatalogoScreenState();
}

class _CatalogoScreenState extends State<CatalogoScreen> {
  String _busqueda = '';
  String _ordenPrecio = 'ninguno';
  String? _categoriaSeleccionadaId;
  int _paginaActual = 0;

  final int _itemsPorPagina = 12;

  // OBTENER LA PRIMERA IMAGEN DEL PRODUCTO
  // Compatible con el nuevo formato "imagenes" y el antiguo "imagen_url".
  String _obtenerImagenProducto(Map<String, dynamic> producto) {
    final imagenes = producto['imagenes'];

    if (imagenes is List && imagenes.isNotEmpty) {
      for (final imagen in imagenes) {
        if (imagen is Map) {
          final url = imagen['url']?.toString().trim() ?? '';

          if (url.isNotEmpty) {
            return url;
          }
        }
      }
    }

    return producto['imagen_url']?.toString().trim() ?? '';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F5F0),
      appBar: AppBar(
        title: Text(
          'Catálogo Completo',
          style: GoogleFonts.cormorantGaramond(
            fontSize: 26,
            fontWeight: FontWeight.bold,
            color: const Color(0xFFC6A66A),
            letterSpacing: 1,
          ),
        ),
      ),
      body: Column(
        children: [
          // FILTROS RESPONSIVE
          LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final isSmall = width < 500;

              return Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: isSmall ? 15 : 25,
                  vertical: 18,
                ),
                child: Column(
                  children: [
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      alignment: WrapAlignment.center,
                      children: [
                        SizedBox(
                          width: isSmall
                              ? width - 30
                              : width > 1000
                                  ? 420
                                  : width * 0.55,
                          child: Container(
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
                            child: TextField(
                              onChanged: (val) {
                                setState(() {
                                  _busqueda = val;
                                  _paginaActual = 0;
                                });
                              },
                              style: GoogleFonts.montserrat(
                                fontSize: 13,
                              ),
                              decoration: InputDecoration(
                                hintText: 'Buscar por nombre...',
                                hintStyle: GoogleFonts.montserrat(
                                  fontSize: 13,
                                  color: const Color(0xFF999999),
                                ),
                                prefixIcon: const Icon(
                                  Icons.search,
                                  color: Color(0xFFC6A66A),
                                ),
                                border: InputBorder.none,
                                contentPadding:
                                    const EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                              ),
                            ),
                          ),
                        ),

                        SizedBox(
                          width: isSmall ? width - 30 : 210,
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: DropdownButtonFormField<String>(
                              value: _ordenPrecio,
                              isExpanded: true,
                              decoration: const InputDecoration(
                                border: InputBorder.none,
                                contentPadding: EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 5,
                                ),
                                prefixIcon: Icon(
                                  Icons.sort,
                                  color: Color(0xFFC6A66A),
                                  size: 20,
                                ),
                              ),
                              style: GoogleFonts.montserrat(
                                fontSize: 12,
                                color: const Color(0xFF171717),
                              ),
                              items: const [
                                DropdownMenuItem(
                                  value: 'ninguno',
                                  child: Text('Relevancia'),
                                ),
                                DropdownMenuItem(
                                  value: 'asc',
                                  child: Text('Menor precio'),
                                ),
                                DropdownMenuItem(
                                  value: 'desc',
                                  child: Text('Mayor precio'),
                                ),
                              ],
                              onChanged: (val) {
                                if (val != null) {
                                  setState(() {
                                    _ordenPrecio = val;
                                    _paginaActual = 0;
                                  });
                                }
                              },
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 18),

                    // CATEGORÍAS
                    StreamBuilder<QuerySnapshot>(
                      stream: FirebaseFirestore.instance
                          .collection('categorias')
                          .orderBy('orden')
                          .snapshots(),
                      builder: (context, snapshot) {
                        if (!snapshot.hasData || snapshot.hasError) {
                          return const SizedBox();
                        }

                        final categorias = snapshot.data!.docs;

                        return SizedBox(
                          height: 42,
                          child: ListView(
                            scrollDirection: Axis.horizontal,
                            children: [
                              _buildChipCategoria('Todos', null),
                              ...categorias.map((cat) {
                                final data = cat.data()
                                    as Map<String, dynamic>;

                                return _buildChipCategoria(
                                  data['nombre']?.toString() ?? '',
                                  cat.id,
                                );
                              }),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                ),
              );
            },
          ),

          // PRODUCTOS
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('productos')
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
                  return Center(
                    child: Text(
                      'Error al cargar productos',
                      style: GoogleFonts.montserrat(),
                    ),
                  );
                }

                if (!snapshot.hasData) {
                  return const Center(
                    child: Text('No hay productos'),
                  );
                }

                // OBTENER PRODUCTOS
                List<Map<String, dynamic>> todos =
                    snapshot.data!.docs.map((doc) {
                  final producto = Map<String, dynamic>.from(
                    doc.data() as Map<String, dynamic>,
                  );

                  producto['id'] = doc.id;

                  return producto;
                }).toList();

                // FILTRO POR CATEGORÍA
                if (_categoriaSeleccionadaId != null) {
                  todos = todos.where((p) {
                    return p['categoria_id'] ==
                        _categoriaSeleccionadaId;
                  }).toList();
                }

                // BÚSQUEDA
                if (_busqueda.trim().isNotEmpty) {
                  todos = todos.where((p) {
                    return (p['nombre'] ?? '')
                        .toString()
                        .toLowerCase()
                        .contains(_busqueda.trim().toLowerCase());
                  }).toList();
                }

                // ORDENAMIENTO
                if (_ordenPrecio == 'ninguno') {
                  // Destacados primero y luego fecha más reciente.
                  todos.sort((a, b) {
                    final destacadoA =
                        a['en_dashboard'] == true;
                    final destacadoB =
                        b['en_dashboard'] == true;

                    if (destacadoA != destacadoB) {
                      return destacadoA ? -1 : 1;
                    }

                    final fechaA = a['fecha'] is Timestamp
                        ? (a['fecha'] as Timestamp)
                            .millisecondsSinceEpoch
                        : 0;

                    final fechaB = b['fecha'] is Timestamp
                        ? (b['fecha'] as Timestamp)
                            .millisecondsSinceEpoch
                        : 0;

                    return fechaB.compareTo(fechaA);
                  });
                } else if (_ordenPrecio == 'asc') {
                  todos.sort((a, b) {
                    final precioA =
                        (a['precio'] as num?)?.toDouble() ?? 0;
                    final precioB =
                        (b['precio'] as num?)?.toDouble() ?? 0;

                    return precioA.compareTo(precioB);
                  });
                } else if (_ordenPrecio == 'desc') {
                  todos.sort((a, b) {
                    final precioA =
                        (a['precio'] as num?)?.toDouble() ?? 0;
                    final precioB =
                        (b['precio'] as num?)?.toDouble() ?? 0;

                    return precioB.compareTo(precioA);
                  });
                }

                // PAGINACIÓN
                final totalPaginas =
                    (todos.length / _itemsPorPagina).ceil();

                // Evitar quedar en una página inexistente
                if (totalPaginas > 0 &&
                    _paginaActual >= totalPaginas) {
                  _paginaActual = totalPaginas - 1;
                }

                final inicio =
                    _paginaActual * _itemsPorPagina;

                final fin = (inicio + _itemsPorPagina < todos.length)
                    ? inicio + _itemsPorPagina
                    : todos.length;

                final productosPagina = inicio < todos.length
                    ? todos.sublist(inicio, fin)
                    : <Map<String, dynamic>>[];

                if (productosPagina.isEmpty) {
                  return Center(
                    child: Text(
                      'No se encontraron productos',
                      style: GoogleFonts.montserrat(
                        color: const Color(0xFF77736D),
                      ),
                    ),
                  );
                }

                return LayoutBuilder(
                  builder: (context, constraints) {
                    final width = constraints.maxWidth;

                    // COLUMNAS SEGÚN EL ESPACIO REAL
                    final columnas = width >= 1200
                        ? 4
                        : width >= 800
                            ? 3
                            : 2;

                    final horizontalPadding =
                        width < 500 ? 12.0 : 22.0;

                    return Column(
                      children: [
                        Expanded(
                          child: GridView.builder(
                            padding: EdgeInsets.fromLTRB(
                              horizontalPadding,
                              5,
                              horizontalPadding,
                              20,
                            ),
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: columnas,
                              crossAxisSpacing: width < 500 ? 10 : 18,
                              mainAxisSpacing: width < 500 ? 12 : 18,
                              childAspectRatio: width < 500
                                  ? 0.72
                                  : 0.75,
                            ),
                            itemCount: productosPagina.length,
                            itemBuilder: (context, index) {
                              final prod = productosPagina[index];

                              return GestureDetector(
                                onTap: () {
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
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius:
                                        BorderRadius.circular(16),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black
                                            .withOpacity(0.04),
                                        blurRadius: 10,
                                        offset: const Offset(0, 3),
                                      ),
                                    ],
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      // IMAGEN
                                      Expanded(
                                        child: ClipRRect(
                                          borderRadius:
                                              const BorderRadius.vertical(
                                            top: Radius.circular(16),
                                          ),
                                          child: _buildImagenProducto(
                                            prod,
                                          ),
                                        ),
                                      ),

                                      // INFORMACIÓN
                                      Padding(
                                        padding: EdgeInsets.all(
                                          width < 500 ? 9 : 12,
                                        ),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              prod['nombre'] ?? '',
                                              style: GoogleFonts
                                                  .cormorantGaramond(
                                                fontSize:
                                                    width < 500 ? 17 : 19,
                                                fontWeight:
                                                    FontWeight.bold,
                                              ),
                                              maxLines: 1,
                                              overflow:
                                                  TextOverflow.ellipsis,
                                            ),

                                            const SizedBox(height: 4),

                                            Text(
                                              formatGs(prod['precio']),
                                              style: GoogleFonts.montserrat(
                                                fontSize:
                                                    width < 500 ? 11 : 12,
                                                color: const Color(
                                                  0xFFC6A66A,
                                                ),
                                                fontWeight:
                                                    FontWeight.bold,
                                              ),
                                              maxLines: 1,
                                              overflow:
                                                  TextOverflow.ellipsis,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),

                        // PAGINACIÓN
                        if (totalPaginas > 1)
                          Padding(
                            padding: const EdgeInsets.only(
                              top: 8,
                              bottom: 15,
                            ),
                            child: Row(
                              mainAxisAlignment:
                                  MainAxisAlignment.center,
                              children: [
                                IconButton(
                                  icon: const Icon(
                                    Icons.arrow_back_ios,
                                    size: 16,
                                    color: Color(0xFFC6A66A),
                                  ),
                                  onPressed: _paginaActual > 0
                                      ? () {
                                          setState(() {
                                            _paginaActual--;
                                          });
                                        }
                                      : null,
                                ),

                                Text(
                                  'Página ${_paginaActual + 1} de $totalPaginas',
                                  style: GoogleFonts.montserrat(
                                    fontSize: 12,
                                    color: const Color(0xFF77736D),
                                  ),
                                ),

                                IconButton(
                                  icon: const Icon(
                                    Icons.arrow_forward_ios,
                                    size: 16,
                                    color: Color(0xFFC6A66A),
                                  ),
                                  onPressed:
                                      _paginaActual < totalPaginas - 1
                                          ? () {
                                              setState(() {
                                                _paginaActual++;
                                              });
                                            }
                                          : null,
                                ),
                              ],
                            ),
                          ),
                      ],
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // IMAGEN DEL PRODUCTO
  Widget _buildImagenProducto(
    Map<String, dynamic> producto,
  ) {
    final imagenUrl = _obtenerImagenProducto(producto);

    if (imagenUrl.isEmpty) {
      return _buildImagenVacia();
    }

    return Image.network(
      getOptimizedImageUrl(imagenUrl, width: 600),
      width: double.infinity,
      fit: BoxFit.contain,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) {
          return child;
        }

        return Container(
          color: const Color(0xFFF7F5F0),
          child: const Center(
            child: SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Color(0xFFC6A66A),
              ),
            ),
          ),
        );
      },
      errorBuilder: (context, error, stackTrace) {
        return _buildImagenVacia();
      },
    );
  }

  // PLACEHOLDER
  Widget _buildImagenVacia() {
    return Container(
      width: double.infinity,
      color: const Color(0xFFF7F5F0),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.watch_outlined,
              size: 38,
              color: const Color(0xFFC6A66A).withOpacity(0.65),
            ),
            const SizedBox(height: 8),
            Text(
              'STYLO',
              style: GoogleFonts.montserrat(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                letterSpacing: 3,
                color: const Color(0xFFC6A66A),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // CATEGORÍAS
  Widget _buildChipCategoria(
    String nombre,
    String? id,
  ) {
    final isSelected = _categoriaSeleccionadaId == id;

    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: ChoiceChip(
        label: Text(
          nombre,
          style: GoogleFonts.montserrat(
            fontSize: 13,
            fontWeight:
                isSelected ? FontWeight.bold : FontWeight.normal,
            color: isSelected
                ? const Color(0xFFC6A66A)
                : const Color(0xFF77736D),
          ),
        ),
        selected: isSelected,
        selectedColor: const Color(0xFF111111),
        backgroundColor: Colors.white,
        side: BorderSide(
          color: isSelected
              ? const Color(0xFFC6A66A)
              : Colors.black12,
        ),
        showCheckmark: false,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        onSelected: (selected) {
          setState(() {
            _categoriaSeleccionadaId =
                selected ? id : null;
            _paginaActual = 0;
          });
        },
      ),
    );
  }
}


import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'utils.dart';
import 'widgets/glass_app_bar.dart';

class OrdenarPortadaScreen extends StatefulWidget {
  const OrdenarPortadaScreen({super.key});

  @override
  State<OrdenarPortadaScreen> createState() =>
      _OrdenarPortadaScreenState();
}

class _OrdenarPortadaScreenState extends State<OrdenarPortadaScreen> {
  late Future<List<Map<String, dynamic>>> _futureProductos;
  List<Map<String, dynamic>> _productos = [];

  bool _cambiosPendientes = false;
  bool _guardando = false;

  @override
  void initState() {
    super.initState();
    _futureProductos = _cargarProductos();
  }

  Future<List<Map<String, dynamic>>> _cargarProductos() async {
    final snapshot = await FirebaseFirestore.instance
        .collection('productos')
        .where('en_dashboard', isEqualTo: true)
        .get();

    final productos = snapshot.docs.map((doc) {
      final data = doc.data();
      data['id'] = doc.id;
      return data;
    }).toList();

    productos.sort((a, b) {
      final ordenA = a['orden_dashboard'] is num
          ? (a['orden_dashboard'] as num).toDouble()
          : double.maxFinite;

      final ordenB = b['orden_dashboard'] is num
          ? (b['orden_dashboard'] as num).toDouble()
          : double.maxFinite;

      return ordenA.compareTo(ordenB);
    });

    _productos = productos;
    return productos;
  }

  void _reordenar(int oldIndex, int newIndex) {
    setState(() {
      if (newIndex > oldIndex) {
        newIndex -= 1;
      }

      final producto = _productos.removeAt(oldIndex);
      _productos.insert(newIndex, producto);

      _cambiosPendientes = true;
    });
  }

  Future<void> _guardarOrden() async {
    if (_guardando || !_cambiosPendientes) return;

    setState(() {
      _guardando = true;
    });

    try {
      final firestore = FirebaseFirestore.instance;
      final batch = firestore.batch();

      for (int i = 0; i < _productos.length; i++) {
        final id = _productos[i]['id'];

        final referencia = firestore
            .collection('productos')
            .doc(id);

        batch.update(referencia, {
          'orden_dashboard': i + 1,
        });
      }

      await batch.commit();

      if (!mounted) return;

      setState(() {
        _cambiosPendientes = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Orden de portada guardado correctamente',
            style: GoogleFonts.montserrat(),
          ),
          backgroundColor: const Color(0xFF252525),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'No se pudo guardar el orden: $e',
            style: GoogleFonts.montserrat(),
          ),
          backgroundColor: Colors.red.shade800,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _guardando = false;
        });
      }
    }
  }

  Widget _imagenVacia() {
    return Container(
      color: const Color(0xFFF7F5F0),
      child: const Center(
        child: Icon(
          Icons.watch_outlined,
          size: 30,
          color: Color(0xFFC6A66A),
        ),
      ),
    );
  }

  Widget _construirImagen(dynamic imagenUrl) {
    if (imagenUrl == null || imagenUrl.toString().trim().isEmpty) {
      return _imagenVacia();
    }

    return Image.network(
      getOptimizedImageUrl(imagenUrl.toString(), width: 200),
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) {
        return _imagenVacia();
      },
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;

        return Container(
          color: const Color(0xFFF7F5F0),
          child: const Center(
            child: SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Color(0xFFC6A66A),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F5F0),
      extendBodyBehindAppBar: true,
      appBar: GlassAppBar(
        title: Text(
          'Ordenar portada',
          style: GoogleFonts.cormorantGaramond(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: const Color(0xFFC6A66A),
            letterSpacing: 1,
          ),
        ),
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _futureProductos,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                color: Color(0xFFC6A66A),
              ),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(25),
                child: Text(
                  'No se pudieron cargar los productos:\n${snapshot.error}',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.montserrat(),
                ),
              ),
            );
          }

          if (_productos.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(30),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.photo_library_outlined,
                      size: 55,
                      color: Color(0xFFC6A66A),
                    ),
                    const SizedBox(height: 15),
                    Text(
                      'Todavía no hay productos destacados',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.cormorantGaramond(
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Activá "Mostrar en portada" en el formulario de un producto para agregarlo aquí.',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.montserrat(
                        fontSize: 12,
                        color: const Color(0xFF77736D),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          return Column(
            children: [
              Padding(
                padding: EdgeInsets.only(
                  top: kToolbarHeight +
                      MediaQuery.of(context).padding.top +
                      15,
                  left: 20,
                  right: 20,
                  bottom: 12,
                ),
                child: Column(
                  children: [
                    Text(
                      'Organizá los productos que aparecen en la portada.',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.montserrat(
                        fontSize: 12,
                        color: const Color(0xFF77736D),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${_productos.length} de 10 productos destacados',
                      style: GoogleFonts.montserrat(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFFC6A66A),
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      'Mantené presionado el icono de arrastre para cambiar la posición.',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.montserrat(
                        fontSize: 10,
                        color: const Color(0xFF77736D),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ReorderableListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 5, 16, 20),
                  itemCount: _productos.length,
                  onReorder: _reordenar,
                  itemBuilder: (context, index) {
                    final producto = _productos[index];

                    return Container(
                      key: ValueKey(producto['id']),
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(15),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.035),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 7,
                        ),
                        leading: SizedBox(
                          width: 62,
                          height: 62,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: _construirImagen(
                              producto['imagen_url'],
                            ),
                          ),
                        ),
                        title: Text(
                          producto['nombre']?.toString() ?? 'Sin nombre',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.cormorantGaramond(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF171717),
                          ),
                        ),
                        subtitle: Text(
                          'Posición ${index + 1}',
                          style: GoogleFonts.montserrat(
                            fontSize: 11,
                            color: const Color(0xFFC6A66A),
                          ),
                        ),
                        trailing: const Icon(
                          Icons.drag_handle,
                          color: Color(0xFFC6A66A),
                          size: 27,
                        ),
                      ),
                    );
                  },
                ),
              ),
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 15),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _cambiosPendientes && !_guardando
                          ? _guardarOrden
                          : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFC6A66A),
                        foregroundColor: Colors.white,
                        disabledBackgroundColor:
                            const Color(0xFFC6A66A).withOpacity(0.35),
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      icon: _guardando
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.save_outlined),
                      label: Text(
                        _guardando ? 'GUARDANDO...' : 'GUARDAR ORDEN',
                        style: GoogleFonts.montserrat(
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

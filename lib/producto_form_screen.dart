
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloudinary_public/cloudinary_public.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'utils.dart';
import 'widgets/glass_app_bar.dart';

class _ProductoImagen {
  File? archivo;
  String? url;
  String? color;

  _ProductoImagen({
    this.archivo,
    this.url,
    this.color,
  });
}

class ProductoFormScreen extends StatefulWidget {
  final Map<String, dynamic>? productoAEditar;

  const ProductoFormScreen({super.key, this.productoAEditar});

  @override
  State<ProductoFormScreen> createState() => _ProductoFormScreenState();
}

class _ProductoFormScreenState extends State<ProductoFormScreen> {
  final _nombre = TextEditingController();
  final _desc = TextEditingController();
  final _precio = TextEditingController();

  String? _catId;
  bool _enDashboard = true;
  bool _cargando = false;

  final List<_ProductoImagen> _imagenes = [];

  static const int _maxImagenes = 5;

  final _cloudinary =
      CloudinaryPublic('qb1a9wuz', 'Stylo_preset', cache: false);

  static const List<Map<String, dynamic>> _colores = [
    {'nombre': 'Blanco', 'valor': Color(0xFFFFFFFF)},
    {'nombre': 'Negro', 'valor': Color(0xFF171717)},
    {'nombre': 'Rojo', 'valor': Color(0xFFE53935)},
    {'nombre': 'Azul', 'valor': Color(0xFF1565C0)},
    {'nombre': 'Rosa', 'valor': Color(0xFFEFA3B8)},
    {'nombre': 'Gris', 'valor': Color(0xFF9E9E9E)},
    {'nombre': 'Plateado', 'valor': Color(0xFFC0C0C0)},
    {'nombre': 'Dorado', 'valor': Color(0xFFD4AF37)},
    {'nombre': 'Rosa pastel', 'valor': Color(0xFFF8C8DC)},
    {'nombre': 'Azul marino', 'valor': Color(0xFF172A4D)},
    {'nombre': 'Celeste', 'valor': Color(0xFF81D4FA)},
    {'nombre': 'Verde', 'valor': Color(0xFF388E3C)},
    {'nombre': 'Verde oliva', 'valor': Color(0xFF808000)},
    {'nombre': 'Amarillo', 'valor': Color(0xFFFFD600)},
    {'nombre': 'Naranja', 'valor': Color(0xFFEF6C00)},
    {'nombre': 'Violeta', 'valor': Color(0xFF7E57C2)},
    {'nombre': 'Marrón', 'valor': Color(0xFF795548)},
    {'nombre': 'Beige', 'valor': Color(0xFFD8C3A5)},
    {'nombre': 'Bordó', 'valor': Color(0xFF800020)},
    {'nombre': 'Grafito', 'valor': Color(0xFF424242)},
  ];

  @override
  void initState() {
    super.initState();

    if (widget.productoAEditar != null) {
      final producto = widget.productoAEditar!;

      _nombre.text = producto['nombre'] ?? '';
      _desc.text = producto['descripcion'] ?? '';

      final p = producto['precio'] ?? 0;

final precioEntero = (p is num)
    ? p.toInt().toString()
    : (double.tryParse(p.toString()) ?? 0).toInt().toString();

_precio.text = precioEntero.replaceAllMapped(
  RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
  (Match m) => '${m[1]}.',
);

      _catId = producto['categoria_id'];
      _enDashboard = producto['en_dashboard'] ?? true;

      // Recuperar la galería nueva.
      final imagenesGuardadas = producto['imagenes'];

      if (imagenesGuardadas is List &&
          imagenesGuardadas.isNotEmpty) {
        for (final item in imagenesGuardadas) {
          if (item is Map) {
            final url = item['url']?.toString();

            if (url != null && url.isNotEmpty) {
              _imagenes.add(
                _ProductoImagen(
                  url: url,
                  color: item['color']?.toString(),
                ),
              );
            }
          }
        }
      }

      // Compatibilidad con productos antiguos.
      if (_imagenes.isEmpty) {
        final imagenAntigua = producto['imagen_url'];

        if (imagenAntigua != null &&
            imagenAntigua.toString().trim().isNotEmpty) {
          _imagenes.add(
            _ProductoImagen(
              url: imagenAntigua.toString(),
            ),
          );
        }
      }
    }
  }

  @override
  void dispose() {
    _nombre.dispose();
    _desc.dispose();
    _precio.dispose();
    super.dispose();
  }

  Future<void> _seleccionarImagenes() async {
    if (_imagenes.length >= _maxImagenes) {
      _mostrarMensaje(
        'El máximo permitido es de 5 fotografías.',
        Colors.orange,
      );
      return;
    }

    try {
      final restantes = _maxImagenes - _imagenes.length;

      final picked = await ImagePicker().pickMultiImage(
        imageQuality: 80,
      );

      if (picked.isEmpty || !mounted) return;

      final seleccionadas = picked.take(restantes).toList();

      setState(() {
        for (final imagen in seleccionadas) {
          _imagenes.add(
            _ProductoImagen(
              archivo: File(imagen.path),
            ),
          );
        }
      });

      if (picked.length > restantes) {
        _mostrarMensaje(
          'Solo se agregaron $restantes fotografías para respetar el límite de 5.',
          Colors.orange,
        );
      }
    } catch (e) {
      _mostrarMensaje(
        'No se pudieron seleccionar las imágenes: $e',
        Colors.redAccent,
      );
    }
  }

  void _eliminarImagen(int index) {
    setState(() {
      _imagenes.removeAt(index);
    });

    _mostrarMensaje(
      'Fotografía eliminada.',
      const Color(0xFF77736D),
    );
  }

  Future<void> _elegirColor(int index) async {
    final seleccionado = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: const Color(0xFFF7F5F0),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Text(
            'Elegir color',
            style: GoogleFonts.cormorantGaramond(
              fontSize: 27,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF010101),
            ),
          ),
          content: SizedBox(
            width: 360,
            height: 390,
            child: Column(
              children: [
                Expanded(
                  child: GridView.builder(
                    itemCount: _colores.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 4,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 12,
                      childAspectRatio: 0.8,
                    ),
                    itemBuilder: (context, i) {
                      final color = _colores[i];
                      final nombre = color['nombre'] as String;
                      final valor = color['valor'] as Color;
                      final seleccionadoActual =
                          _imagenes[index].color == nombre;

                      return InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () {
                          Navigator.pop(dialogContext, nombre);
                        },
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 43,
                              height: 43,
                              decoration: BoxDecoration(
                                color: valor,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: seleccionadoActual
                                      ? const Color(0xFFC6A66A)
                                      : Colors.black26,
                                  width: seleccionadoActual ? 3 : 1,
                                ),
                              ),
                              child: seleccionadoActual
                                  ? Icon(
                                      Icons.check,
                                      color: valor.computeLuminance() < 0.4
                                          ? Colors.white
                                          : Colors.black,
                                      size: 21,
                                    )
                                  : null,
                            ),
                            const SizedBox(height: 5),
                            Text(
                              nombre,
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.montserrat(
                                fontSize: 9,
                                color: const Color(0xFF77736D),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.pop(dialogContext, '');
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF77736D),
                      side: const BorderSide(
                        color: Color(0xFFC6A66A),
                      ),
                    ),
                    child: Text(
                      'SIN COLOR',
                      style: GoogleFonts.montserrat(
                        fontWeight: FontWeight.bold,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (seleccionado != null && mounted) {
      setState(() {
        _imagenes[index].color =
            seleccionado.isEmpty ? null : seleccionado;
      });
    }
  }

  Future<void> _guardar() async {
    if (_nombre.text.trim().isEmpty ||
        _precio.text.isEmpty ||
        _catId == null) {
      _mostrarMensaje(
        'Faltan datos: nombre, precio y categoría',
        Colors.redAccent,
      );
      return;
    }

    final precioLimpio = _precio.text.replaceAll(RegExp(r'[^0-9]'), '');
final pDouble = double.tryParse(precioLimpio);

    if (pDouble == null) {
      _mostrarMensaje(
        'El precio debe ser un número válido',
        Colors.redAccent,
      );
      return;
    }

    setState(() => _cargando = true);

    try {
      final firestore = FirebaseFirestore.instance;
      final productosRef = firestore.collection('productos');

      int? nuevoOrdenDashboard;

      if (_enDashboard) {
        final query = await productosRef
            .where('en_dashboard', isEqualTo: true)
            .get();

        final idActual = widget.productoAEditar?['id'];

        QueryDocumentSnapshot<Map<String, dynamic>>? documentoActual;

        if (idActual != null) {
          for (final doc in query.docs) {
            if (doc.id == idActual) {
              documentoActual = doc;
              break;
            }
          }
        }

        final yaEraDestacado = documentoActual != null;

        if (!yaEraDestacado && query.docs.length >= 10) {
          _mostrarMensaje(
            'Límite alcanzado: Ya tenés 10 productos en la portada. Desactivá uno antes de agregar otro.',
            Colors.redAccent,
          );
          return;
        }

        int maxOrden = 0;

        for (final doc in query.docs) {
          final orden = doc.data()['orden_dashboard'];

          if (orden is num && orden.toInt() > maxOrden) {
            maxOrden = orden.toInt();
          }
        }

        final siguienteOrden = query.docs.length > maxOrden
            ? query.docs.length + 1
            : maxOrden + 1;

        if (yaEraDestacado) {
          final ordenAnterior =
              documentoActual!.data()['orden_dashboard'];

          nuevoOrdenDashboard = ordenAnterior is num
              ? ordenAnterior.toInt()
              : siguienteOrden;
        } else {
          nuevoOrdenDashboard = siguienteOrden;
        }
      }

      // Subir las fotografías nuevas y preparar la galería.
      final List<Map<String, dynamic>> galeriaFinal = [];

      for (final imagen in _imagenes) {
        String? url = imagen.url;

        if (imagen.archivo != null) {
          final resp = await _cloudinary.uploadFile(
            CloudinaryFile.fromFile(
              imagen.archivo!.path,
              resourceType: CloudinaryResourceType.Image,
            ),
          );

          url = resp.secureUrl;
        }

        if (url != null && url.isNotEmpty) {
          galeriaFinal.add({
            'url': url,
            'color': imagen.color,
          });
        }
      }

      final String? primeraImagen = galeriaFinal.isNotEmpty
          ? galeriaFinal.first['url'] as String
          : null;

      final Map<String, dynamic> data = {
        'nombre': _nombre.text.trim(),
        'descripcion': _desc.text.trim(),
        'precio': pDouble,
        'categoria_id': _catId,
        'en_dashboard': _enDashboard,

        // Campo antiguo: conserva compatibilidad con pantallas actuales.
        'imagen_url': primeraImagen,

        // Nueva galería de hasta 5 fotografías.
        'imagenes': galeriaFinal,

        'fecha': FieldValue.serverTimestamp(),
      };

      if (_enDashboard) {
        data['orden_dashboard'] = nuevoOrdenDashboard;
      } else if (widget.productoAEditar != null) {
        data['orden_dashboard'] = FieldValue.delete();
      }

      if (widget.productoAEditar == null) {
        await productosRef.add(data);
      } else {
        final id = widget.productoAEditar!['id'];

        if (id == null) {
          throw Exception('ID de producto no válido');
        }

        await productosRef
            .doc(id)
            .set(data, SetOptions(merge: true));
      }

      if (mounted) {
        Navigator.pop(context);
      }
    } catch (e) {
      _mostrarMensaje('Error: $e', Colors.redAccent);
    } finally {
      if (mounted) {
        setState(() => _cargando = false);
      }
    }
  }

  Future<void> _eliminarProducto() async {
    final id = widget.productoAEditar!['id'];

    if (id == null) {
      _mostrarMensaje(
        'Error: No se encontró el ID del producto',
        Colors.redAccent,
      );
      return;
    }

    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Text(
          '¿Eliminar Producto?',
          style: GoogleFonts.cormorantGaramond(
            fontSize: 26,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          'El producto "${widget.productoAEditar!['nombre']}" se borrará permanentemente. Esta acción no se puede deshacer.',
          style: GoogleFonts.montserrat(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              'Cancelar',
              style: GoogleFonts.montserrat(
                color: const Color(0xFF77736D),
              ),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmar == true) {
      setState(() => _cargando = true);

      try {
        await FirebaseFirestore.instance
            .collection('productos')
            .doc(id)
            .delete();

        if (mounted) {
          Navigator.pop(context);

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Producto eliminado correctamente'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } catch (e) {
        _mostrarMensaje(
          'Error al eliminar: $e',
          Colors.redAccent,
        );

        if (mounted) {
          setState(() => _cargando = false);
        }
      }
    }
  }

  void _mostrarMensaje(String msj, Color color) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            msj,
            style: GoogleFonts.montserrat(),
          ),
          backgroundColor: color,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
    }
  }

  Widget _buildImagenVacia() {
    return Container(
      color: const Color(0xFFF7F5F0),
      width: double.infinity,
      height: double.infinity,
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
              size: 42,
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

  Widget _buildImagenPreview(_ProductoImagen imagen) {
    if (imagen.archivo != null) {
      return Image.file(
        imagen.archivo!,
        width: double.infinity,
        height: double.infinity,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) {
          return _buildImagenVacia();
        },
      );
    }

    if (imagen.url != null && imagen.url!.isNotEmpty) {
      return Image.network(
        imagen.url!,
        width: double.infinity,
        height: double.infinity,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) {
          return _buildImagenVacia();
        },
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;

          return const Center(
            child: CircularProgressIndicator(
              color: Color(0xFFC6A66A),
              strokeWidth: 2,
            ),
          );
        },
      );
    }

    return _buildImagenVacia();
  }

  Widget _buildGaleriaEditor() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _imagenes.length +
          (_imagenes.length < _maxImagenes ? 1 : 0),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.82,
      ),
      itemBuilder: (context, index) {
        if (index == _imagenes.length) {
          return InkWell(
            onTap: _cargando ? null : _seleccionarImagenes,
            borderRadius: BorderRadius.circular(15),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(
                  color: const Color(0xFFC6A66A),
                  width: 1.5,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.add_photo_alternate_outlined,
                    size: 38,
                    color: Color(0xFFC6A66A),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'AGREGAR FOTO',
                    style: GoogleFonts.montserrat(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                      color: const Color(0xFF77736D),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    '${_imagenes.length}/$_maxImagenes',
                    style: GoogleFonts.montserrat(
                      fontSize: 10,
                      color: const Color(0xFFC6A66A),
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        final imagen = _imagenes[index];

        Color? colorSeleccionado;

        for (final color in _colores) {
          if (color['nombre'] == imagen.color) {
            colorSeleccionado = color['valor'] as Color;
            break;
          }
        }

        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color: const Color(0xFFC6A66A).withOpacity(0.35),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            children: [
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(14),
                      ),
                      child: _buildImagenPreview(imagen),
                    ),
                    Positioned(
                      top: 6,
                      left: 6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.65),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          'FOTO ${index + 1}',
                          style: GoogleFonts.montserrat(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 4,
                      right: 4,
                      child: IconButton(
                        visualDensity: VisualDensity.compact,
                        onPressed: _cargando
                            ? null
                            : () => _eliminarImagen(index),
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.white.withOpacity(0.9),
                          foregroundColor: Colors.redAccent,
                        ),
                        icon: const Icon(
                          Icons.close,
                          size: 18,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              InkWell(
                onTap: _cargando
                    ? null
                    : () => _elegirColor(index),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 10,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 16,
                        height: 16,
                        decoration: BoxDecoration(
                          color: colorSeleccionado ??
                              const Color(0xFFF7F5F0),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: const Color(0xFFC6A66A),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          imagen.color ?? 'Sin color',
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.montserrat(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF77736D),
                          ),
                        ),
                      ),
                      const Icon(
                        Icons.keyboard_arrow_down,
                        size: 16,
                        color: Color(0xFFC6A66A),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final topPadding =
        kToolbarHeight + MediaQuery.of(context).padding.top + 20;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F5F0),
      extendBodyBehindAppBar: true,
      appBar: GlassAppBar(
        title: Text(
          widget.productoAEditar == null
              ? 'Nuevo Producto'
              : 'Editar Producto',
          style: GoogleFonts.cormorantGaramond(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: const Color(0xFFC6A66A),
            letterSpacing: 1,
          ),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: SingleChildScrollView(
            padding: EdgeInsets.only(
              top: topPadding,
              left: 20,
              right: 20,
              bottom: 40,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildSeccionTitulo('Fotografías del Producto'),
                const SizedBox(height: 8),

                Text(
                  'Podés agregar hasta 5 fotografías y asignar un color diferente a cada una.',
                  style: GoogleFonts.montserrat(
                    fontSize: 11,
                    color: const Color(0xFF77736D),
                    height: 1.5,
                  ),
                ),

                const SizedBox(height: 15),

                _buildGaleriaEditor(),

                const SizedBox(height: 30),

                _buildSeccionTitulo('Información Básica'),
                const SizedBox(height: 10),

                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: _buildCardDecoration(),
                  child: Column(
                    children: [
                      TextField(
                        controller: _nombre,
                        style: GoogleFonts.montserrat(),
                        decoration: const InputDecoration(
                          labelText: 'Nombre del producto',
                          prefixIcon: Icon(
                            Icons.watch_outlined,
                            color: Color(0xFFC6A66A),
                          ),
                        ),
                      ),
                      const SizedBox(height: 15),
                      TextField(
                        controller: _desc,
                        maxLines: 3,
                        style: GoogleFonts.montserrat(),
                        decoration: const InputDecoration(
                          labelText: 'Descripción completa',
                          alignLabelWithHint: true,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 30),

                _buildSeccionTitulo('Precio y Clasificación'),
                const SizedBox(height: 10),

                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: _buildCardDecoration(),
                  child: Column(
                    children: [
                      TextField(
                        controller: _precio,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          ThousandsSeparatorInputFormatter(),
                        ],
                        style: GoogleFonts.montserrat(),
                        decoration: const InputDecoration(
                          labelText: 'Precio (Gs.)',
                          prefixIcon: Icon(
                            Icons.attach_money,
                            color: Color(0xFFC6A66A),
                          ),
                        ),
                      ),
                      const SizedBox(height: 15),

                      StreamBuilder<QuerySnapshot>(
                        stream: FirebaseFirestore.instance
                            .collection('categorias')
                            .snapshots(),
                        builder: (context, snap) {
                          if (!snap.hasData) {
                            return const LinearProgressIndicator(
                              color: Color(0xFFC6A66A),
                            );
                          }

                          return DropdownButtonFormField<String>(
                            value: _catId,
                            icon: const Icon(
                              Icons.keyboard_arrow_down,
                              color: Color(0xFFC6A66A),
                            ),
                            items: snap.data!.docs.map((c) {
                              return DropdownMenuItem<String>(
                                value: c.id,
                                child: Text(
                                  c['nombre'],
                                  style: GoogleFonts.montserrat(),
                                ),
                              );
                            }).toList(),
                            onChanged: (v) {
                              setState(() => _catId = v);
                            },
                            decoration: const InputDecoration(
                              labelText: 'Categoría',
                              prefixIcon: Icon(
                                Icons.category_outlined,
                                color: Color(0xFFC6A66A),
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 30),

                _buildSeccionTitulo('Visibilidad'),
                const SizedBox(height: 10),

                Container(
                  decoration: _buildCardDecoration(),
                  child: SwitchListTile(
                    title: Text(
                      'Mostrar en Portada',
                      style: GoogleFonts.montserrat(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        color: const Color(0xFF010101),
                      ),
                    ),
                    subtitle: Text(
                      'Aparecerá en el Dashboard principal',
                      style: GoogleFonts.montserrat(
                        fontSize: 12,
                        color: const Color(0xFF77736D),
                      ),
                    ),
                    activeColor: const Color(0xFFC6A66A),
                    value: _enDashboard,
                    onChanged: (v) {
                      setState(() => _enDashboard = v);
                    },
                  ),
                ),

                const SizedBox(height: 40),

                // GUARDAR PRODUCTO
                Container(
                  height: 55,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFF2A2A2A),
                        Color(0xFF010101),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(
                      color: const Color(0xFFC6A66A),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(15),
                      onTap: _cargando ? null : _guardar,
                      child: Center(
                        child: _cargando
                            ? const SizedBox(
                                height: 24,
                                width: 24,
                                child: CircularProgressIndicator(
                                  color: Color(0xFFC6A66A),
                                  strokeWidth: 2,
                                ),
                              )
                            : Text(
                                'GUARDAR PRODUCTO',
                                style: GoogleFonts.montserrat(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 2,
                                  color: const Color(0xFFC6A66A),
                                ),
                              ),
                      ),
                    ),
                  ),
                ),

                if (widget.productoAEditar != null) ...[
                  const SizedBox(height: 20),
                  TextButton.icon(
                    onPressed:
                        _cargando ? null : _eliminarProducto,
                    icon: const Icon(
                      Icons.delete_outline,
                      color: Colors.redAccent,
                      size: 20,
                    ),
                    label: Text(
                      'Eliminar este producto',
                      style: GoogleFonts.montserrat(
                        color: Colors.redAccent,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],

                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSeccionTitulo(String titulo) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 18,
          color: const Color(0xFFC6A66A),
        ),
        const SizedBox(width: 10),
        Text(
          titulo.toUpperCase(),
          style: GoogleFonts.montserrat(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.5,
            color: const Color(0xFF77736D),
          ),
        ),
      ],
    );
  }

  BoxDecoration _buildCardDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.03),
          blurRadius: 10,
          offset: const Offset(0, 4),
        ),
      ],
      border: Border.all(
        color: const Color(0xFFC6A66A).withOpacity(0.1),
        width: 1,
      ),
    );
  }
}

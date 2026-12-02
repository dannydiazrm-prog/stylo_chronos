import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloudinary_public/cloudinary_public.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'utils.dart';
import 'widgets/glass_app_bar.dart';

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
  String? _imgUrl;
  File? _imgLocal;
  bool _cargando = false;

  final _cloudinary =
      CloudinaryPublic('qb1a9wuz', 'Stylo_preset', cache: false);

  @override
  void initState() {
    super.initState();

    if (widget.productoAEditar != null) {
      _nombre.text = widget.productoAEditar!['nombre'] ?? '';
      _desc.text = widget.productoAEditar!['descripcion'] ?? '';

      final p = widget.productoAEditar!['precio'] ?? 0;

      _precio.text = p.toString().replaceAllMapped(
        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
        (Match m) => '${m[1]}.',
      );

      _catId = widget.productoAEditar!['categoria_id'];
      _enDashboard = widget.productoAEditar!['en_dashboard'] ?? true;
      _imgUrl = widget.productoAEditar!['imagen_url'];
    }
  }

  @override
  void dispose() {
    _nombre.dispose();
    _desc.dispose();
    _precio.dispose();
    super.dispose();
  }

  // SELECCIONAR O CAMBIAR IMAGEN
  Future<void> _seleccionarImagen() async {
    try {
      final picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );

      if (picked != null && mounted) {
        setState(() {
          _imgLocal = File(picked.path);
        });
      }
    } catch (e) {
      _mostrarMensaje(
        'No se pudo seleccionar la imagen: $e',
        Colors.redAccent,
      );
    }
  }

  // ELIMINAR IMAGEN DEL PRODUCTO
  void _eliminarImagen() {
    setState(() {
      _imgLocal = null;
      _imgUrl = null;
    });

    _mostrarMensaje(
      'Imagen eliminada. Se guardará sin fotografía.',
      const Color(0xFF77736D),
    );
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

  final precioLimpio = _precio.text.replaceAll('.', '');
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

      // Si no era destacado, verificamos el límite.
      if (!yaEraDestacado && query.docs.length >= 10) {
        _mostrarMensaje(
          'Límite alcanzado: Ya tienes 10 productos en la portada. Desactiva uno antes de agregar otro.',
          Colors.redAccent,
        );
        return;
      }

      // Calculamos la siguiente posición disponible.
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

        // Conserva la posición si ya tenía una.
        nuevoOrdenDashboard = ordenAnterior is num
            ? ordenAnterior.toInt()
            : siguienteOrden;
      } else {
        // Asigna la última posición al nuevo destacado.
        nuevoOrdenDashboard = siguienteOrden;
      }
    }

    // SUBIR IMAGEN SI SE SELECCIONÓ UNA NUEVA.
    String? urlFinal = _imgUrl;

    if (_imgLocal != null) {
      final resp = await _cloudinary.uploadFile(
        CloudinaryFile.fromFile(
          _imgLocal!.path,
          resourceType: CloudinaryResourceType.Image,
        ),
      );

      urlFinal = resp.secureUrl;
    }

    final Map<String, dynamic> data = {
      'nombre': _nombre.text.trim(),
      'descripcion': _desc.text.trim(),
      'precio': pDouble,
      'categoria_id': _catId,
      'en_dashboard': _enDashboard,
      'imagen_url': urlFinal,
      'fecha': FieldValue.serverTimestamp(),
    };

    if (_enDashboard) {
      data['orden_dashboard'] = nuevoOrdenDashboard;
    } else if (widget.productoAEditar != null) {
      // Elimina la posición cuando deja de ser destacado.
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

  // PLACEHOLDER CUANDO NO HAY IMAGEN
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

  // VISTA PREVIA DE IMAGEN
  Widget _buildVistaPrevia() {
    if (_imgLocal != null) {
      return Image.file(
        _imgLocal!,
        fit: BoxFit.contain,
        width: double.infinity,
        errorBuilder: (context, error, stackTrace) {
          return _buildImagenVacia();
        },
      );
    }

    if (_imgUrl != null && _imgUrl!.isNotEmpty) {
      return Image.network(
        _imgUrl!,
        fit: BoxFit.contain,
        width: double.infinity,
        errorBuilder: (context, error, stackTrace) {
          return _buildImagenVacia();
        },
      );
    }

    return _buildImagenVacia();
  }

  @override
  Widget build(BuildContext context) {
    final topPadding =
        kToolbarHeight + MediaQuery.of(context).padding.top + 20;

    final tieneImagen =
        _imgLocal != null || (_imgUrl != null && _imgUrl!.isNotEmpty);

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
                _buildSeccionTitulo('Imagen del Producto'),
                const SizedBox(height: 10),

                // VISTA PREVIA
                Container(
                  height: 230,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: const Color(0xFFC6A66A).withOpacity(0.5),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(15),
                    child: _buildVistaPrevia(),
                  ),
                ),

                const SizedBox(height: 12),

                // BOTONES DE IMAGEN
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed:
                            _cargando ? null : _seleccionarImagen,
                        icon: const Icon(
                          Icons.photo_library_outlined,
                          size: 19,
                        ),
                        label: Text(
                          tieneImagen ? 'Cambiar imagen' : 'Subir imagen',
                          style: GoogleFonts.montserrat(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF77736D),
                          side: const BorderSide(
                            color: Color(0xFFC6A66A),
                          ),
                          padding: const EdgeInsets.symmetric(
                            vertical: 14,
                            horizontal: 8,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                    if (tieneImagen) ...[
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed:
                              _cargando ? null : _eliminarImagen,
                          icon: const Icon(
                            Icons.delete_outline,
                            size: 19,
                          ),
                          label: Text(
                            'Eliminar imagen',
                            style: GoogleFonts.montserrat(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.redAccent,
                            side: const BorderSide(
                              color: Colors.redAccent,
                            ),
                            padding: const EdgeInsets.symmetric(
                              vertical: 14,
                              horizontal: 8,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),

                const SizedBox(height: 8),

                Text(
                  'La fotografía es opcional. Podés utilizar imágenes de distintos tamaños y proporciones.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.montserrat(
                    fontSize: 11,
                    color: const Color(0xFF77736D),
                  ),
                ),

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
                              return DropdownMenuItem(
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
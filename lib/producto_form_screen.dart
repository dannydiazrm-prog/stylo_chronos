import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloudinary_public/cloudinary_public.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'utils.dart';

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

  final _cloudinary = CloudinaryPublic('qb1a9wuz', 'Stylo_preset', cache: false);

  @override
  void initState() {
    super.initState();
    if (widget.productoAEditar != null) {
      _nombre.text = widget.productoAEditar!['nombre'] ?? '';
      _desc.text = widget.productoAEditar!['descripcion'] ?? '';
      
      // Formateamos el precio inicial
      final p = widget.productoAEditar!['precio'] ?? 0;
      _precio.text = p.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.');
      
      _catId = widget.productoAEditar!['categoria_id'];
      _enDashboard = widget.productoAEditar!['en_dashboard'] ?? true;
      _imgUrl = widget.productoAEditar!['imagen_url'];
    }
  }

  Future<void> _guardar() async {
    if (_nombre.text.isEmpty || _precio.text.isEmpty || _catId == null) {
      _mostrarMensaje('Faltan datos: nombre, precio y categoría', Colors.redAccent);
      return;
    }
    
    final precioLimpio = _precio.text.replaceAll('.', '');
    final pDouble = double.tryParse(precioLimpio);
    
    if (pDouble == null) {
      _mostrarMensaje('El precio debe ser un número válido', Colors.redAccent);
      return;
    }

    setState(() => _cargando = true);

    try {
      String? urlFinal = _imgUrl;
      if (_imgLocal != null) {
        final resp = await _cloudinary.uploadFile(CloudinaryFile.fromFile(_imgLocal!.path, resourceType: CloudinaryResourceType.Image));
        urlFinal = resp.secureUrl;
      }

      if (urlFinal == null) throw Exception('Debes seleccionar una foto');

      final data = {
        'nombre': _nombre.text.trim(),
        'descripcion': _desc.text.trim(),
        'precio': pDouble,
        'categoria_id': _catId,
        'en_dashboard': _enDashboard,
        'imagen_url': urlFinal,
        'fecha': FieldValue.serverTimestamp(),
      };

      if (widget.productoAEditar == null) {
        await FirebaseFirestore.instance.collection('productos').add(data);
      } else {
        await FirebaseFirestore.instance.collection('productos').doc(widget.productoAEditar!['id']).update(data);
      }

      if (mounted) Navigator.pop(context);
    } catch (e) {
      _mostrarMensaje('Error: $e', Colors.redAccent);
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  void _mostrarMensaje(String msj, Color color) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(msj, style: GoogleFonts.montserrat()),
          backgroundColor: color,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F5F0),
      appBar: AppBar(
        title: Text(
          widget.productoAEditar == null ? 'Nuevo Producto' : 'Editar Producto',
          style: GoogleFonts.cormorantGaramond(fontSize: 26, fontWeight: FontWeight.bold, color: const Color(0xFFC6A66A), letterSpacing: 1),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600), // Centrado en pantallas grandes
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                
                // --- SECCIÓN 1: IMAGEN ---
                _buildSeccionTitulo('Imagen del Producto'),
                const SizedBox(height: 10),
                GestureDetector(
                  onTap: () async {
                    final picked = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 80);
                    if (picked != null) setState(() => _imgLocal = File(picked.path));
                  },
                  child: Container(
                    height: 220,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFC6A66A).withOpacity(0.5), width: 1.5),
                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 5))],
                    ),
                    child: _imgLocal != null 
                        ? ClipRRect(borderRadius: BorderRadius.circular(15), child: Image.file(_imgLocal!, fit: BoxFit.cover))
                        : _imgUrl != null 
                            ? ClipRRect(borderRadius: BorderRadius.circular(15), child: Image.network(_imgUrl!, fit: BoxFit.cover))
                            : Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.add_a_photo_outlined, size: 50, color: Color(0xFFC6A66A)),
                                  const SizedBox(height: 10),
                                  Text('Toca para subir o cambiar foto', style: GoogleFonts.montserrat(fontSize: 13, color: const Color(0xFF77736D))),
                                ],
                              ),
                  ),
                ),
                const SizedBox(height: 30),

                // --- SECCIÓN 2: INFORMACIÓN BÁSICA ---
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
                        decoration: const InputDecoration(labelText: 'Nombre del producto', prefixIcon: Icon(Icons.watch_outlined, color: Color(0xFFC6A66A)))
                      ),
                      const SizedBox(height: 15),
                      TextField(
                        controller: _desc, 
                        maxLines: 3,
                        style: GoogleFonts.montserrat(),
                        decoration: const InputDecoration(labelText: 'Descripción completa', alignLabelWithHint: true)
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),

                // --- SECCIÓN 3: PRECIO Y CATEGORÍA ---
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
                        inputFormatters: [ThousandsSeparatorInputFormatter()],
                        style: GoogleFonts.montserrat(),
                        decoration: const InputDecoration(labelText: 'Precio (Gs.)', prefixIcon: Icon(Icons.attach_money, color: Color(0xFFC6A66A))),
                      ),
                      const SizedBox(height: 15),
                      StreamBuilder<QuerySnapshot>(
                        stream: FirebaseFirestore.instance.collection('categorias').snapshots(),
                        builder: (context, snap) {
                          if (!snap.hasData) return const LinearProgressIndicator(color: Color(0xFFC6A66A));
                          return DropdownButtonFormField<String>(
                            value: _catId,
                            icon: const Icon(Icons.keyboard_arrow_down, color: Color(0xFFC6A66A)),
                            items: snap.data!.docs.map((c) => DropdownMenuItem(value: c.id, child: Text(c['nombre'], style: GoogleFonts.montserrat()))).toList(),
                            onChanged: (v) => setState(() => _catId = v),
                            decoration: const InputDecoration(labelText: 'Categoría', prefixIcon: Icon(Icons.category_outlined, color: Color(0xFFC6A66A))),
                          );
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),

                // --- SECCIÓN 4: VISIBILIDAD ---
                _buildSeccionTitulo('Visibilidad'),
                const SizedBox(height: 10),
                Container(
                  decoration: _buildCardDecoration(),
                  child: SwitchListTile(
                    title: Text('Mostrar en Portada', style: GoogleFonts.montserrat(fontWeight: FontWeight.w600, fontSize: 14, color: const Color(0xFF171717))),
                    subtitle: Text('Aparecerá en el Dashboard principal', style: GoogleFonts.montserrat(fontSize: 12, color: const Color(0xFF77736D))),
                    activeColor: const Color(0xFFC6A66A),
                    value: _enDashboard,
                    onChanged: (v) => setState(() => _enDashboard = v),
                  ),
                ),
                
                const SizedBox(height: 40),

                // BOTÓN GUARDAR PREMIUM
                Container(
                  height: 55,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF2A2A2A), Color(0xFF010101)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: const Color(0xFFC6A66A), width: 1.5),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 10, offset: const Offset(0, 5))],
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(15),
                      onTap: _cargando ? null : _guardar,
                      child: Center(
                        child: _cargando 
                            ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(color: Color(0xFFC6A66A), strokeWidth: 2))
                            : Text('GUARDAR PRODUCTO', style: GoogleFonts.montserrat(fontSize: 15, fontWeight: FontWeight.bold, letterSpacing: 2, color: const Color(0xFFC6A66A))),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // --- HELPERS DE DISEÑO ---

  Widget _buildSeccionTitulo(String titulo) {
    return Row(
      children: [
        Container(width: 4, height: 18, color: const Color(0xFFC6A66A)),
        const SizedBox(width: 10),
        Text(
          titulo.toUpperCase(),
          style: GoogleFonts.montserrat(fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.5, color: const Color(0xFF77736D)),
        ),
      ],
    );
  }

  BoxDecoration _buildCardDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4))],
      border: Border.all(color: const Color(0xFFC6A66A).withOpacity(0.1), width: 1),
    );
  }
}
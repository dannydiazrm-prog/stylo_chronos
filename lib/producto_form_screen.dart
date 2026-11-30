import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloudinary_public/cloudinary_public.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ProductoFormScreen extends StatefulWidget {
  final Map<String, dynamic>? productoAEditar;
  const ProductoFormScreen({super.key, this.productoAEditar});

  @override
  State<ProductoFormScreen> createState() => _ProductoFormScreenState();
}

class _ProductoFormScreenState extends State<ProductoFormScreen> {
  final _nombreController = TextEditingController();
  final _descController = TextEditingController();
  final _precioController = TextEditingController();
  
  String? _categoriaSeleccionadaId;
  bool _enDashboard = true;
  String? _imagenUrl;
  File? _imagenLocal;
  bool _isLoading = false;

  final _cloudinary = CloudinaryPublic('qb1a9wuz', 'Stylo_preset', cache: false);

  @override
  void initState() {
    super.initState();
    if (widget.productoAEditar != null) {
      _nombreController.text = widget.productoAEditar!['nombre'] ?? '';
      _descController.text = widget.productoAEditar!['descripcion'] ?? '';
      _precioController.text = widget.productoAEditar!['precio']?.toString() ?? '';
      _categoriaSeleccionadaId = widget.productoAEditar!['categoria_id'];
      _enDashboard = widget.productoAEditar!['en_dashboard'] ?? true;
      _imagenUrl = widget.productoAEditar!['imagen_url'];
    }
  }

  Future<void> _seleccionarImagen() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    
    if (pickedFile != null) {
      setState(() {
        if (!kIsWeb) _imagenLocal = File(pickedFile.path);
      });
    }
  }

  Future<void> _guardarProducto() async {
    final nombre = _nombreController.text.trim();
    final desc = _descController.text.trim();
    final precioStr = _precioController.text.trim();
    
    if (nombre.isEmpty || precioStr.isEmpty || _categoriaSeleccionadaId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor, llena nombre, precio y categoría'), backgroundColor: Colors.red),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      String? urlFinal = _imagenUrl;

      // Si el usuario seleccionó una foto nueva, la subimos a Cloudinary
      if (_imagenLocal != null) {
        CloudinaryResponse response = await _cloudinary.uploadFile(
          CloudinaryFile.fromFile(_imagenLocal!.path, resourceType: CloudinaryResourceType.Image),
        );
        urlFinal = response.secureUrl;
      }

      if (urlFinal == null) {
        throw Exception('Debes seleccionar una imagen');
      }

      final data = {
        'nombre': nombre,
        'descripcion': desc,
        'precio': double.parse(precioStr),
        'categoria_id': _categoriaSeleccionadaId,
        'en_dashboard': _enDashboard,
        'imagen_url': urlFinal,
        'fecha_actualizacion': FieldValue.serverTimestamp(),
      };

      if (widget.productoAEditar == null) {
        data['fecha_creacion'] = FieldValue.serverTimestamp();
        await FirebaseFirestore.instance.collection('productos').add(data);
      } else {
        await FirebaseFirestore.instance.collection('productos').doc(widget.productoAEditar!['id']).update(data);
      }

      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF111111),
        iconTheme: const IconThemeData(color: Color(0xFFC6A66A)),
        title: Text(widget.productoAEditar == null ? 'Nuevo Producto' : 'Editar Producto', style: GoogleFonts.montserrat(color: Colors.white)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Selector de Imagen
            GestureDetector(
              onTap: _seleccionarImagen,
              child: Container(
                height: 200,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFC6A66A), width: 1),
                ),
                child: _imagenLocal != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(15),
                        child: Image.file(_imagenLocal!, fit: BoxFit.cover),
                      )
                    : _imagenUrl != null
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(15),
                            child: Image.network(_imagenUrl!, fit: BoxFit.cover),
                          )
                        : const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.add_a_photo_outlined, size: 50, color: Color(0xFFC6A66A)),
                              SizedBox(height: 10),
                              Text('Toca para subir foto', style: TextStyle(color: Color(0xFF77736D))),
                            ],
                          ),
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _nombreController,
              decoration: const InputDecoration(labelText: 'Nombre del producto'),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: _descController,
              decoration: const InputDecoration(labelText: 'Descripción breve'),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: _precioController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Precio (solo números)'),
            ),
            const SizedBox(height: 15),
            
            // Selector de Categoría
            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('categorias').orderBy('orden').snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const LinearProgressIndicator();
                final categorias = snapshot.data!.docs;
                return DropdownButtonFormField<String>(
                  decoration: const InputDecoration(labelText: 'Categoría'),
                  value: _categoriaSeleccionadaId,
                  items: categorias.map((cat) {
                    return DropdownMenuItem(
                      value: cat.id,
                      child: Text(cat['nombre']),
                    );
                  }).toList(),
                  onChanged: (val) => setState(() => _categoriaSeleccionadaId = val),
                );
              },
            ),
            const SizedBox(height: 20),
            
            // Switch para Dashboard
            SwitchListTile(
              title: Text('Mostrar en el Dashboard', style: GoogleFonts.montserrat(fontSize: 14)),
              subtitle: Text('Aparecerá en la portada principal', style: GoogleFonts.montserrat(fontSize: 12, color: Colors.grey)),
              activeColor: const Color(0xFFC6A66A),
              value: _enDashboard,
              onChanged: (val) => setState(() => _enDashboard = val),
            ),
            const SizedBox(height: 30),

            ElevatedButton(
              onPressed: _isLoading ? null : _guardarProducto,
              child: _isLoading 
                  ? const CircularProgressIndicator(color: Color(0xFFC6A66A))
                  : const Text('GUARDAR PRODUCTO'),
            ),
          ],
        ),
      ),
    );
  }
}
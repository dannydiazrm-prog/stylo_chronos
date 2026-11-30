import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloudinary_public/cloudinary_public.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'utils.dart'; // <-- NUEVO IMPORT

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
      // Formateamos el precio inicial para que se vea con puntos
      final p = widget.productoAEditar!['precio'] ?? 0;
      _precio.text = p.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.');
      
      _catId = widget.productoAEditar!['categoria_id'];
      _enDashboard = widget.productoAEditar!['en_dashboard'] ?? true;
      _imgUrl = widget.productoAEditar!['imagen_url'];
    }
  }

  Future<void> _guardar() async {
    if (_nombre.text.isEmpty || _precio.text.isEmpty || _catId == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Faltan datos: nombre, precio y categoría'), backgroundColor: Colors.redAccent));
      return;
    }
    
    // Limpiamos los puntos para que Firebase guarde solo números
    final precioLimpio = _precio.text.replaceAll('.', '');
    final pDouble = double.tryParse(precioLimpio);
    
    if (pDouble == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('El precio debe ser un número válido'), backgroundColor: Colors.redAccent));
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
        'nombre': _nombre.text,
        'descripcion': _desc.text,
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
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e'), backgroundColor: Colors.redAccent));
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.productoAEditar == null ? 'Nuevo Producto' : 'Editar Producto'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            GestureDetector(
              onTap: () async {
                final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
                if (picked != null) setState(() => _imgLocal = File(picked.path));
              },
              child: Container(
                height: 150,
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFC6A66A).withOpacity(0.5))),
                child: _imgLocal != null ? ClipRRect(borderRadius: BorderRadius.circular(11), child: Image.file(_imgLocal!, fit: BoxFit.cover))
                     : _imgUrl != null ? ClipRRect(borderRadius: BorderRadius.circular(11), child: Image.network(_imgUrl!, fit: BoxFit.cover))
                     : const Icon(Icons.add_a_photo, color: Color(0xFFC6A66A)),
              ),
            ),
            const SizedBox(height: 20),
            TextField(controller: _nombre, decoration: const InputDecoration(labelText: 'Nombre')),
            const SizedBox(height: 15),
            TextField(controller: _desc, decoration: const InputDecoration(labelText: 'Descripción')),
            const SizedBox(height: 15),
            TextField(
              controller: _precio, 
              keyboardType: TextInputType.number,
              inputFormatters: [ThousandsSeparatorInputFormatter()], // <-- EL FORMATEADOR AQUÍ
              decoration: const InputDecoration(labelText: 'Precio (Gs.)'),
            ),
            const SizedBox(height: 15),
            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('categorias').snapshots(),
              builder: (context, snap) {
                if (!snap.hasData) return const SizedBox();
                return DropdownButtonFormField<String>(
                  value: _catId,
                  items: snap.data!.docs.map((c) => DropdownMenuItem(value: c.id, child: Text(c['nombre']))).toList(),
                  onChanged: (v) => setState(() => _catId = v),
                  decoration: const InputDecoration(labelText: 'Categoría'),
                );
              },
            ),
            SwitchListTile(
              title: const Text('Mostrar en portada (Dashboard)'),
              activeColor: const Color(0xFFC6A66A),
              value: _enDashboard,
              onChanged: (v) => setState(() => _enDashboard = v),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _cargando ? null : _guardar,
              child: _cargando ? const CircularProgressIndicator(color: Color(0xFFC6A66A)) : const Text('GUARDAR'),
            )
          ],
        ),
      ),
    );
  }
}
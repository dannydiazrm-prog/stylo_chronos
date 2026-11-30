import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'producto_form_screen.dart';

class ProductosScreen extends StatelessWidget {
  const ProductosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF111111),
        iconTheme: const IconThemeData(color: Color(0xFFC6A66A)),
        title: Text('Productos', style: GoogleFonts.montserrat(color: Colors.white)),
        centerTitle: true,
      ),
      backgroundColor: const Color(0xFFF7F5F0),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFFC6A66A),
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ProductoFormScreen())),
        icon: const Icon(Icons.add, color: Colors.white),
        label: Text('Nuevo', style: GoogleFonts.montserrat(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('productos').orderBy('fecha_creacion', descending: true).snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator(color: Color(0xFFC6A66A)));
          final docs = snapshot.data!.docs;

          if (docs.isEmpty) {
            return Center(child: Text('No hay productos aún', style: GoogleFonts.montserrat()));
          }

          return ListView.builder(
            padding: const EdgeInsets.only(top: 15, left: 15, right: 15, bottom: 80),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final prod = docs[index].data() as Map<String, dynamic>;
              final id = docs[index].id;

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(10),
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.network(
                      prod['imagen_url'] ?? '',
                      width: 60,
                      height: 60,
                      fit: BoxFit.cover,
                      errorBuilder: (c, e, s) => const Icon(Icons.broken_image, size: 40),
                    ),
                  ),
                  title: Text(prod['nombre'] ?? '', style: GoogleFonts.montserrat(fontWeight: FontWeight.bold)),
                  subtitle: Text('\$${prod['precio']}', style: GoogleFonts.montserrat(color: const Color(0xFFC6A66A))),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit_outlined, color: Color(0xFF77736D)),
                        onPressed: () {
                          // Le pasamos el ID al mapa para saber cuál editar
                          final dataConId = Map<String, dynamic>.from(prod);
                          dataConId['id'] = id;
                          Navigator.push(context, MaterialPageRoute(builder: (context) => ProductoFormScreen(productoAEditar: dataConId)));
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                        onPressed: () async {
                          await FirebaseFirestore.instance.collection('productos').doc(id).delete();
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
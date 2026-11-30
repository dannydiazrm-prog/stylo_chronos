import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class CategoriasScreen extends StatefulWidget {
  const CategoriasScreen({super.key});

  @override
  State<CategoriasScreen> createState() => _CategoriasScreenState();
}

class _CategoriasScreenState extends State<CategoriasScreen> {
  final CollectionReference _categoriasRef = FirebaseFirestore.instance.collection('categorias');

  void _mostrarDialogo({String? id, String? nombreActual}) {
    final controller = TextEditingController(text: nombreActual);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          id == null ? 'Nueva Categoría' : 'Editar Categoría',
          style: GoogleFonts.cormorantGaramond(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(labelText: 'Nombre de la categoría'),
        ),
        actionsPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancelar', style: GoogleFonts.montserrat(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () async {
              final nombre = controller.text.trim();
              if (nombre.isEmpty) return;
              
              if (id == null) {
                final count = await _categoriasRef.count().get();
                await _categoriasRef.add({
                  'nombre': nombre,
                  'orden': count.count ?? 0,
                });
              } else {
                await _categoriasRef.doc(id).update({'nombre': nombre});
              }
              if (mounted) Navigator.pop(context);
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }

  Future<void> _borrarCategoria(String id) async {
    final productos = await FirebaseFirestore.instance
        .collection('productos')
        .where('categoria_id', isEqualTo: id)
        .limit(1)
        .get();

    if (productos.docs.isNotEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('No se puede borrar: hay productos aquí.', style: GoogleFonts.montserrat()),
            backgroundColor: const Color(0xFF111111),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
      }
      return;
    }

    // Confirmación antes de borrar
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('¿Eliminar categoría?', style: GoogleFonts.cormorantGaramond(fontSize: 24, fontWeight: FontWeight.bold)),
        content: Text('Esta acción no se puede deshacer.', style: GoogleFonts.montserrat()),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () async {
              await _categoriasRef.doc(id).delete();
              if (mounted) Navigator.pop(context);
            },
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }

  Future<void> _mover(int index, List<QueryDocumentSnapshot> docs, bool subir) async {
    if (subir && index == 0) return;
    if (!subir && index == docs.length - 1) return;

    final actual = docs[index];
    final otro = subir ? docs[index - 1] : docs[index + 1];

    final actualOrden = actual['orden'] ?? 0;
    final otroOrden = otro['orden'] ?? 0;

    await _categoriasRef.doc(actual.id).update({'orden': otroOrden});
    await _categoriasRef.doc(otro.id).update({'orden': actualOrden});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF111111),
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFFC6A66A)),
        title: Text('Categorías', style: GoogleFonts.montserrat(color: Colors.white, letterSpacing: 1)),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFFC6A66A),
        onPressed: () => _mostrarDialogo(),
        icon: const Icon(Icons.add, color: Colors.white),
        label: Text('Nueva', style: GoogleFonts.montserrat(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _categoriasRef.orderBy('orden').snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator(color: Color(0xFFC6A66A)));
          final docs = snapshot.data!.docs;
          
          if (docs.isEmpty) {
            return Center(
              child: Text('No hay categorías aún', style: GoogleFonts.montserrat(color: const Color(0xFF77736D))),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.only(top: 15, left: 15, right: 15, bottom: 80),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final cat = docs[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
                  child: Row(
                    children: [
                      // Botones de Ordenar (Flechitas estilizadas)
                      Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFFF7F5F0),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Column(
                          children: [
                            InkWell(
                              onTap: () => _mover(index, docs, true),
                              child: const Padding(
                                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                child: Icon(Icons.keyboard_arrow_up, size: 24, color: Color(0xFFC6A66A)),
                              ),
                            ),
                            Container(height: 1, width: 20, color: Colors.black12),
                            InkWell(
                              onTap: () => _mover(index, docs, false),
                              child: const Padding(
                                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                child: Icon(Icons.keyboard_arrow_down, size: 24, color: Color(0xFFC6A66A)),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 15),
                      // Nombre de la categoría
                      Expanded(
                        child: Text(
                          cat['nombre'], 
                          style: GoogleFonts.cormorantGaramond(fontSize: 22, fontWeight: FontWeight.bold, color: const Color(0xFF171717)),
                        ),
                      ),
                      // Acciones
                      IconButton(
                        icon: const Icon(Icons.edit_outlined, color: Color(0xFF77736D), size: 22),
                        onPressed: () => _mostrarDialogo(id: cat.id, nombreActual: cat['nombre']),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 22),
                        onPressed: () => _borrarCategoria(cat.id),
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
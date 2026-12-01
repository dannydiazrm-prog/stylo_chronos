import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'widgets/glass_app_bar.dart'; 

class CategoriasScreen extends StatefulWidget {
  const CategoriasScreen({super.key});

  @override
  State<CategoriasScreen> createState() => _CategoriasScreenState();
}

class _CategoriasScreenState extends State<CategoriasScreen> {
  final CollectionReference _categoriasRef = FirebaseFirestore.instance.collection('categorias');

  void _mostrarDialogo({String? id, String? nombreActual}) {
    final controller = TextEditingController(text: nombreActual);
    String errorMsj = '';

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: Text(id == null ? 'Nueva Categoría' : 'Editar Categoría', style: GoogleFonts.cormorantGaramond(fontSize: 28, fontWeight: FontWeight.bold, color: const Color(0xFF010101))),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: controller,
                    style: GoogleFonts.montserrat(),
                    decoration: const InputDecoration(labelText: 'Nombre de la categoría', hintText: 'Ej: Relojes'),
                  ),
                  if (errorMsj.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Text(errorMsj, style: GoogleFonts.montserrat(color: Colors.red, fontSize: 12)),
                    ),
                ],
              ),
              actionsPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context), 
                  child: Text('Cancelar', style: GoogleFonts.montserrat(color: const Color(0xFF77736D)))
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF010101),
                    foregroundColor: const Color(0xFFC6A66A),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  onPressed: () async {
                    final nombre = controller.text.trim();
                    if (nombre.isEmpty) {
                      setStateDialog(() => errorMsj = 'Debes escribir un nombre');
                      return;
                    }
                    try {
                      if (id == null) {
                        final count = await _categoriasRef.count().get();
                        await _categoriasRef.add({'nombre': nombre, 'orden': count.count ?? 0});
                      } else {
                        await _categoriasRef.doc(id).update({'nombre': nombre});
                      }
                      if (context.mounted) Navigator.pop(context);
                    } catch (e) {
                      setStateDialog(() => errorMsj = 'Error al guardar: $e');
                    }
                  },
                  child: const Text('Guardar'),
                ),
              ],
            );
          }
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = kToolbarHeight + MediaQuery.of(context).padding.top + 20;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F5F0),
      extendBodyBehindAppBar: true, 
      appBar: GlassAppBar( 
        title: Text('Categorías', style: GoogleFonts.cormorantGaramond(fontSize: 24, fontWeight: FontWeight.bold, color: const Color(0xFFC6A66A), letterSpacing: 1)),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFFC6A66A),
        elevation: 4,
        onPressed: () => _mostrarDialogo(),
        icon: const Icon(Icons.add, color: Colors.white),
        label: Text('Nueva', style: GoogleFonts.montserrat(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 1)),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _categoriasRef.snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Color(0xFFC6A66A)));
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}', style: GoogleFonts.montserrat(color: Colors.red)));
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(
              child: Text('No hay categorías aún.\nToca el botón "+ Nueva"', textAlign: TextAlign.center, style: GoogleFonts.montserrat(color: const Color(0xFF77736D))),
            );
          }

          final docs = snapshot.data!.docs.toList();
          // Ordenamos por el campo 'orden'
          docs.sort((a, b) => (a['orden'] ?? 0).compareTo(b['orden'] ?? 0));

          // Usamos ReorderableListView para el Drag & Drop
          return ReorderableListView.builder(
            padding: EdgeInsets.only(top: topPadding, left: 20, right: 20, bottom: 100),
            itemCount: docs.length,
            buildDefaultDragHandles: false, // Ocultamos las manijas por defecto para usar nuestro diseño
            onReorder: (int oldIndex, int newIndex) async {
              // Lógica para actualizar el orden en Firestore
              if (oldIndex < newIndex) {
                newIndex -= 1;
              }
              
              final item = docs.removeAt(oldIndex);
              docs.insert(newIndex, item);

              // Guardamos el nuevo orden de todos los elementos en Firebase
              final batch = FirebaseFirestore.instance.batch();
              for (int i = 0; i < docs.length; i++) {
                batch.update(_categoriasRef.doc(docs[i].id), {'orden': i});
              }
              await batch.commit();
            },
            itemBuilder: (context, index) {
              final cat = docs[index];
              
              // Envolvemos la tarjeta en un ReorderableDelayedDragStartListener
              // para que el "click largo" inicie el movimiento
              return ReorderableDelayedDragStartListener(
                key: ValueKey(cat.id),
                index: index,
                child: Container(
                  margin: const EdgeInsets.only(bottom: 15),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4))],
                    border: Border.all(color: const Color(0xFFC6A66A).withOpacity(0.1), width: 1)
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 15),
                    child: Row(
                      children: [
                        // Icono indicador de que se puede arrastrar
                        const Icon(Icons.drag_indicator, color: Color(0xFFC6A66A), size: 24),
                        const SizedBox(width: 15),
                        Expanded(
                          child: Text(
                            cat['nombre'], 
                            style: GoogleFonts.cormorantGaramond(fontSize: 24, fontWeight: FontWeight.bold, color: const Color(0xFF010101))
                          )
                        ),
                        PopupMenuButton<String>(
                          icon: const Icon(Icons.more_vert, color: Color(0xFF77736D)),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          onSelected: (value) async {
                            if (value == 'editar') {
                              _mostrarDialogo(id: cat.id, nombreActual: cat['nombre']);
                            } else if (value == 'borrar') {
                              final prod = await FirebaseFirestore.instance.collection('productos').where('categoria_id', isEqualTo: cat.id).limit(1).get();
                              if (prod.docs.isNotEmpty) {
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No se puede borrar: tiene productos vinculados'), backgroundColor: Colors.redAccent));
                                }
                                return;
                              }
                              if (context.mounted) {
                                showDialog(
                                  context: context,
                                  builder: (context) => AlertDialog(
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                                    title: Text('¿Eliminar?', style: GoogleFonts.cormorantGaramond(fontSize: 26, fontWeight: FontWeight.bold)),
                                    content: Text('La categoría "${cat['nombre']}" se borrará para siempre.', style: GoogleFonts.montserrat()),
                                    actions: [
                                      TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
                                      ElevatedButton(
                                        style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
                                        onPressed: () async {
                                          await _categoriasRef.doc(cat.id).delete();
                                          if (context.mounted) Navigator.pop(context);
                                        },
                                        child: const Text('Eliminar'),
                                      ),
                                    ],
                                  ),
                                );
                              }
                            }
                          },
                          itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                            PopupMenuItem<String>(
                              value: 'editar',
                              child: Row(children: [const Icon(Icons.edit_outlined, size: 20, color: Color(0xFFC6A66A)), const SizedBox(width: 10), Text('Editar', style: GoogleFonts.montserrat())]),
                            ),
                            PopupMenuItem<String>(
                              value: 'borrar',
                              child: Row(children: [const Icon(Icons.delete_outline, size: 20, color: Colors.redAccent), const SizedBox(width: 10), Text('Eliminar', style: GoogleFonts.montserrat(color: Colors.redAccent))]),
                            ),
                          ],
                        ),
                      ],
                    ),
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
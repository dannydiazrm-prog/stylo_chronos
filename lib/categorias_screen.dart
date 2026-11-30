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
    String errorMsj = '';

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder( // Usamos StatefulBuilder para actualizar el error dentro del diálogo
          builder: (context, setStateDialog) {
            return AlertDialog(
              title: Text(id == null ? 'Nueva Categoría' : 'Editar Categoría', style: GoogleFonts.cormorantGaramond(fontSize: 26, fontWeight: FontWeight.bold)),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: controller,
                    decoration: const InputDecoration(labelText: 'Nombre de la categoría', hintText: 'Ej: Relojes'),
                  ),
                  if (errorMsj.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Text(errorMsj, style: GoogleFonts.montserrat(color: Colors.red, fontSize: 12)),
                    ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context), 
                  child: Text('Cancelar', style: GoogleFonts.montserrat(color: Colors.grey))
                ),
                ElevatedButton(
                  onPressed: () async {
                    final nombre = controller.text.trim();
                    
                    // SI ESTÁ VACÍO, MOSTRAMOS UN ERROR (Ya no se queda en silencio)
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
    return Scaffold(
      appBar: AppBar(title: const Text('Categorías')),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFFC6A66A),
        onPressed: () => _mostrarDialogo(),
        icon: const Icon(Icons.add, color: Colors.white),
        label: Text('Nueva', style: GoogleFonts.montserrat(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: StreamBuilder<QuerySnapshot>(
        // Quitamos el orderBy para evitar que la pantalla se quede cargando si hay un error en Firestore
        stream: _categoriasRef.snapshots(),
        builder: (context, snapshot) {
          
          // 1. Manejo del círculo de carga
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Color(0xFFC6A66A)));
          }
          
          // 2. Si Firebase nos bloquea (Reglas de seguridad)
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text('Error de conexión: ${snapshot.error}\n\nRevisa las reglas de Firestore', 
                  textAlign: TextAlign.center, style: GoogleFonts.montserrat(color: Colors.red)),
              ),
            );
          }

          // 3. Si no hay datos
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(child: Text('No hay categorías aún.\nToca el botón "+ Nueva"', textAlign: TextAlign.center, style: GoogleFonts.montserrat()));
          }

          // 4. Mostrar lista (lo ordenamos manualmente aquí para evitar errores)
          final docs = snapshot.data!.docs.toList();
          docs.sort((a, b) => (a['orden'] ?? 0).compareTo(b['orden'] ?? 0));

          return ListView.builder(
            padding: const EdgeInsets.only(top: 15, left: 15, right: 15, bottom: 80),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final cat = docs[index];
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: Colors.white, 
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 5)]
                ),
                child: ListTile(
                  onTap: () => _mostrarDialogo(id: cat.id, nombreActual: cat['nombre']),
                  title: Text(cat['nombre'], style: GoogleFonts.cormorantGaramond(fontSize: 22, fontWeight: FontWeight.bold)),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                    onPressed: () async {
                      // Verificamos si hay productos antes de borrar
                      final prod = await FirebaseFirestore.instance.collection('productos').where('categoria_id', isEqualTo: cat.id).limit(1).get();
                      if (prod.docs.isNotEmpty) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No se puede borrar: tiene productos'), backgroundColor: Colors.redAccent));
                        }
                        return;
                      }
                      await _categoriasRef.doc(cat.id).delete();
                    },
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
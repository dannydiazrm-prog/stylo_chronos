import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class CatalogoScreen extends StatefulWidget {
  const CatalogoScreen({super.key});

  @override
  State<CatalogoScreen> createState() => _CatalogoScreenState();
}

class _CatalogoScreenState extends State<CatalogoScreen> {
  String _busqueda = '';
  String _ordenPrecio = 'ninguno'; // 'ninguno', 'asc', 'desc'
  int _paginaActual = 0;
  final int _itemsPorPagina = 12;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F5F0),
      appBar: AppBar(
        backgroundColor: const Color(0xFF111111),
        iconTheme: const IconThemeData(color: Color(0xFFC6A66A)),
        title: Text('Catálogo Completo', style: GoogleFonts.montserrat(color: Colors.white)),
        centerTitle: true,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('productos').snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator(color: Color(0xFFC6A66A)));
          
          // 1. Obtener y filtrar productos
          List<Map<String, dynamic>> todos = snapshot.data!.docs.map((doc) => doc.data() as Map<String, dynamic>).toList();
          
          if (_busqueda.isNotEmpty) {
            todos = todos.where((p) => (p['nombre'] ?? '').toString().toLowerCase().contains(_busqueda.toLowerCase())).toList();
          }
          
          if (_ordenPrecio == 'asc') {
            todos.sort((a, b) => (a['precio'] ?? 0).compareTo(b['precio'] ?? 0));
          } else if (_ordenPrecio == 'desc') {
            todos.sort((a, b) => (b['precio'] ?? 0).compareTo(a['precio'] ?? 0));
          }

          // 2. Paginación
          final totalPaginas = (todos.length / _itemsPorPagina).ceil();
          final inicio = _paginaActual * _itemsPorPagina;
          final fin = (inicio + _itemsPorPagina < todos.length) ? inicio + _itemsPorPagina : todos.length;
          
          final productosPagina = (inicio < todos.length) ? todos.sublist(inicio, fin) : <Map<String, dynamic>>[];

          return Column(
            children: [
              // CONTROLES DE BÚSQUEDA Y FILTRO
              Padding(
                padding: const EdgeInsets.all(20),
                child: Wrap(
                  spacing: 15,
                  runSpacing: 15,
                  alignment: WrapAlignment.center,
                  children: [
                    SizedBox(
                      width: 300,
                      child: TextField(
                        onChanged: (val) => setState(() { _busqueda = val; _paginaActual = 0; }),
                        decoration: const InputDecoration(
                          hintText: 'Buscar producto...',
                          prefixIcon: Icon(Icons.search, color: Color(0xFFC6A66A)),
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 200,
                      child: DropdownButtonFormField<String>(
                        value: _ordenPrecio,
                        decoration: const InputDecoration(labelText: 'Ordenar por precio'),
                        items: const [
                          DropdownMenuItem(value: 'ninguno', child: Text('Relevancia')),
                          DropdownMenuItem(value: 'asc', child: Text('Menor a Mayor')),
                          DropdownMenuItem(value: 'desc', child: Text('Mayor a Menor')),
                        ],
                        onChanged: (val) => setState(() { _ordenPrecio = val!; _paginaActual = 0; }),
                      ),
                    ),
                  ],
                ),
              ),

              // GRILLA DE PRODUCTOS
              Expanded(
                child: productosPagina.isEmpty
                    ? Center(child: Text('No se encontraron productos', style: GoogleFonts.montserrat()))
                    : GridView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: MediaQuery.of(context).size.width > 800 ? 4 : 2,
                          crossAxisSpacing: 15,
                          mainAxisSpacing: 15,
                          childAspectRatio: 0.75,
                        ),
                        itemCount: productosPagina.length,
                        itemBuilder: (context, index) {
                          final prod = productosPagina[index];
                          return Card(
                            elevation: 2,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Expanded(
                                  child: ClipRRect(
                                    borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                                    child: Image.network(prod['imagen_url'] ?? '', fit: BoxFit.cover),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(prod['nombre'] ?? '', style: GoogleFonts.cormorantGaramond(fontSize: 18, fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis),
                                      Text('\$${prod['precio']}', style: GoogleFonts.montserrat(fontSize: 12, color: const Color(0xFFC6A66A), fontWeight: FontWeight.bold)),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),

              // PAGINACIÓN
              if (totalPaginas > 1)
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back_ios, size: 16, color: Color(0xFFC6A66A)),
                        onPressed: _paginaActual > 0 ? () => setState(() => _paginaActual--) : null,
                      ),
                      Text('Página ${_paginaActual + 1} de $totalPaginas', style: GoogleFonts.montserrat(fontSize: 12)),
                      IconButton(
                        icon: const Icon(Icons.arrow_forward_ios, size: 16, color: Color(0xFFC6A66A)),
                        onPressed: _paginaActual < totalPaginas - 1 ? () => setState(() => _paginaActual++) : null,
                      ),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
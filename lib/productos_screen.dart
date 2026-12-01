import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'producto_form_screen.dart';
import 'utils.dart';
import 'widgets/glass_app_bar.dart'; // <-- IMPORT DEL GLASS APP BAR

class ProductosScreen extends StatefulWidget {
  const ProductosScreen({super.key});
  @override
  State<ProductosScreen> createState() => _ProductosScreenState();
}

class _ProductosScreenState extends State<ProductosScreen> {
  String _busqueda = '';
  int _paginaActual = 0;
  final int _itemsPorPagina = 12;

  @override
  Widget build(BuildContext context) {
    // Calculamos el espacio del AppBar para que el buscador no quede oculto
    final topPadding = kToolbarHeight + MediaQuery.of(context).padding.top + 15;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F5F0),
      extendBodyBehindAppBar: true, // <-- CRUCIAL PARA EL GLASS
      appBar: GlassAppBar( // <-- NUEVO HEADER
        title: Text('Productos', style: GoogleFonts.cormorantGaramond(fontSize: 24, fontWeight: FontWeight.bold, color: const Color(0xFFC6A66A), letterSpacing: 1)),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFFC6A66A),
        elevation: 4,
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ProductoFormScreen())),
        icon: const Icon(Icons.add, color: Colors.white),
        label: Text('Nuevo', style: GoogleFonts.montserrat(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 1)),
      ),
      body: Column(
        children: [
          // BUSCADOR PREMIUM CON MARGEN SUPERIOR AJUSTADO
          Padding(
            padding: EdgeInsets.only(top: topPadding, left: 20, right: 20, bottom: 10),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4))],
              ),
              child: TextField(
                onChanged: (val) => setState(() { _busqueda = val; _paginaActual = 0; }),
                style: GoogleFonts.montserrat(),
                decoration: const InputDecoration(
                  hintText: 'Buscar por nombre...', 
                  prefixIcon: Icon(Icons.search, color: Color(0xFFC6A66A)),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 18),
                ),
              ),
            ),
          ),
          
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('productos').snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator(color: Color(0xFFC6A66A)));
                if (snapshot.hasError) return Center(child: Text('Error: ${snapshot.error}', style: GoogleFonts.montserrat()));
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) return Center(child: Text('No hay productos cargados', style: GoogleFonts.montserrat(color: const Color(0xFF77736D))));

                // GUARDAMOS EL ID REAL
                var todos = snapshot.data!.docs.map((d) {
                  final data = d.data() as Map<String, dynamic>;
                  data['id'] = d.id; 
                  return data;
                }).toList();

                if (_busqueda.isNotEmpty) {
                  todos = todos.where((p) => (p['nombre'] ?? '').toString().toLowerCase().contains(_busqueda.toLowerCase())).toList();
                }

                final totalPag = (todos.length / _itemsPorPagina).ceil();
                final inicio = _paginaActual * _itemsPorPagina;
                final fin = (inicio + _itemsPorPagina < todos.length) ? inicio + _itemsPorPagina : todos.length;
                final pageItems = (inicio < todos.length) ? todos.sublist(inicio, fin) : <Map<String, dynamic>>[];

                if (pageItems.isEmpty && _busqueda.isNotEmpty) {
                   return Center(child: Text('No se encontraron resultados', style: GoogleFonts.montserrat(color: const Color(0xFF77736D))));
                }

                return Column(
                  children: [
                    Expanded(
                      child: GridView.builder(
                        padding: const EdgeInsets.all(20),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2, 
                          crossAxisSpacing: 15, 
                          mainAxisSpacing: 15, 
                          childAspectRatio: 0.78
                        ),
                        itemCount: pageItems.length,
                        itemBuilder: (context, i) {
                          final prod = pageItems[i];
                          return GestureDetector(
                            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => ProductoFormScreen(productoAEditar: prod))),
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.white, 
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 5))],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Expanded(
                                    child: ClipRRect(
                                      borderRadius: const BorderRadius.vertical(top: Radius.circular(16)), 
                                      child: Image.network(prod['imagen_url'] ?? '', fit: BoxFit.cover)
                                    )
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.all(12),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          prod['nombre'] ?? '', 
                                          style: GoogleFonts.cormorantGaramond(fontSize: 20, fontWeight: FontWeight.bold, color: const Color(0xFF010101)), 
                                          maxLines: 1, 
                                          overflow: TextOverflow.ellipsis
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          formatGs(prod['precio']), 
                                          style: GoogleFonts.montserrat(fontSize: 12, color: const Color(0xFFC6A66A), fontWeight: FontWeight.bold)
                                        ),
                                      ],
                                    ),
                                  )
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    
                    if (totalPag > 1)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 20, top: 10),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.arrow_back_ios, size: 18, color: Color(0xFFC6A66A)), 
                              onPressed: _paginaActual > 0 ? () => setState(() => _paginaActual--) : null
                            ),
                            Text('Página ${_paginaActual + 1} de $totalPag', style: GoogleFonts.montserrat(fontSize: 12, color: const Color(0xFF77736D), fontWeight: FontWeight.w500)),
                            IconButton(
                              icon: const Icon(Icons.arrow_forward_ios, size: 18, color: Color(0xFFC6A66A)), 
                              onPressed: _paginaActual < totalPag - 1 ? () => setState(() => _paginaActual++) : null
                            ),
                          ],
                        ),
                      )
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
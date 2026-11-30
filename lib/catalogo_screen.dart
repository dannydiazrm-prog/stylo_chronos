import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'web_detalle_producto.dart';
import 'utils.dart';

class CatalogoScreen extends StatefulWidget {
  const CatalogoScreen({super.key});

  @override
  State<CatalogoScreen> createState() => _CatalogoScreenState();
}

class _CatalogoScreenState extends State<CatalogoScreen> {
  String _busqueda = '';
  String _ordenPrecio = 'ninguno';
  String? _categoriaSeleccionadaId; // null significa "Todos"
  int _paginaActual = 0;
  final int _itemsPorPagina = 12;

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 800;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F5F0),
      appBar: AppBar(
        title: Text('Catálogo Completo', style: GoogleFonts.cormorantGaramond(fontSize: 26, fontWeight: FontWeight.bold, color: const Color(0xFFC6A66A), letterSpacing: 1)),
      ),
      body: Column(
        children: [
          // --- BARRA DE FILTROS Y BÚSQUEDA ---
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                // Buscador y Filtro de Precio
                Wrap(
                  spacing: 15,
                  runSpacing: 15,
                  alignment: WrapAlignment.center,
                  children: [
                    SizedBox(
                      width: isDesktop ? 400 : double.infinity,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10)],
                        ),
                        child: TextField(
                          onChanged: (val) => setState(() { _busqueda = val; _paginaActual = 0; }),
                          style: GoogleFonts.montserrat(),
                          decoration: const InputDecoration(
                            hintText: 'Buscar por nombre...',
                            prefixIcon: Icon(Icons.search, color: Color(0xFFC6A66A)),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(vertical: 15),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 200,
                      child: Container(
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
                        child: DropdownButtonFormField<String>(
                          value: _ordenPrecio,
                          decoration: const InputDecoration(
                            border: InputBorder.none, 
                            contentPadding: EdgeInsets.symmetric(horizontal: 15, vertical: 5),
                            prefixIcon: Icon(Icons.sort, color: Color(0xFFC6A66A), size: 20)
                          ),
                          style: GoogleFonts.montserrat(fontSize: 13, color: const Color(0xFF171717)),
                          items: const [
                            DropdownMenuItem(value: 'ninguno', child: Text('Relevancia')),
                            DropdownMenuItem(value: 'asc', child: Text('Menor precio')),
                            DropdownMenuItem(value: 'desc', child: Text('Mayor precio')),
                          ],
                          onChanged: (val) => setState(() { _ordenPrecio = val!; _paginaActual = 0; }),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                
                // Filtros por Categoría (Las "Píldoras")
                StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance.collection('categorias').orderBy('orden').snapshots(),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) return const SizedBox();
                    
                    final categorias = snapshot.data!.docs;
                    
                    return SizedBox(
                      height: 40,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: [
                          _buildChipCategoria('Todos', null),
                          ...categorias.map((cat) => _buildChipCategoria(cat['nombre'], cat.id)),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          ),

          // --- GRILLA DE PRODUCTOS ---
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('productos').snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator(color: Color(0xFFC6A66A)));
                if (!snapshot.hasData) return const Center(child: Text('No hay productos'));

                // 1. Filtramos por categoría y buscador
                List<Map<String, dynamic>> todos = snapshot.data!.docs.map((doc) => doc.data() as Map<String, dynamic>).toList();
                
                if (_categoriaSeleccionadaId != null) {
                  todos = todos.where((p) => p['categoria_id'] == _categoriaSeleccionadaId).toList();
                }
                
                if (_busqueda.isNotEmpty) {
                  todos = todos.where((p) => (p['nombre'] ?? '').toString().toLowerCase().contains(_busqueda.toLowerCase())).toList();
                }
                
                // 2. Ordenamos por precio
                if (_ordenPrecio == 'asc') {
                  todos.sort((a, b) => (a['precio'] ?? 0).compareTo(b['precio'] ?? 0));
                } else if (_ordenPrecio == 'desc') {
                  todos.sort((a, b) => (b['precio'] ?? 0).compareTo(a['precio'] ?? 0));
                }

                // 3. Paginación
                final totalPaginas = (todos.length / _itemsPorPagina).ceil();
                final inicio = _paginaActual * _itemsPorPagina;
                final fin = (inicio + _itemsPorPagina < todos.length) ? inicio + _itemsPorPagina : todos.length;
                final productosPagina = (inicio < todos.length) ? todos.sublist(inicio, fin) : <Map<String, dynamic>>[];

                if (productosPagina.isEmpty) {
                  return Center(child: Text('No se encontraron productos en esta búsqueda', style: GoogleFonts.montserrat(color: const Color(0xFF77736D))));
                }

                return Column(
                  children: [
                    Expanded(
                      child: GridView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: isDesktop ? 4 : 2,
                          crossAxisSpacing: 15, 
                          mainAxisSpacing: 15, 
                          childAspectRatio: 0.75,
                        ),
                        itemCount: productosPagina.length,
                        itemBuilder: (context, index) {
                          final prod = productosPagina[index];
                          return GestureDetector(
                            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => WebDetalleProducto(producto: prod))),
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.white, 
                                borderRadius: BorderRadius.circular(16), 
                                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10)]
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
                                          style: GoogleFonts.cormorantGaramond(fontSize: 18, fontWeight: FontWeight.bold), 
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
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),

                    // Paginación
                    if (totalPaginas > 1)
                      Padding(
                        padding: const EdgeInsets.all(20),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.arrow_back_ios, size: 16, color: Color(0xFFC6A66A)), 
                              onPressed: _paginaActual > 0 ? () => setState(() => _paginaActual--) : null
                            ),
                            Text('Página ${_paginaActual + 1} de $totalPaginas', style: GoogleFonts.montserrat(fontSize: 12, color: const Color(0xFF77736D))),
                            IconButton(
                              icon: const Icon(Icons.arrow_forward_ios, size: 16, color: Color(0xFFC6A66A)), 
                              onPressed: _paginaActual < totalPaginas - 1 ? () => setState(() => _paginaActual++) : null
                            ),
                          ],
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // --- WIDGET PARA LOS BOTONES DE CATEGORÍA (PÍLDORAS) ---
  Widget _buildChipCategoria(String nombre, String? id) {
    final bool isSelected = _categoriaSeleccionadaId == id;
    
    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: ChoiceChip(
        label: Text(
          nombre, 
          style: GoogleFonts.montserrat(
            fontSize: 13, 
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            color: isSelected ? const Color(0xFFC6A66A) : const Color(0xFF77736D),
          )
        ),
        selected: isSelected,
        selectedColor: const Color(0xFF111111),
        backgroundColor: Colors.white,
        side: BorderSide(color: isSelected ? const Color(0xFFC6A66A) : Colors.black12),
        showCheckmark: false,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        onSelected: (bool selected) {
          setState(() {
            _categoriaSeleccionadaId = selected ? id : null;
            _paginaActual = 0; // Volver a la página 1 al filtrar
          });
        },
      ),
    );
  }
}
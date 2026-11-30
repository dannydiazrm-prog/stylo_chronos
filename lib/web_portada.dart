import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class WebPortada extends StatefulWidget {
  const WebPortada({super.key});

  @override
  State<WebPortada> createState() => _WebPortadaState();
}

class _WebPortadaState extends State<WebPortada> {
  // Datos falsos para probar el diseño
  final List<Map<String, dynamic>> _productosPrueba = [
    {'nombre': 'Reloj Clásico', 'desc': 'Estilo y precisión.', 'precio': 150.0, 'img': 'https://images.unsplash.com/photo-1523275335684-37898b6baf30?w=500'},
    {'nombre': 'Lentes Premium', 'desc': 'Visión con estilo.', 'precio': 80.0, 'img': 'https://images.unsplash.com/photo-1511499767150-a48a237f0083?w=500'},
    {'nombre': 'Billetera Elegante', 'desc': 'Diseño y calidad.', 'precio': 45.0, 'img': 'https://images.unsplash.com/photo-1627123424574-724758594e93?w=500'},
    {'nombre': 'Perfume Exclusivo', 'desc': 'Distinción en cada aroma.', 'precio': 120.0, 'img': 'https://images.unsplash.com/photo-1541643600914-78b084683601?w=500'},
  ];

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 800;

    return Scaffold(
      endDrawer: _buildMenuHamburguesa(), // Menú lateral
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildHeader(),
            _buildBanner(isDesktop),
            _buildCatalogo(isDesktop),
            _buildFooter(),
          ],
        ),
      ),
    );
  }

  // --- HEADER ---
  Widget _buildHeader() {
    return Container(
      color: const Color(0xFF111111),
      padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 20),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Builder(
              builder: (context) => IconButton(
                icon: const Icon(Icons.menu, color: Colors.white, size: 30),
                onPressed: () => Scaffold.of(context).openEndDrawer(),
              ),
            ),
          ),
          Image.asset('assets/logo.png', height: 60), // Tu logo aquí
        ],
      ),
    ).withBottomBorder();
  }

  // --- BANNER ---
  Widget _buildBanner(bool isDesktop) {
    return Container(
      height: isDesktop ? 500 : 400,
      width: double.infinity,
      decoration: const BoxDecoration(
        image: DecorationImage(
          image: AssetImage('assets/banner.jpg'), // Tu foto de portada
          fit: BoxFit.cover,
        ),
      ),
      child: Container(
        color: Colors.black.withOpacity(0.5), // Oscurecer un poco para leer el texto
        padding: EdgeInsets.symmetric(horizontal: isDesktop ? 80 : 20),
        alignment: isDesktop ? Alignment.centerLeft : Alignment.center,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: isDesktop ? CrossAxisAlignment.start : CrossAxisAlignment.center,
          children: [
            Text.rich(
              TextSpan(
                style: Theme.of(context).textTheme.displayLarge,
                children: const [
                  TextSpan(text: 'Elegancia en\ncada '),
                  TextSpan(text: 'detalle.', style: TextStyle(color: Color(0xFFC6A66A))),
                ],
              ),
              textAlign: isDesktop ? TextAlign.left : TextAlign.center,
            ),
            const SizedBox(height: 15),
            Container(
              width: 60,
              height: 2,
              color: const Color(0xFFC6A66A),
              margin: const EdgeInsets.symmetric(vertical: 10),
            ),
            Text(
              'STYLO CHRONOS & IMPORT',
              style: GoogleFonts.montserrat(
                color: Colors.white, letterSpacing: 3, fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- CATALOGO ---
  Widget _buildCatalogo(bool isDesktop) {
    return Container(
      color: const Color(0xFFF7F5F0),
      padding: EdgeInsets.symmetric(horizontal: isDesktop ? 80 : 20, vertical: 50),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Expanded(child: Container(height: 1, color: const Color(0xFFC6A66A))),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 15),
                child: Text('Nuestros productos', 
                  style: TextStyle(fontFamily: 'Cormorant Garamond', fontSize: 32, fontWeight: FontWeight.bold, color: Color(0xFF171717))),
              ),
              Expanded(child: Container(height: 1, color: const Color(0xFFC6A66A))),
            ],
          ),
          const SizedBox(height: 40),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: isDesktop ? 2 : 1,
              crossAxisSpacing: 20,
              mainAxisSpacing: 20,
              childAspectRatio: isDesktop ? 2.5 : 1.2,
            ),
            itemCount: _productosPrueba.length,
            itemBuilder: (context, index) {
              return _buildTarjeta(_productosPrueba[index]);
            },
          ),
          const SizedBox(height: 40),
          ElevatedButton(
            onPressed: () {},
            child: const Text('VER CATÁLOGO COMPLETO'),
          ),
        ],
      ),
    );
  }

  Widget _buildTarjeta(Map<String, dynamic> prod) {
    return Card(
      elevation: 3,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Row(
        children: [
          Expanded(
            flex: 4,
            child: ClipRRect(
              borderRadius: const BorderRadius.horizontal(left: Radius.circular(10)),
              child: Image.network(prod['img'], fit: BoxFit.cover, height: double.infinity),
            ),
          ),
          Expanded(
            flex: 6,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(prod['nombre'], style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 5),
                  Text(prod['desc'], style: Theme.of(context).textTheme.bodyMedium),
                  const SizedBox(height: 15),
                  OutlinedButton(
                    onPressed: () {},
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFFC6A66A),
                      side: const BorderSide(color: Color(0xFFC6A66A)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    ),
                    child: const Text('Ver producto →'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- FOOTER ---
  Widget _buildFooter() {
    return Container(
      color: const Color(0xFF111111),
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
      width: double.infinity,
      child: Column(
        children: [
          Image.asset('assets/logo.png', height: 50),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(width: 40, height: 1, color: const Color(0xFFC6A66A)),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 15),
                child: Text('ESTILO · CALIDAD · DISTINCIÓN', 
                  style: TextStyle(color: Colors.white, letterSpacing: 2, fontSize: 12)),
              ),
              Container(width: 40, height: 1, color: const Color(0xFFC6A66A)),
            ],
          ),
          const SizedBox(height: 30),
          RichText(
            text: TextSpan(
              style: GoogleFonts.montserrat(color: Colors.white54, fontSize: 12),
              children: const [
                TextSpan(text: 'Desarrollado por '),
                TextSpan(text: 'JPLABS', style: TextStyle(color: Color(0xFFC6A66A), fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- MENU HAMBURGUESA ---
  Widget _buildMenuHamburguesa() {
    return Drawer(
      backgroundColor: const Color(0xFF111111),
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          const DrawerHeader(
            decoration: BoxDecoration(border: Border(bottom: BorderSide(color: Color(0xFFC6A66A), width: 1))),
            child: Center(child: Text('MENÚ', style: TextStyle(color: Colors.white, letterSpacing: 2))),
          ),
          ListTile(leading: const Icon(Icons.home, color: Color(0xFFC6A66A)), title: const Text('Inicio', style: TextStyle(color: Colors.white)), onTap: () => Navigator.pop(context)),
          ListTile(leading: const Icon(Icons.watch, color: Color(0xFFC6A66A)), title: const Text('Catálogo', style: TextStyle(color: Colors.white)), onTap: () {}),
          ListTile(leading: const Icon(Icons.phone, color: Color(0xFFC6A66A)), title: const Text('Contacto', style: TextStyle(color: Colors.white)), onTap: () {}),
        ],
      ),
    );
  }
}

// Extensión para la línea dorada del header
extension on Container {
  Widget withBottomBorder() {
    return Stack(
      children: [
        this,
        Positioned(bottom: 0, left: 0, right: 0, child: Container(height: 2, color: const Color(0xFFC6A66A))),
      ],
    );
  }
}
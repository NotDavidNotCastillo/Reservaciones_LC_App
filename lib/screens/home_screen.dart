import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../themes/app_theme.dart';
import '../providers/app_provider.dart';
import '../models/models.dart';
import '../widgets/destino_card.dart';
import 'detalle_destino_screen.dart';
import 'notificaciones_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _carouselIndex = 0;
  final _carouselCtrl = PageController();
  final _cats = ['Todos', 'Hoteles', 'Tours', 'Paquetes', 'Ofertas', 'Playas'];

  @override
  void dispose() {
    _carouselCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final usuario = provider.usuarioActual;
    final destinos = provider.destinos;
    final populares = provider.destinosPopulares;
    final ofertas = provider.destinosOferta;

    final destinosFiltrados = provider.categoriaSeleccionada == 'Todos'
        ? destinos
        : destinos.where((d) => d.categoria == provider.categoriaSeleccionada).toList();

    return Scaffold(
      backgroundColor: AppTheme.fondoClaro,
      body: CustomScrollView(slivers: [
        SliverAppBar(
          floating: true,
          backgroundColor: Colors.white,
          elevation: 0,
          title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Bienvenido de vuelta',
                style: GoogleFonts.poppins(fontSize: 12, color: AppTheme.grisTexto)),
            Row(children: [
              Text('Hola, ${usuario?.nombre.split(' ').first ?? 'Viajero'} ',
                  style: GoogleFonts.poppins(
                      fontSize: 18, fontWeight: FontWeight.w700, color: AppTheme.oscuro)),
              const Text('👋'),
            ]),
          ]),
          actions: [
            // ✅ CAMPANITA FUNCIONAL
            GestureDetector(
              onTap: () => Navigator.push(
                  context, MaterialPageRoute(builder: (_) => const NotificacionesScreen())),
              child: Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Stack(children: [
                  const Icon(Icons.notifications_outlined, color: AppTheme.oscuro, size: 28),
                  if (provider.notificacionesNoLeidas > 0)
                    Positioned(
                      right: 0, top: 0,
                      child: Container(
                          width: 8, height: 8,
                          decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle)),
                    ),
                ]),
              ),
            ),
          ],
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

              // ✅ BUSCADOR FUNCIONAL
              GestureDetector(
                onTap: () => showSearch(
                    context: context,
                    delegate: _DestinoSearchDelegate(provider.destinos)),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06),
                        blurRadius: 10, offset: const Offset(0, 2))],
                  ),
                  child: Row(children: [
                    const Icon(Icons.search, color: AppTheme.grisTexto),
                    const SizedBox(width: 12),
                    Text('¿A dónde quieres ir?',
                        style: GoogleFonts.poppins(color: AppTheme.grisTexto, fontSize: 14)),
                  ]),
                ),
              ),
              const SizedBox(height: 16),

              // ✅ CATEGORÍAS FUNCIONALES
              SizedBox(
                height: 40,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _cats.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (_, i) {
                    final sel = _cats[i] == provider.categoriaSeleccionada;
                    return GestureDetector(
                      onTap: () => provider.setCategoriaSeleccionada(_cats[i]),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                        decoration: BoxDecoration(
                          color: sel ? AppTheme.verdeBosque : Colors.white,
                          borderRadius: BorderRadius.circular(50),
                          border: Border.all(color: sel ? AppTheme.verdeBosque : AppTheme.grisClaro),
                        ),
                        child: Text(_cats[i],
                            style: GoogleFonts.poppins(
                                fontSize: 13, fontWeight: FontWeight.w500,
                                color: sel ? Colors.white : AppTheme.grisTexto)),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 20),

              // Carrusel
              if (destinosFiltrados.isNotEmpty)
                SizedBox(
                  height: 220,
                  child: PageView.builder(
                    controller: _carouselCtrl,
                    onPageChanged: (i) => setState(() => _carouselIndex = i),
                    itemCount: destinosFiltrados.take(3).length,
                    itemBuilder: (_, i) {
                      final d = destinosFiltrados[i];
                      return GestureDetector(
                        onTap: () => Navigator.push(context,
                            MaterialPageRoute(builder: (_) => DetalleDestinoScreen(destino: d))),
                        child: _HeroCard(destino: d),
                      );
                    },
                  ),
                ),
              if (destinosFiltrados.isEmpty)
                Container(
                  height: 220,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppTheme.verdeLigero,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.explore_off, size: 48, color: AppTheme.verdeBosque),
                    const SizedBox(height: 8),
                    Text('Sin destinos en esta categoría',
                        style: GoogleFonts.poppins(color: AppTheme.verdeBosque)),
                  ]),
                ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(3, (i) => AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: i == _carouselIndex ? 20 : 8, height: 8,
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  decoration: BoxDecoration(
                    color: i == _carouselIndex ? AppTheme.verdeBosque : AppTheme.grisClaro,
                    borderRadius: BorderRadius.circular(4),
                  ),
                )),
              ),
              const SizedBox(height: 24),

              // ✅ VER TODO FUNCIONAL
              _seccionHeader('Destinos Populares', () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => _VerTodosScreen(
                      titulo: 'Destinos Populares', lista: populares)))),
              const SizedBox(height: 12),
              SizedBox(
                height: 200,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: populares.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 12),
                  itemBuilder: (_, i) => DestinoCard(
                      destino: populares[i],
                      onTap: () => Navigator.push(context,
                          MaterialPageRoute(builder: (_) => DetalleDestinoScreen(destino: populares[i])))),
                ),
              ),
              const SizedBox(height: 24),

              _seccionHeader('Ofertas Especiales', () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => _VerTodosScreen(
                      titulo: 'Ofertas Especiales', lista: ofertas)))),
              const SizedBox(height: 12),
              ...ofertas.map((d) => GestureDetector(
                onTap: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => DetalleDestinoScreen(destino: d))),
                child: _OfertaCard(destino: d),
              )),
              const SizedBox(height: 20),
            ]),
          ),
        ),
      ]),
    );
  }

  Widget _seccionHeader(String titulo, VoidCallback onVerTodo) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(titulo, style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w700, color: AppTheme.oscuro)),
      TextButton(onPressed: onVerTodo,
          child: Text('Ver todo', style: GoogleFonts.poppins(color: AppTheme.verdeBosque, fontWeight: FontWeight.w500))),
    ],
  );
}

// ✅ Search Delegate
class _DestinoSearchDelegate extends SearchDelegate {
  final List<Destino> destinos;
  _DestinoSearchDelegate(this.destinos);

  @override
  String get searchFieldLabel => '¿A dónde quieres ir?';

  @override
  List<Widget> buildActions(BuildContext context) =>
      [IconButton(icon: const Icon(Icons.clear), onPressed: () => query = '')];

  @override
  Widget buildLeading(BuildContext context) =>
      IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => close(context, null));

  @override
  Widget buildResults(BuildContext context) => _lista(context);

  @override
  Widget buildSuggestions(BuildContext context) => _lista(context);

  Widget _lista(BuildContext context) {
    final r = query.isEmpty
        ? destinos
        : destinos.where((d) =>
            d.nombre.toLowerCase().contains(query.toLowerCase()) ||
            d.ubicacion.toLowerCase().contains(query.toLowerCase())).toList();

    if (r.isEmpty) {
      return Center(child: Text('Sin resultados para "$query"',
        style: GoogleFonts.poppins(color: AppTheme.grisTexto)));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: r.length,
      itemBuilder: (_, i) => ListTile(
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.network(r[i].imageUrl, width: 50, height: 50, fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(width: 50, height: 50, color: AppTheme.verdeLigero)),
        ),
        title: Text(r[i].nombre, style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        subtitle: Text(r[i].ubicacion, style: GoogleFonts.poppins(color: AppTheme.grisTexto, fontSize: 12)),
        trailing: Text('L ${r[i].precio.toStringAsFixed(0)}',
            style: GoogleFonts.poppins(color: AppTheme.verdeBosque, fontWeight: FontWeight.w700)),
        onTap: () {
          close(context, null);
          Navigator.push(context, MaterialPageRoute(builder: (_) => DetalleDestinoScreen(destino: r[i])));
        },
      ),
    );
  }
}

// ✅ Ver Todos Screen
class _VerTodosScreen extends StatelessWidget {
  final String titulo;
  final List<Destino> lista;
  const _VerTodosScreen({required this.titulo, required this.lista});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.fondoClaro,
      appBar: AppBar(
        title: Text(titulo, style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
        backgroundColor: Colors.white, elevation: 0,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: lista.length,
        itemBuilder: (_, i) {
          final d = lista[i];
          return GestureDetector(
            onTap: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => DetalleDestinoScreen(destino: d))),
            child: Container(
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16),
                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 10)]),
              child: Row(children: [
                ClipRRect(
                  borderRadius: const BorderRadius.horizontal(left: Radius.circular(16)),
                  child: Image.network(d.imageUrl, width: 120, height: 110, fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(width: 120, height: 110, color: AppTheme.verdeLigero)),
                ),
                Expanded(child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(d.nombre, style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 15, color: AppTheme.oscuro)),
                    const SizedBox(height: 4),
                    Row(children: [
                      const Icon(Icons.location_on, size: 13, color: AppTheme.grisTexto),
                      Text(d.ubicacion, style: GoogleFonts.poppins(fontSize: 12, color: AppTheme.grisTexto)),
                    ]),
                    const SizedBox(height: 6),
                    Row(children: [
                      const Icon(Icons.star, color: Colors.amber, size: 14),
                      Text(' ${d.rating}', style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600)),
                    ]),
                    const SizedBox(height: 4),
                    Text('L ${d.precio.toStringAsFixed(0)}',
                        style: GoogleFonts.poppins(color: AppTheme.verdeBosque, fontWeight: FontWeight.w700, fontSize: 16)),
                  ]),
                )),
              ]),
            ),
          );
        },
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  final Destino destino;
  const _HeroCard({required this.destino});
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(20)),
      child: Stack(fit: StackFit.expand, children: [
        ClipRRect(borderRadius: BorderRadius.circular(20),
          child: Image.network(destino.imageUrl, fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(color: AppTheme.verdeBosque))),
        Container(decoration: BoxDecoration(borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
            colors: [Colors.transparent, Colors.black.withValues(alpha: 0.65)]))),
        Positioned(bottom: 16, left: 16, right: 16,
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(destino.nombre, style: GoogleFonts.poppins(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
              Row(children: [
                const Icon(Icons.location_on, color: Colors.white70, size: 14),
                Text(destino.ubicacion, style: GoogleFonts.poppins(color: Colors.white70, fontSize: 12)),
              ]),
            ]),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(color: AppTheme.dorado, borderRadius: BorderRadius.circular(20)),
              child: Text('L ${destino.precio.toStringAsFixed(0)}',
                  style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.w700)),
            ),
          ])),
        if (destino.oferta)
          Positioned(top: 12, left: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(color: AppTheme.dorado, borderRadius: BorderRadius.circular(20)),
              child: Text('-${destino.descuento}%',
                  style: GoogleFonts.poppins(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
            )),
      ]),
    );
  }
}

class _OfertaCard extends StatelessWidget {
  final Destino destino;
  const _OfertaCard({required this.destino});
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 10, offset: const Offset(0, 2))]),
      child: Row(children: [
        ClipRRect(
          borderRadius: const BorderRadius.horizontal(left: Radius.circular(16)),
          child: Image.network(destino.imageUrl, width: 110, height: 90, fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(width: 110, height: 90, color: AppTheme.verdeLigero))),
        Expanded(child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Expanded(child: Text(destino.nombre,
                  style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 14, color: AppTheme.oscuro))),
              Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(color: AppTheme.dorado, borderRadius: BorderRadius.circular(10)),
                child: Text('-${destino.descuento}%',
                    style: GoogleFonts.poppins(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700))),
            ]),
            const SizedBox(height: 4),
            Row(children: [
              const Icon(Icons.location_on, size: 12, color: AppTheme.grisTexto),
              Text(destino.ubicacion, style: GoogleFonts.poppins(fontSize: 11, color: AppTheme.grisTexto)),
            ]),
            const SizedBox(height: 6),
            Row(children: [
              const Icon(Icons.star, color: Colors.amber, size: 14),
              Text(' ${destino.rating}', style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600)),
              const SizedBox(width: 8),
              Text('L ${destino.precio.toStringAsFixed(0)}',
                  style: GoogleFonts.poppins(color: AppTheme.verdeBosque, fontWeight: FontWeight.w700, fontSize: 14)),
            ]),
          ]),
        )),
      ]),
    );
  }
}

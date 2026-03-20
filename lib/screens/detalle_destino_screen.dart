import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../themes/app_theme.dart';
import '../providers/app_provider.dart';
import '../models/models.dart';
import 'reservacion_screen.dart';

class DetalleDestinoScreen extends StatefulWidget {
  final Destino destino;
  const DetalleDestinoScreen({super.key, required this.destino});
  @override
  State<DetalleDestinoScreen> createState() => _DetalleDestinoScreenState();
}

class _DetalleDestinoScreenState extends State<DetalleDestinoScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tab;

  // Reseñas y comentarios
  final List<Map<String, dynamic>> _resenas = [
    {'nombre': 'Carlos M.', 'estrellas': 5, 'texto': '¡Excelente destino! Los guías son muy profesionales y atentos.', 'fecha': 'Hace 2 días'},
    {'nombre': 'Ana G.', 'estrellas': 5, 'texto': 'Una experiencia única. El lugar superó mis expectativas.', 'fecha': 'Hace 1 semana'},
    {'nombre': 'Roberto L.', 'estrellas': 4, 'texto': 'Muy buen servicio y organización. Lo recomiendo.', 'fecha': 'Hace 2 semanas'},
  ];
  int _miCalificacion = 0;
  final _comentarioCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tab.dispose();
    _comentarioCtrl.dispose();
    super.dispose();
  }

  void _enviarResena() {
    if (_miCalificacion == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Por favor selecciona una calificación',
            style: GoogleFonts.poppins()), backgroundColor: AppTheme.rojo),
      );
      return;
    }
    if (_comentarioCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Por favor escribe un comentario',
            style: GoogleFonts.poppins()), backgroundColor: AppTheme.rojo),
      );
      return;
    }
    final provider = context.read<AppProvider>();
    setState(() {
      _resenas.insert(0, {
        'nombre': provider.usuarioActual?.nombre ?? 'Usuario',
        'estrellas': _miCalificacion,
        'texto': _comentarioCtrl.text.trim(),
        'fecha': 'Ahora mismo',
      });
      _comentarioCtrl.clear();
      _miCalificacion = 0;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('¡Reseña publicada exitosamente!',
          style: GoogleFonts.poppins()), backgroundColor: AppTheme.verdeBosque),
    );
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.destino;
    final provider = context.watch<AppProvider>();
    final esFav = provider.esFavorito(d.id);

    return Scaffold(
      backgroundColor: AppTheme.fondoClaro,
      body: CustomScrollView(slivers: [
        SliverAppBar(
          expandedHeight: 280, pinned: true, backgroundColor: AppTheme.verdeBosque,
          leading: GestureDetector(onTap: () => Navigator.pop(context),
            child: Container(margin: const EdgeInsets.all(8),
              decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
              child: const Icon(Icons.arrow_back, color: AppTheme.oscuro))),
          actions: [
            GestureDetector(onTap: () => provider.toggleFavorito(d.id),
              child: Container(margin: const EdgeInsets.all(8),
                decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                child: Padding(padding: const EdgeInsets.all(8),
                  child: Icon(esFav ? Icons.favorite : Icons.favorite_border,
                      color: esFav ? Colors.red : AppTheme.oscuro)))),
          ],
          flexibleSpace: FlexibleSpaceBar(
            background: Stack(fit: StackFit.expand, children: [
              Image.network(d.imageUrl, fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(color: AppTheme.verdeBosque)),
              Container(decoration: BoxDecoration(gradient: LinearGradient(
                begin: Alignment.topCenter, end: Alignment.bottomCenter,
                colors: [Colors.transparent, Colors.black.withValues(alpha: 0.45)]))),
            ]),
          ),
        ),
        SliverToBoxAdapter(
          child: Container(
            decoration: const BoxDecoration(color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Padding(padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Expanded(child: Text(d.nombre,
                      style: GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.w700, color: AppTheme.oscuro))),
                  Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(color: AppTheme.verdeLigero, borderRadius: BorderRadius.circular(20)),
                    child: Text(d.categoria,
                        style: GoogleFonts.poppins(color: AppTheme.verdeBosque, fontSize: 12, fontWeight: FontWeight.w500))),
                ]),
                const SizedBox(height: 8),
                Row(children: [
                  const Icon(Icons.location_on, size: 16, color: AppTheme.grisTexto),
                  Text(d.ubicacion, style: GoogleFonts.poppins(color: AppTheme.grisTexto, fontSize: 14)),
                  const SizedBox(width: 12),
                  const Icon(Icons.star, color: Colors.amber, size: 16),
                  Text(' ${d.rating}', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                  Text(' (${d.resenas} resenas)',
                      style: GoogleFonts.poppins(color: AppTheme.grisTexto, fontSize: 13)),
                ]),
                const SizedBox(height: 6),
                Row(children: [
                  const Icon(Icons.access_time, size: 16, color: AppTheme.grisTexto),
                  const SizedBox(width: 4),
                  Text(d.duracion, style: GoogleFonts.poppins(color: AppTheme.grisTexto, fontSize: 14)),
                ]),
              ])),

              TabBar(controller: _tab,
                labelColor: AppTheme.verdeBosque, unselectedLabelColor: AppTheme.grisTexto,
                indicatorColor: AppTheme.verdeBosque,
                labelStyle: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 13),
                tabs: const [Tab(text: 'Info'), Tab(text: 'Incluye'), Tab(text: 'Itinerario'), Tab(text: 'Reseñas')]),

              SizedBox(height: 500,
                child: TabBarView(controller: _tab, children: [
                  // Info
                  SingleChildScrollView(padding: const EdgeInsets.all(20),
                    child: Text(d.descripcion,
                        style: GoogleFonts.poppins(color: AppTheme.grisTexto, fontSize: 14, height: 1.7))),

                  // Incluye
                  ListView.builder(padding: const EdgeInsets.all(20), itemCount: d.incluye.length,
                    itemBuilder: (_, i) => Padding(padding: const EdgeInsets.only(bottom: 12),
                      child: Row(children: [
                        Container(width: 28, height: 28,
                          decoration: const BoxDecoration(color: AppTheme.verdeLigero, shape: BoxShape.circle),
                          child: const Icon(Icons.check, size: 16, color: AppTheme.verdeBosque)),
                        const SizedBox(width: 12),
                        Text(d.incluye[i], style: GoogleFonts.poppins(fontSize: 14)),
                      ]))),

                  // Itinerario
                  ListView.builder(padding: const EdgeInsets.all(20), itemCount: d.itinerario.length,
                    itemBuilder: (_, i) => Padding(padding: const EdgeInsets.only(bottom: 16),
                      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Container(width: 28, height: 28,
                          decoration: const BoxDecoration(color: AppTheme.verdeBosque, shape: BoxShape.circle),
                          child: Center(child: Text('${i+1}',
                              style: GoogleFonts.poppins(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)))),
                        const SizedBox(width: 12),
                        Expanded(child: Text(d.itinerario[i],
                            style: GoogleFonts.poppins(fontSize: 13, height: 1.5))),
                      ]))),

                  // ✅ RESEÑAS CON CALIFICACIÓN Y COMENTARIOS
                  SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      // Promedio
                      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                        Text('${d.rating}',
                            style: GoogleFonts.poppins(fontSize: 48, fontWeight: FontWeight.w700, color: AppTheme.oscuro)),
                        const SizedBox(width: 12),
                        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Row(children: List.generate(5, (i) => Icon(Icons.star,
                              color: i < d.rating.round() ? Colors.amber : AppTheme.grisClaro, size: 20))),
                          Text('${d.resenas} resenas',
                              style: GoogleFonts.poppins(color: AppTheme.grisTexto)),
                        ]),
                      ]),
                      const SizedBox(height: 20),

                      // ✅ FORMULARIO PARA DEJAR RESEÑA
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppTheme.fondoClaro,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppTheme.grisClaro),
                        ),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text('Deja tu reseña',
                              style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700, color: AppTheme.oscuro)),
                          const SizedBox(height: 12),

                          // ✅ ESTRELLAS INTERACTIVAS
                          Text('Calificación:', style: GoogleFonts.poppins(fontSize: 13, color: AppTheme.grisTexto)),
                          const SizedBox(height: 8),
                          Row(children: List.generate(5, (i) => GestureDetector(
                            onTap: () => setState(() => _miCalificacion = i + 1),
                            child: Icon(
                              i < _miCalificacion ? Icons.star : Icons.star_border,
                              color: Colors.amber, size: 36,
                            ),
                          ))),
                          const SizedBox(height: 12),

                          // ✅ CAMPO DE COMENTARIO
                          Text('Comentario:', style: GoogleFonts.poppins(fontSize: 13, color: AppTheme.grisTexto)),
                          const SizedBox(height: 8),
                          TextField(
                            controller: _comentarioCtrl,
                            maxLines: 3,
                            decoration: InputDecoration(
                              hintText: 'Escribe tu experiencia...',
                              hintStyle: GoogleFonts.poppins(color: AppTheme.grisTexto, fontSize: 13),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                              focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(color: AppTheme.verdeBosque, width: 2)),
                            ),
                          ),
                          const SizedBox(height: 12),

                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: _enviarResena,
                              icon: const Icon(Icons.rate_review),
                              label: Text('Publicar Reseña',
                                  style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                            ),
                          ),
                        ]),
                      ),
                      const SizedBox(height: 20),

                      // Lista de resenas existentes
                      Text('Reseñas de usuarios',
                          style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w700, color: AppTheme.oscuro)),
                      const SizedBox(height: 12),
                      ..._resenas.map((r) => Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8)],
                        ),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                            Row(children: [
                              CircleAvatar(
                                radius: 16,
                                backgroundColor: AppTheme.verdeBosque,
                                child: Text(r['nombre'][0],
                                    style: GoogleFonts.poppins(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
                              ),
                              const SizedBox(width: 8),
                              Text(r['nombre'],
                                  style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 14)),
                            ]),
                            Text(r['fecha'],
                                style: GoogleFonts.poppins(fontSize: 11, color: AppTheme.grisTexto)),
                          ]),
                          const SizedBox(height: 6),
                          Row(children: List.generate(5, (i) => Icon(
                            i < (r['estrellas'] as int) ? Icons.star : Icons.star_border,
                            color: Colors.amber, size: 16))),
                          const SizedBox(height: 6),
                          Text(r['texto'],
                              style: GoogleFonts.poppins(fontSize: 13, color: AppTheme.grisTexto, height: 1.4)),
                        ]),
                      )),
                    ]),
                  ),
                ])),
            ]),
          ),
        ),
      ]),

      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: Colors.white,
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 10, offset: const Offset(0, -2))]),
        child: Row(children: [
          Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Precio por persona', style: GoogleFonts.poppins(fontSize: 12, color: AppTheme.grisTexto)),
            Text('L ${d.precio.toStringAsFixed(0)}',
                style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.w700, color: AppTheme.verdeBosque)),
          ]),
          const SizedBox(width: 16),
          Expanded(child: ElevatedButton(
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => ReservacionScreen(destino: d))),
            child: const Text('Reservar Ahora'),
          )),
        ]),
      ),
    );
  }
}

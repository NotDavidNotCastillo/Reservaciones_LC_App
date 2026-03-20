import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../themes/app_theme.dart';
import '../providers/app_provider.dart';
import 'detalle_destino_screen.dart';

class ExplorarScreen extends StatefulWidget {
  const ExplorarScreen({super.key});
  @override
  State<ExplorarScreen> createState() => _ExplorarScreenState();
}

class _ExplorarScreenState extends State<ExplorarScreen> {
  final _ctrl = TextEditingController();
  String _query = '', _orden = 'Rating';

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    var resultados = provider.buscarDestinos(_query);
    if (_orden == 'Precio') {
      resultados.sort((a, b) => a.precio.compareTo(b.precio));
    } else if (_orden == 'Rating') resultados.sort((a, b) => b.rating.compareTo(a.rating));
    else if (_orden == 'Nombre') resultados.sort((a, b) => a.nombre.compareTo(b.nombre));

    return Scaffold(
      backgroundColor: AppTheme.fondoClaro,
      appBar: AppBar(title: Text('Explorar', style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
          backgroundColor: Colors.white, elevation: 0),
      body: Column(children: [
        Container(color: Colors.white, padding: const EdgeInsets.all(16), child: Column(children: [
          TextField(
            controller: _ctrl, onChanged: (v) => setState(() => _query = v),
            decoration: InputDecoration(
              hintText: 'Buscar destinos...',
              prefixIcon: const Icon(Icons.search, color: AppTheme.grisTexto),
              suffixIcon: _query.isNotEmpty
                  ? IconButton(icon: const Icon(Icons.clear), onPressed: () { _ctrl.clear(); setState(() => _query = ''); })
                  : null,
            ),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(scrollDirection: Axis.horizontal,
            child: Row(children: ['Precio', 'Rating', 'Nombre', 'Tipo'].map((f) {
              final sel = f == _orden;
              return GestureDetector(
                onTap: () => setState(() => _orden = f),
                child: Container(
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  decoration: BoxDecoration(
                    color: sel ? AppTheme.verdeBosque : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: sel ? AppTheme.verdeBosque : AppTheme.grisClaro),
                  ),
                  child: Text(f, style: GoogleFonts.poppins(fontSize: 12,
                      color: sel ? Colors.white : AppTheme.grisTexto, fontWeight: FontWeight.w500)),
                ),
              );
            }).toList()),
          ),
        ])),
        Expanded(
          child: resultados.isEmpty
              ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.search_off, size: 64, color: AppTheme.grisClaro),
                  const SizedBox(height: 12),
                  Text('Sin resultados para "$_query"', style: GoogleFonts.poppins(color: AppTheme.grisTexto)),
                ]))
              : ListView.builder(
                  padding: const EdgeInsets.all(16), itemCount: resultados.length,
                  itemBuilder: (_, i) {
                    final d = resultados[i];
                    return GestureDetector(
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DetalleDestinoScreen(destino: d))),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16),
                          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 10, offset: const Offset(0, 2))]),
                        child: Row(children: [
                          ClipRRect(borderRadius: const BorderRadius.horizontal(left: Radius.circular(16)),
                            child: Image.network(d.imageUrl, width: 120, height: 110, fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => Container(width: 120, height: 110, color: AppTheme.verdeLigero))),
                          Expanded(child: Padding(padding: const EdgeInsets.all(14), child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text(d.nombre, style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 15, color: AppTheme.oscuro)),
                              const SizedBox(height: 4),
                              Row(children: [const Icon(Icons.location_on, size: 13, color: AppTheme.grisTexto),
                                Text(d.ubicacion, style: GoogleFonts.poppins(fontSize: 12, color: AppTheme.grisTexto))]),
                              const SizedBox(height: 6),
                              Row(children: [
                                const Icon(Icons.star, color: Colors.amber, size: 14),
                                Text(' ${d.rating}', style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600)),
                                Text('  (${d.resenas} resenas)', style: GoogleFonts.poppins(fontSize: 11, color: AppTheme.grisTexto)),
                              ]),
                              const SizedBox(height: 8),
                              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                                Text('L ${d.precio.toStringAsFixed(0)}',
                                    style: GoogleFonts.poppins(color: AppTheme.verdeBosque, fontWeight: FontWeight.w700, fontSize: 16)),
                                Text('por persona', style: GoogleFonts.poppins(fontSize: 11, color: AppTheme.grisTexto)),
                              ]),
                            ],
                          ))),
                        ]),
                      ),
                    );
                  },
                ),
        ),
      ]),
    );
  }
}

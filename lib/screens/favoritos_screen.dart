import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../themes/app_theme.dart';
import '../providers/app_provider.dart';
import 'detalle_destino_screen.dart';

class FavoritosScreen extends StatelessWidget {
  const FavoritosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final favs = provider.destinos.where((d) => provider.esFavorito(d.id)).toList();

    return Scaffold(
      backgroundColor: AppTheme.fondoClaro,
      appBar: AppBar(
        title: Text('Mis Favoritos', style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
        backgroundColor: Colors.white, elevation: 0,
      ),
      body: favs.isEmpty
          ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.favorite_border, size: 72, color: AppTheme.grisClaro),
              const SizedBox(height: 16),
              Text('No tienes favoritos guardados',
                  style: GoogleFonts.poppins(color: AppTheme.grisTexto, fontSize: 16)),
              const SizedBox(height: 8),
              Text('Toca el corazon en cualquier destino para guardarlo',
                  style: GoogleFonts.poppins(color: AppTheme.grisTexto, fontSize: 13),
                  textAlign: TextAlign.center),
            ]))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: favs.length,
              itemBuilder: (_, i) {
                final d = favs[i];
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
                        child: Image.network(d.imageUrl, width: 110, height: 100, fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(width: 110, height: 100, color: AppTheme.verdeLigero))),
                      Expanded(child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(d.nombre, style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 15)),
                          const SizedBox(height: 4),
                          Row(children: [
                            const Icon(Icons.location_on, size: 13, color: AppTheme.grisTexto),
                            Text(d.ubicacion, style: GoogleFonts.poppins(fontSize: 12, color: AppTheme.grisTexto)),
                          ]),
                          const SizedBox(height: 6),
                          Text('L ${d.precio.toStringAsFixed(0)}',
                              style: GoogleFonts.poppins(color: AppTheme.verdeBosque, fontWeight: FontWeight.w700, fontSize: 16)),
                        ]),
                      )),
                      IconButton(
                        icon: const Icon(Icons.favorite, color: Colors.red),
                        onPressed: () => provider.toggleFavorito(d.id),
                      ),
                    ]),
                  ),
                );
              },
            ),
    );
  }
}

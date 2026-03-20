import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../themes/app_theme.dart';
import '../models/models.dart';
import '../providers/app_provider.dart';

class DestinoCard extends StatelessWidget {
  final Destino destino;
  final VoidCallback onTap;
  const DestinoCard({super.key, required this.destino, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final esFav = provider.esFavorito(destino.id);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 160,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 10, offset: const Offset(0, 2))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                  child: Image.network(destino.imageUrl, width: 160, height: 110, fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(width: 160, height: 110, color: AppTheme.verdeLigero)),
                ),
                Positioned(top: 8, right: 8,
                  child: GestureDetector(
                    onTap: () => provider.toggleFavorito(destino.id),
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                      child: Icon(esFav ? Icons.favorite : Icons.favorite_border,
                          size: 16, color: esFav ? Colors.red : AppTheme.grisTexto),
                    ),
                  ),
                ),
                if (destino.oferta)
                  Positioned(top: 8, left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(color: AppTheme.dorado, borderRadius: BorderRadius.circular(10)),
                      child: Text('-${destino.descuento}%',
                          style: GoogleFonts.poppins(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700)),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(destino.nombre,
                    style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 13, color: AppTheme.oscuro),
                    maxLines: 1, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 2),
                Row(children: [
                  const Icon(Icons.star, color: Colors.amber, size: 12),
                  Text(' ${destino.rating}', style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w600)),
                ]),
                const SizedBox(height: 4),
                Text('L ${destino.precio.toStringAsFixed(0)}',
                    style: GoogleFonts.poppins(color: AppTheme.verdeBosque, fontWeight: FontWeight.w700, fontSize: 14)),
              ]),
            ),
          ],
        ),
      ),
    );
  }
}

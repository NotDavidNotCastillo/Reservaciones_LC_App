import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../themes/app_theme.dart';
import '../providers/app_provider.dart';

class NotificacionesScreen extends StatelessWidget {
  const NotificacionesScreen({super.key});

  IconData _icono(String tipo) {
    switch (tipo) {
      case 'reserva': return Icons.check_circle_outline;
      case 'oferta':  return Icons.local_fire_department;
      case 'pago':    return Icons.payment;
      case 'nuevo':   return Icons.new_releases_outlined;
      case 'reseña':  return Icons.rate_review_outlined;
      default:        return Icons.notifications_outlined;
    }
  }

  Color _color(String tipo) {
    switch (tipo) {
      case 'reserva': return AppTheme.verdeBosque;
      case 'oferta':  return Colors.orange;
      case 'pago':    return AppTheme.azulMarino;
      case 'nuevo':   return AppTheme.dorado;
      case 'reseña':  return Colors.purple;
      default:        return AppTheme.grisTexto;
    }
  }

  String _tiempo(DateTime f) {
    final d = DateTime.now().difference(f);
    if (d.inMinutes < 60) return 'Hace ${d.inMinutes} min';
    if (d.inHours < 24)   return 'Hace ${d.inHours} horas';
    return 'Hace ${d.inDays} días';
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    return Scaffold(
      backgroundColor: AppTheme.fondoClaro,
      appBar: AppBar(
        title: Text('Notificaciones', style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
        backgroundColor: Colors.white, elevation: 0,
        actions: [TextButton(
          onPressed: () { for (var n in provider.notificaciones) {
            provider.marcarNotificacionLeida(n.id);
          } },
          child: Text('Marcar todas', style: GoogleFonts.poppins(color: AppTheme.verdeBosque, fontSize: 13)))],
      ),
      body: provider.notificaciones.isEmpty
          ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.notifications_none, size: 64, color: AppTheme.grisClaro),
              const SizedBox(height: 12),
              Text('No hay notificaciones', style: GoogleFonts.poppins(color: AppTheme.grisTexto)),
            ]))
          : ListView.builder(
              itemCount: provider.notificaciones.length,
              itemBuilder: (_, i) {
                final n = provider.notificaciones[i];
                return GestureDetector(
                  onTap: () => provider.marcarNotificacionLeida(n.id),
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: n.leida ? Colors.white : AppTheme.verdeLigero,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8)]),
                    child: Row(children: [
                      Container(width: 44, height: 44,
                        decoration: BoxDecoration(color: _color(n.tipo).withValues(alpha: 0.1), shape: BoxShape.circle),
                        child: Icon(_icono(n.tipo), color: _color(n.tipo), size: 22)),
                      const SizedBox(width: 12),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                          Expanded(child: Text(n.titulo, style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 14))),
                          if (!n.leida) Container(width: 8, height: 8, decoration: const BoxDecoration(color: AppTheme.verdeBosque, shape: BoxShape.circle)),
                        ]),
                        const SizedBox(height: 4),
                        Text(n.mensaje, style: GoogleFonts.poppins(fontSize: 12, color: AppTheme.grisTexto)),
                        const SizedBox(height: 4),
                        Text(_tiempo(n.fecha), style: GoogleFonts.poppins(fontSize: 11, color: AppTheme.grisTexto)),
                      ])),
                    ]),
                  ),
                );
              }),
    );
  }
}

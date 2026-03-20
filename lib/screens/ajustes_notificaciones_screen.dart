import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../themes/app_theme.dart';
import '../providers/app_provider.dart';

class AjustesNotificacionesScreen extends StatelessWidget {
  const AjustesNotificacionesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final ajustes = provider.ajustesNotificaciones;

    final opciones = [
      {'key': 'reservas', 'titulo': 'Reservas', 'sub': 'Confirmaciones y cambios en tus reservas', 'icono': Icons.book_online},
      {'key': 'ofertas', 'titulo': 'Ofertas especiales', 'sub': 'Descuentos y promociones exclusivas', 'icono': Icons.local_offer},
      {'key': 'pagos', 'titulo': 'Recordatorios de pago', 'sub': 'Alertas de vencimiento de pagos', 'icono': Icons.payment},
      {'key': 'nuevos', 'titulo': 'Nuevos destinos', 'sub': 'Cuando se agregan nuevos tours', 'icono': Icons.place},
      {'key': 'resenas', 'titulo': 'Resenas', 'sub': 'Actividad en tus resenas publicadas', 'icono': Icons.rate_review},
    ];

    return Scaffold(
      backgroundColor: AppTheme.fondoClaro,
      appBar: AppBar(
        title: Text('Notificaciones', style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
        backgroundColor: Colors.white, elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: AppTheme.verdeLigero, borderRadius: BorderRadius.circular(14)),
            child: Row(children: [
              const Icon(Icons.notifications_active, color: AppTheme.verdeBosque, size: 28),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Notificaciones activadas', style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: AppTheme.verdeBosque)),
                Text('Recibes alertas importantes de tus reservas',
                    style: GoogleFonts.poppins(fontSize: 12, color: AppTheme.verdeBosque)),
              ])),
            ]),
          ),
          const SizedBox(height: 20),
          Text('Tipos de notificacion',
              style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w700, color: AppTheme.oscuro)),
          const SizedBox(height: 12),
          ...opciones.map((op) => Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 6)]),
            child: Row(children: [
              Icon(op['icono'] as IconData, color: AppTheme.verdeBosque, size: 24),
              const SizedBox(width: 14),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(op['titulo'] as String, style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 14)),
                Text(op['sub'] as String, style: GoogleFonts.poppins(fontSize: 12, color: AppTheme.grisTexto)),
              ])),
              Switch(
                value: ajustes[op['key']] ?? true,
                activeThumbColor: AppTheme.verdeBosque,
                onChanged: (v) => provider.setAjusteNotificacion(op['key'] as String, v),
              ),
            ]),
          )),
        ],
      ),
    );
  }
}

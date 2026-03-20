import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../themes/app_theme.dart';
import '../providers/app_provider.dart';
import '../models/models.dart';
import '../services/comprobante_service.dart';
import 'pago_transferencia_screen.dart';

class MisReservasScreen extends StatefulWidget {
  const MisReservasScreen({super.key});
  @override
  State<MisReservasScreen> createState() => _MisReservasScreenState();
}

class _MisReservasScreenState extends State<MisReservasScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tab;

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 3, vsync: this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Escuchar cambios de estado en tiempo real y mostrar snackbar
    final provider = context.read<AppProvider>();
    final estado = provider.ultimoEstadoCambiado;
    if (estado != null) {
      provider.limpiarUltimoEstado();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final esAprobado = estado == 'confirmada';
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Row(children: [
            Icon(esAprobado ? Icons.check_circle : Icons.cancel,
                color: Colors.white, size: 20),
            const SizedBox(width: 10),
            Expanded(child: Text(
              esAprobado
                  ? '✅ ¡Tu pago fue aprobado! Reserva confirmada.'
                  : '❌ Tu comprobante fue rechazado. Contáctanos.',
              style: const TextStyle(color: Colors.white),
            )),
          ]),
          backgroundColor: esAprobado ? AppTheme.verdeBosque : AppTheme.rojo,
          duration: const Duration(seconds: 5),
        ));
      });
    }
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final proximas = provider.reservas
        .where((r) => r.estado == 'confirmada' || r.estado == 'pendiente')
        .toList();
    final completadas =
        provider.reservas.where((r) => r.estado == 'completada').toList();
    final canceladas =
        provider.reservas.where((r) => r.estado == 'cancelada').toList();

    return Scaffold(
      backgroundColor: AppTheme.fondoClaro,
      appBar: AppBar(
        title: Text('Mis Reservas',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
        backgroundColor: Colors.white,
        elevation: 0,
        bottom: TabBar(
          controller: _tab,
          labelColor: AppTheme.verdeBosque,
          unselectedLabelColor: AppTheme.grisTexto,
          indicatorColor: AppTheme.verdeBosque,
          tabs: const [
            Tab(text: 'Próximas'),
            Tab(text: 'Completadas'),
            Tab(text: 'Canceladas'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tab,
        children: [
          _lista(proximas, provider),
          _lista(completadas, provider),
          _lista(canceladas, provider),
        ],
      ),
    );
  }

  Widget _lista(List<Reserva> lista, AppProvider provider) {
    if (lista.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.event_busy, size: 64, color: AppTheme.grisClaro),
            const SizedBox(height: 16),
            Text('No hay reservas aquí',
                style: GoogleFonts.poppins(color: AppTheme.grisTexto)),
          ],
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: lista.length,
      itemBuilder: (_, i) => _ReservaCard(
        reserva: lista[i],
        onCancelar: () => provider.cancelarReserva(lista[i].id),
      ),
    );
  }
}

class _ReservaCard extends StatelessWidget {
  final Reserva reserva;
  final VoidCallback onCancelar;
  const _ReservaCard({required this.reserva, required this.onCancelar});

  Color get _color {
    switch (reserva.estado) {
      case 'confirmada':
        return AppTheme.verdeBosque;
      case 'pendiente':
        return AppTheme.dorado;
      case 'cancelada':
        return AppTheme.rojo;
      default:
        return AppTheme.grisTexto;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, 2),
          )
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  bottomLeft: Radius.circular(16),
                ),
                child: Image.network(
                  reserva.destino.imageUrl,
                  width: 100,
                  height: 100,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    width: 100,
                    height: 100,
                    color: AppTheme.verdeLigero,
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              reserva.destino.nombre,
                              style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.w600, fontSize: 15),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: _color.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              reserva.estado[0].toUpperCase() +
                                  reserva.estado.substring(1),
                              style: GoogleFonts.poppins(
                                color: _color,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${reserva.fechaLlegada.day}/${reserva.fechaLlegada.month}/${reserva.fechaLlegada.year} - ${reserva.fechaSalida.day}/${reserva.fechaSalida.month}/${reserva.fechaSalida.year}',
                        style: GoogleFonts.poppins(
                            fontSize: 12, color: AppTheme.grisTexto),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${reserva.adultos} adultos, ${reserva.ninos} niños',
                        style: GoogleFonts.poppins(
                            fontSize: 12, color: AppTheme.grisTexto),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'L ${reserva.total.toStringAsFixed(0)}',
                        style: GoogleFonts.poppins(
                          color: AppTheme.verdeBosque,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          if (reserva.estado != 'cancelada')
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppTheme.rojo),
                        foregroundColor: AppTheme.rojo,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30)),
                        padding: const EdgeInsets.symmetric(vertical: 8),
                      ),
                      onPressed: onCancelar,
                      child: Text('Cancelar',
                          style: GoogleFonts.poppins(fontSize: 13)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30)),
                        padding: const EdgeInsets.symmetric(vertical: 8),
                      ),
                      onPressed: () => ComprobanteService.generarComprobante(
                          context, reserva),
                      child: Text('Ver Comprobante',
                          style: GoogleFonts.poppins(fontSize: 13)),
                    ),
                  ),
const SizedBox(width: 12),
if (reserva.estado == 'pendiente')
  Expanded(
    child: ElevatedButton.icon(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppTheme.dorado,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30)),
        padding: const EdgeInsets.symmetric(vertical: 8),
      ),
      onPressed: () => Navigator.push(context,
          MaterialPageRoute(builder: (_) =>
              PagoTransferenciaScreen(reserva: reserva))),
      icon: const Icon(Icons.upload, size: 16),
      label: Text('Pagar',
          style: GoogleFonts.poppins(fontSize: 13)),
    ),
  ),



                ],
              ),
            ),
        ],
      ),
    );
  }
}
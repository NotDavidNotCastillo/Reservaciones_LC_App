import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../themes/app_theme.dart';
import '../providers/app_provider.dart';
import '../models/models.dart';
import 'admin_chat_screen.dart';
import 'admin_graficas_screen.dart';
import 'admin_disponibilidad_screen.dart';
import 'admin_comprobantes_screen.dart';


class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});
  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> with SingleTickerProviderStateMixin {
  late TabController _tab;

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() { _tab.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final confirmadas = provider.reservas.where((r) => r.estado == 'confirmada').length;
    final canceladas  = provider.reservas.where((r) => r.estado == 'cancelada').length;
    final pendientes  = provider.reservas.where((r) => r.estado == 'pendiente').length;
    final ingresos    = provider.reservas.where((r) => r.estado == 'confirmada')
        .fold(0.0, (s, r) => s + r.total);

    return Scaffold(
      backgroundColor: AppTheme.fondoClaro,
      appBar: AppBar(
        title: Text('Panel Administrador',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w700, color: Colors.white)),
        backgroundColor: AppTheme.azulMarino,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
  IconButton(
    icon: const Icon(Icons.bar_chart, color: Colors.white),
    onPressed: () => Navigator.push(context,
        MaterialPageRoute(builder: (_) => const AdminGraficasScreen())),
    tooltip: 'Gráficas',
  ),
  IconButton(
    icon: const Icon(Icons.chat, color: Colors.white),
    onPressed: () => Navigator.push(context,
        MaterialPageRoute(builder: (_) => const AdminChatScreen())),
    tooltip: 'Chats de soporte',
  ),
  IconButton(
  icon: const Icon(Icons.event_available, color: Colors.white),
  onPressed: () => Navigator.push(context,
      MaterialPageRoute(builder: (_) => const AdminDisponibilidadScreen())),
  tooltip: 'Disponibilidad',
),

IconButton(
  icon: const Icon(Icons.receipt_long, color: Colors.white),
  onPressed: () => Navigator.push(context,
      MaterialPageRoute(builder: (_) => const AdminComprobantesScreen())),
  tooltip: 'Comprobantes',
),
],     
        bottom: TabBar(
          controller: _tab,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white54,
          indicatorColor: AppTheme.dorado,
          tabs: const [
            Tab(icon: Icon(Icons.dashboard), text: 'Dashboard'),
            Tab(icon: Icon(Icons.book_online), text: 'Reservas'),
            Tab(icon: Icon(Icons.place), text: 'Destinos'),
            Tab(icon: Icon(Icons.bar_chart), text: 'Estadisticas'),
          ],
        ),
      ),
      body: TabBarView(controller: _tab, children: [
        _Dashboard(confirmadas: confirmadas, canceladas: canceladas,
            pendientes: pendientes, ingresos: ingresos, provider: provider),
        _TabReservas(provider: provider),
        _TabDestinos(provider: provider),
        _TabEstadisticas(confirmadas: confirmadas, canceladas: canceladas,
            pendientes: pendientes, ingresos: ingresos, provider: provider),
      ]),
    );
  }
}

// ─── DASHBOARD ────────────────────────────────────────────────────────────────
class _Dashboard extends StatelessWidget {
  final int confirmadas, canceladas, pendientes;
  final double ingresos;
  final AppProvider provider;
  const _Dashboard({required this.confirmadas, required this.canceladas,
      required this.pendientes, required this.ingresos, required this.provider});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Resumen General',
            style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w700, color: AppTheme.oscuro)),
        const SizedBox(height: 16),
        Row(children: [
          Expanded(child: _StatCard('Total Reservas', '${provider.reservas.length}', Icons.book_online, AppTheme.verdeBosque)),
          const SizedBox(width: 12),
          Expanded(child: _StatCard('Destinos', '${provider.destinos.length}', Icons.place, AppTheme.azulMarino)),
        ]),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: _StatCard('Confirmadas', '$confirmadas', Icons.check_circle, Colors.green)),
          const SizedBox(width: 12),
          Expanded(child: _StatCard('Pendientes', '$pendientes', Icons.pending, AppTheme.dorado)),
        ]),
        const SizedBox(height: 12),
        Container(width: double.infinity, padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [AppTheme.verdeBosque, AppTheme.azulMarino]),
            borderRadius: BorderRadius.circular(16)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Icon(Icons.attach_money, color: Colors.white, size: 32),
            const SizedBox(height: 8),
            Text('Ingresos Totales Confirmados',
                style: GoogleFonts.poppins(color: Colors.white70, fontSize: 13)),
            Text('L ${ingresos.toStringAsFixed(0)}',
                style: GoogleFonts.poppins(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w700)),
          ])),
        const SizedBox(height: 24),
        Text('Ultimas Reservas',
            style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700, color: AppTheme.oscuro)),
        const SizedBox(height: 12),
        provider.reservas.isEmpty
            ? _emptyBox('No hay reservas aun')
            : Column(children: provider.reservas.take(3).map((r) =>
                _MiniReservaCard(reserva: r)).toList()),
      ]),
    );
  }
}

// ─── TAB RESERVAS ─────────────────────────────────────────────────────────────
class _TabReservas extends StatefulWidget {
  final AppProvider provider;
  const _TabReservas({required this.provider});
  @override
  State<_TabReservas> createState() => _TabReservasState();
}

class _TabReservasState extends State<_TabReservas> {
  String _filtro = 'Todas';

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final lista = _filtro == 'Todas'
        ? provider.reservas
        : provider.reservas.where((r) => r.estado == _filtro.toLowerCase()).toList();

    return Column(children: [
      Container(color: Colors.white, padding: const EdgeInsets.all(12),
        child: SingleChildScrollView(scrollDirection: Axis.horizontal,
          child: Row(children: ['Todas', 'Confirmada', 'Pendiente', 'Cancelada'].map((f) {
            final sel = f == _filtro;
            return GestureDetector(
              onTap: () => setState(() => _filtro = f),
              child: Container(
                margin: const EdgeInsets.only(right: 8),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: sel ? AppTheme.azulMarino : Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: sel ? AppTheme.azulMarino : AppTheme.grisClaro),
                ),
                child: Text(f, style: GoogleFonts.poppins(fontSize: 12,
                    color: sel ? Colors.white : AppTheme.grisTexto, fontWeight: FontWeight.w500)),
              ),
            );
          }).toList()),
        )),
      Expanded(
        child: lista.isEmpty
            ? _emptyBox('No hay reservas en este estado')
            : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: lista.length,
                itemBuilder: (_, i) => _AdminReservaCard(
                    reserva: lista[i],
                    onEstado: (e) => provider.actualizarEstadoReserva(lista[i].id, e))),
      ),
    ]);
  }
}

// ─── TAB DESTINOS ─────────────────────────────────────────────────────────────
class _TabDestinos extends StatelessWidget {
  final AppProvider provider;
  const _TabDestinos({required this.provider});

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Container(color: Colors.white, padding: const EdgeInsets.all(16),
        child: SizedBox(width: double.infinity,
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.azulMarino),
            onPressed: () => _mostrarDialogoDestino(context, provider),
            icon: const Icon(Icons.add),
            label: Text('Agregar Destino', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
          ))),
      Expanded(
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: provider.destinos.length,
          itemBuilder: (_, i) {
            final d = provider.destinos[i];
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14),
                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8)]),
              child: Row(children: [
                ClipRRect(borderRadius: BorderRadius.circular(10),
                  child: Image.network(d.imageUrl, width: 65, height: 65, fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) =>
                          Container(width: 65, height: 65, color: AppTheme.verdeLigero))),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(d.nombre, style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 14)),
                  Text(d.ubicacion, style: GoogleFonts.poppins(fontSize: 12, color: AppTheme.grisTexto)),
                  Row(children: [
                    Text('L ${d.precio.toStringAsFixed(0)}',
                        style: GoogleFonts.poppins(color: AppTheme.verdeBosque, fontWeight: FontWeight.w700)),
                    if (d.oferta) ...[
                      const SizedBox(width: 8),
                      Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(color: AppTheme.dorado, borderRadius: BorderRadius.circular(10)),
                        child: Text('-${d.descuento}%', style: GoogleFonts.poppins(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700))),
                    ],
                  ]),
                ])),
                Column(children: [
                  IconButton(
                    icon: const Icon(Icons.edit, color: AppTheme.azulMarino),
                    onPressed: () => _mostrarDialogoDestino(context, provider, destino: d),
                  ),
                ]),
              ]),
            );
          },
        ),
      ),
    ]);
  }

  static void _mostrarDialogoDestino(BuildContext context, AppProvider provider,
      {Destino? destino}) {
    final nombreCtrl = TextEditingController(text: destino?.nombre ?? '');
    final ubicacionCtrl = TextEditingController(text: destino?.ubicacion ?? '');
    final precioCtrl = TextEditingController(text: destino?.precio.toString() ?? '');
    final imagenCtrl = TextEditingController(text: destino?.imageUrl ?? '');
    final descripCtrl = TextEditingController(text: destino?.descripcion ?? '');
    bool tieneOferta = destino?.oferta ?? false;
    int descuento = destino?.descuento ?? 0;
    String categoria = destino?.categoria ?? 'Tours';

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: Text(destino == null ? 'Agregar Destino' : 'Editar Destino',
              style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
          content: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              _campoDialog('Nombre del destino', nombreCtrl),
              const SizedBox(height: 10),
              _campoDialog('Ubicacion', ubicacionCtrl),
              const SizedBox(height: 10),
              _campoDialog('Precio (L)', precioCtrl, tipo: TextInputType.number),
              const SizedBox(height: 10),
              _campoDialog('URL de imagen', imagenCtrl),
              const SizedBox(height: 10),
              _campoDialog('Descripcion', descripCtrl, maxLines: 3),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                initialValue: categoria,
                decoration: InputDecoration(labelText: 'Categoria',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8))),
                items: ['Hoteles', 'Tours', 'Paquetes', 'Ofertas', 'Playas']
                    .map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                onChanged: (v) => setS(() => categoria = v!),
              ),
              const SizedBox(height: 10),
              SwitchListTile(
                title: Text('Tiene oferta', style: GoogleFonts.poppins()),
                value: tieneOferta,
                activeThumbColor: AppTheme.verdeBosque,
                onChanged: (v) => setS(() => tieneOferta = v),
              ),
              if (tieneOferta) ...[
                Text('Descuento: $descuento%', style: GoogleFonts.poppins()),
                Slider(
                  value: descuento.toDouble(),
                  min: 0, max: 50, divisions: 10,
                  activeColor: AppTheme.verdeBosque,
                  label: '$descuento%',
                  onChanged: (v) => setS(() => descuento = v.round()),
                ),
              ],
            ]),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
            ElevatedButton(
              onPressed: () {
                if (nombreCtrl.text.isEmpty) return;
                final nuevo = Destino(
                  id: destino?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
                  nombre: nombreCtrl.text,
                  ubicacion: ubicacionCtrl.text,
                  precio: double.tryParse(precioCtrl.text) ?? 0,
                  rating: destino?.rating ?? 4.5,
                  resenas: destino?.resenas ?? 0,
                  descripcion: descripCtrl.text,
                  imageUrl: imagenCtrl.text.isNotEmpty
                      ? imagenCtrl.text
                      : 'https://images.unsplash.com/photo-1559827291-72ee739d0d9a?w=800',
                  duracion: destino?.duracion ?? '1 dia',
                  incluye: destino?.incluye ?? ['Guia', 'Transporte'],
                  itinerario: destino?.itinerario ?? ['Dia 1: Tour completo'],
                  categoria: categoria,
                  oferta: tieneOferta,
                  descuento: descuento,
                );
                if (destino == null) {
                  provider.agregarDestino(nuevo);
                } else {
                  provider.actualizarDestino(nuevo);
                }
                Navigator.pop(ctx);
              },
              child: Text(destino == null ? 'Agregar' : 'Guardar'),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _campoDialog(String label, TextEditingController ctrl,
      {TextInputType tipo = TextInputType.text, int maxLines = 1}) {
    return TextField(
      controller: ctrl,
      keyboardType: tipo,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }
}

// ─── TAB ESTADÍSTICAS ─────────────────────────────────────────────────────────
class _TabEstadisticas extends StatelessWidget {
  final int confirmadas, canceladas, pendientes;
  final double ingresos;
  final AppProvider provider;
  const _TabEstadisticas({required this.confirmadas, required this.canceladas,
      required this.pendientes, required this.ingresos, required this.provider});

  @override
  Widget build(BuildContext context) {
    final total = provider.reservas.length;
    final pctConfirmadas = total > 0 ? confirmadas / total : 0.0;
    final pctCanceladas  = total > 0 ? canceladas  / total : 0.0;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Estadisticas de Reservas',
            style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w700, color: AppTheme.oscuro)),
        const SizedBox(height: 16),

        // Barras de progreso
        _barraEstadistica('Confirmadas', confirmadas, total, AppTheme.verdeBosque, pctConfirmadas),
        const SizedBox(height: 12),
        _barraEstadistica('Canceladas', canceladas, total, AppTheme.rojo, pctCanceladas),
        const SizedBox(height: 12),
        _barraEstadistica('Pendientes', pendientes, total, AppTheme.dorado,
            total > 0 ? pendientes / total : 0.0),
        const SizedBox(height: 24),

        Text('Ingresos por Destino',
            style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700, color: AppTheme.oscuro)),
        const SizedBox(height: 12),

        // Tabla de ingresos por destino
        Container(decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8)]),
          child: Column(children: [
            Container(padding: const EdgeInsets.all(14),
              decoration: const BoxDecoration(color: AppTheme.azulMarino,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
              child: Row(children: [
                Expanded(child: Text('Destino', style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13))),
                Text('Reservas', style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13)),
                const SizedBox(width: 16),
                Text('Ingresos', style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13)),
              ])),
            ...provider.destinos.map((d) {
              final resDestino = provider.reservas.where((r) => r.destino.id == d.id && r.estado == 'confirmada').toList();
              final ingDestino = resDestino.fold(0.0, (s, r) => s + r.total);
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppTheme.grisClaro))),
                child: Row(children: [
                  Expanded(child: Text(d.nombre, style: GoogleFonts.poppins(fontSize: 13))),
                  Text('${resDestino.length}', style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600)),
                  const SizedBox(width: 28),
                  Text('L ${ingDestino.toStringAsFixed(0)}',
                      style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.verdeBosque)),
                ]),
              );
            }),
          ])),
        const SizedBox(height: 20),
      ]),
    );
  }

  Widget _barraEstadistica(String label, int valor, int total, Color color, double pct) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8)]),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(label, style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
          Text('$valor / $total', style: GoogleFonts.poppins(color: AppTheme.grisTexto, fontSize: 13)),
        ]),
        const SizedBox(height: 8),
        ClipRRect(borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: pct, minHeight: 10,
            backgroundColor: AppTheme.grisClaro, color: color,
          )),
        const SizedBox(height: 4),
        Text('${(pct * 100).toStringAsFixed(1)}%',
            style: GoogleFonts.poppins(color: color, fontSize: 12, fontWeight: FontWeight.w600)),
      ]),
    );
  }
}

// ─── WIDGETS COMPARTIDOS ──────────────────────────────────────────────────────
Widget _emptyBox(String msg) {
  return Center(child: Padding(
    padding: const EdgeInsets.all(40),
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      const Icon(Icons.inbox, size: 56, color: AppTheme.grisClaro),
      const SizedBox(height: 12),
      Text(msg, style: GoogleFonts.poppins(color: AppTheme.grisTexto), textAlign: TextAlign.center),
    ]),
  ));
}

class _StatCard extends StatelessWidget {
  final String titulo, valor; final IconData icono; final Color color;
  const _StatCard(this.titulo, this.valor, this.icono, this.color);
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16),
      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8)]),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(icono, color: color, size: 28), const SizedBox(height: 8),
      Text(valor, style: GoogleFonts.poppins(fontSize: 26, fontWeight: FontWeight.w700, color: color)),
      Text(titulo, style: GoogleFonts.poppins(fontSize: 12, color: AppTheme.grisTexto)),
    ]),
  );
}

class _MiniReservaCard extends StatelessWidget {
  final Reserva reserva;
  const _MiniReservaCard({required this.reserva});
  @override
  Widget build(BuildContext context) {
    Color c;
    switch (reserva.estado) {
      case 'confirmada': c = AppTheme.verdeBosque; break;
      case 'cancelada':  c = AppTheme.rojo; break;
      default: c = AppTheme.dorado;
    }
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 6)]),
      child: Row(children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(reserva.destino.nombre, style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 13)),
          Text(reserva.nombreContacto, style: GoogleFonts.poppins(fontSize: 12, color: AppTheme.grisTexto)),
        ])),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(color: c.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)),
            child: Text(reserva.estado[0].toUpperCase() + reserva.estado.substring(1),
                style: GoogleFonts.poppins(color: c, fontSize: 11, fontWeight: FontWeight.w600))),
          Text('L ${reserva.total.toStringAsFixed(0)}',
              style: GoogleFonts.poppins(color: AppTheme.verdeBosque, fontWeight: FontWeight.w700, fontSize: 13)),
        ]),
      ]),
    );
  }
}

class _AdminReservaCard extends StatelessWidget {
  final Reserva reserva;
  final Function(String) onEstado;
  const _AdminReservaCard({required this.reserva, required this.onEstado});

  Color get _color {
    switch (reserva.estado) {
      case 'confirmada': return AppTheme.verdeBosque;
      case 'pendiente':  return AppTheme.dorado;
      case 'cancelada':  return AppTheme.rojo;
      default: return AppTheme.grisTexto;
    }
  }

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 12), padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14),
      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8)]),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Expanded(child: Text(reserva.destino.nombre,
            style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 15))),
        Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(color: _color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(20)),
          child: Text(reserva.estado[0].toUpperCase() + reserva.estado.substring(1),
              style: GoogleFonts.poppins(color: _color, fontSize: 12, fontWeight: FontWeight.w600))),
      ]),
      const SizedBox(height: 6),
      Text('👤 ${reserva.nombreContacto}', style: GoogleFonts.poppins(fontSize: 13, color: AppTheme.grisTexto)),
      Text('📧 ${reserva.email}', style: GoogleFonts.poppins(fontSize: 12, color: AppTheme.grisTexto)),
      Text('👥 ${reserva.adultos} adultos, ${reserva.ninos} ninos',
          style: GoogleFonts.poppins(fontSize: 12, color: AppTheme.grisTexto)),
      Text('📅 ${reserva.fechaLlegada.day}/${reserva.fechaLlegada.month} - ${reserva.fechaSalida.day}/${reserva.fechaSalida.month}/${reserva.fechaSalida.year}',
          style: GoogleFonts.poppins(fontSize: 12, color: AppTheme.grisTexto)),
      Text('💰 L ${reserva.total.toStringAsFixed(0)}',
          style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w700, color: AppTheme.verdeBosque)),
      const SizedBox(height: 10),
      Row(children: [
        Expanded(child: OutlinedButton(
          style: OutlinedButton.styleFrom(side: const BorderSide(color: AppTheme.verdeBosque),
              foregroundColor: AppTheme.verdeBosque,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              padding: const EdgeInsets.symmetric(vertical: 8)),
          onPressed: () => onEstado('confirmada'),
          child: Text('Confirmar', style: GoogleFonts.poppins(fontSize: 12)))),
        const SizedBox(width: 8),
        Expanded(child: OutlinedButton(
          style: OutlinedButton.styleFrom(side: const BorderSide(color: AppTheme.rojo),
              foregroundColor: AppTheme.rojo,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              padding: const EdgeInsets.symmetric(vertical: 8)),
          onPressed: () => onEstado('cancelada'),
          child: Text('Cancelar', style: GoogleFonts.poppins(fontSize: 12)))),
      ]),
    ]),
  );
}

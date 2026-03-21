import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:table_calendar/table_calendar.dart';
import '../themes/app_theme.dart';
import '../providers/app_provider.dart';
import '../models/models.dart';
import '../services/disponibilidad_service.dart';

class AdminDisponibilidadScreen extends StatefulWidget {
  const AdminDisponibilidadScreen({super.key});

  @override
  State<AdminDisponibilidadScreen> createState() =>
      _AdminDisponibilidadScreenState();
}

class _AdminDisponibilidadScreenState
    extends State<AdminDisponibilidadScreen> {
  Destino? _destinoSeleccionado;
  DateTime _mesFoco = DateTime.now();
  Map<String, Map<String, dynamic>> _disponibilidad = {};
  bool _cargando = false;
  DateTime? _fechaSeleccionada;
  RealtimeChannel? _canal; // ← NUEVO

  @override
  void dispose() {
    _canal?.unsubscribe(); // ← NUEVO
    super.dispose();
  }

  // ── Tiempo real: recarga el mes cuando cambia disponibilidad ──────────────
  void _suscribirRealtime(String destinoId) {
    _canal?.unsubscribe();
    _canal = Supabase.instance.client
        .channel('disponibilidad_$destinoId')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'disponibilidad',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'destino_id',
            value: destinoId,
          ),
          callback: (payload) {
            final nuevo = payload.newRecord;
            final fecha = nuevo['fecha'] as String?;
            if (fecha != null && mounted) {
              setState(() {
                _disponibilidad[fecha] = {
                  'destino_id': nuevo['destino_id'],
                  'cupos_total': nuevo['cupos_total'] ?? 10,
                  'cupos_reservados': nuevo['cupos_reservados'] ?? 0,
                  'bloqueado': nuevo['bloqueado'] ?? false,
                };
              });
            }
          },
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.update,
          schema: 'public',
          table: 'disponibilidad',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'destino_id',
            value: destinoId,
          ),
          callback: (payload) {
            final actualizado = payload.newRecord;
            final fecha = actualizado['fecha'] as String?;
            if (fecha != null && mounted) {
              setState(() {
                _disponibilidad[fecha] = {
                  'destino_id': actualizado['destino_id'],
                  'cupos_total': actualizado['cupos_total'] ?? 10,
                  'cupos_reservados': actualizado['cupos_reservados'] ?? 0,
                  'bloqueado': actualizado['bloqueado'] ?? false,
                };
              });
            }
          },
        )
        .subscribe();
  }

  Future<void> _cargarDisponibilidad() async {
    if (_destinoSeleccionado == null) return;
    setState(() => _cargando = true);
    final data = await DisponibilidadService.obtenerDisponibilidad(
        _destinoSeleccionado!.id, _mesFoco);
    if (mounted) {
      setState(() {
        _disponibilidad = data;
        _cargando = false;
      });
    }
  }

  Color _colorFecha(DateTime fecha) {
    final key = fecha.toIso8601String().substring(0, 10);
    final info = _disponibilidad[key];
    if (info == null) return AppTheme.verdeBosque;
    if (info['bloqueado'] == true) return AppTheme.rojo;
    final total = info['cupos_total'] as int;
    final reservados = info['cupos_reservados'] as int;
    final libres = total - reservados;
    final pct = total > 0 ? libres / total : 1.0;
    if (libres <= 0) return AppTheme.rojo;
    if (pct <= 0.3) return AppTheme.dorado;
    return AppTheme.verdeBosque;
  }

  void _mostrarEditorFecha(DateTime fecha) {
    final key = fecha.toIso8601String().substring(0, 10);
    final info = _disponibilidad[key];
    bool bloqueado = info?['bloqueado'] ?? false;
    int cupos = info?['cupos_total'] ?? 10;
    final reservados = info?['cupos_reservados'] ?? 0;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => StatefulBuilder(
        builder: (ctx, setS) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom,
            left: 24, right: 24, top: 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Configurar ${fecha.day}/${fecha.month}/${fecha.year}',
                    style: GoogleFonts.poppins(
                        fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.fondoClaro,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(children: [
                  const Icon(Icons.people, color: AppTheme.grisTexto, size: 18),
                  const SizedBox(width: 8),
                  Text('Cupos reservados: $reservados',
                      style: GoogleFonts.poppins(
                          fontSize: 13, color: AppTheme.grisTexto)),
                ]),
              ),
              const SizedBox(height: 16),

              Text('Cupos totales:',
                  style: GoogleFonts.poppins(
                      fontSize: 14, fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Row(children: [
                IconButton(
                  onPressed: () {
                    if (cupos > 1) setS(() => cupos--);
                  },
                  icon: const Icon(Icons.remove_circle_outline,
                      color: AppTheme.rojo),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 20, vertical: 8),
                  decoration: BoxDecoration(
                    border: Border.all(color: AppTheme.grisClaro),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text('$cupos',
                      style: GoogleFonts.poppins(
                          fontSize: 18, fontWeight: FontWeight.w700)),
                ),
                IconButton(
                  onPressed: () => setS(() => cupos++),
                  icon: const Icon(Icons.add_circle_outline,
                      color: AppTheme.verdeBosque),
                ),
              ]),
              const SizedBox(height: 16),

              SwitchListTile(
                title: Text('Bloquear esta fecha',
                    style: GoogleFonts.poppins(
                        fontSize: 14, fontWeight: FontWeight.w500)),
                subtitle: Text(
                  'Nadie podrá reservar este día',
                  style: GoogleFonts.poppins(
                      fontSize: 12, color: AppTheme.grisTexto),
                ),
                value: bloqueado,
                activeColor: AppTheme.rojo,
                onChanged: (v) => setS(() => bloqueado = v),
                contentPadding: EdgeInsets.zero,
              ),
              const SizedBox(height: 16),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    await DisponibilidadService.actualizarCupos(
                        _destinoSeleccionado!.id, fecha, cupos);
                    await DisponibilidadService.bloquearFecha(
                        _destinoSeleccionado!.id, fecha, bloqueado);
                    if (ctx.mounted) Navigator.pop(ctx);
                    // El canal RT actualizará el calendario automáticamente
                    // pero hacemos fetch de respaldo por si acaso
                    await _cargarDisponibilidad();
                  },
                  child: Text('Guardar cambios',
                      style:
                          GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final destinos = provider.destinos;

    return Scaffold(
      backgroundColor: AppTheme.fondoClaro,
      appBar: AppBar(
        title: Text('Disponibilidad',
            style: GoogleFonts.poppins(
                fontWeight: FontWeight.w700, color: Colors.white)),
        backgroundColor: AppTheme.azulMarino,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Column(children: [
        // ── Indicador tiempo real (solo visible si hay destino seleccionado) ──
        if (_destinoSeleccionado != null)
          Container(
            width: double.infinity,
            color: AppTheme.verdeBosque.withOpacity(0.08),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Row(children: [
              Container(
                width: 8, height: 8,
                decoration: const BoxDecoration(
                    color: AppTheme.verdeBosque, shape: BoxShape.circle),
              ),
              const SizedBox(width: 8),
              Text('Calendario sincronizado en tiempo real',
                  style: GoogleFonts.poppins(
                      fontSize: 11, color: AppTheme.verdeBosque)),
            ]),
          ),

        // ── SELECTOR DE DESTINO ─────────────────────────────────────────────
        Container(
          color: Colors.white,
          padding: const EdgeInsets.all(16),
          child: DropdownButtonFormField<Destino>(
            value: _destinoSeleccionado,
            decoration: InputDecoration(
              labelText: 'Seleccionar destino',
              labelStyle: GoogleFonts.poppins(color: AppTheme.grisTexto),
              border:
                  OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              prefixIcon:
                  const Icon(Icons.place, color: AppTheme.verdeBosque),
            ),
            items: destinos
                .map((d) => DropdownMenuItem(
                      value: d,
                      child:
                          Text(d.nombre, style: GoogleFonts.poppins(fontSize: 14)),
                    ))
                .toList(),
            onChanged: (d) {
              setState(() {
                _destinoSeleccionado = d;
                _disponibilidad = {};
              });
              if (d != null) {
                _suscribirRealtime(d.id); // ← NUEVO: suscribir al cambiar destino
                _cargarDisponibilidad();
              }
            },
          ),
        ),

        if (_destinoSeleccionado == null)
          Expanded(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.calendar_month,
                      size: 64, color: AppTheme.grisClaro),
                  const SizedBox(height: 16),
                  Text(
                      'Selecciona un destino para\ngestionar su disponibilidad',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(color: AppTheme.grisTexto)),
                ],
              ),
            ),
          )
        else
          Expanded(
            child: SingleChildScrollView(
              child: Column(children: [
                // ── LEYENDA ─────────────────────────────────────────────────
                Container(
                  color: Colors.white,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _leyenda(AppTheme.verdeBosque, 'Disponible'),
                      const SizedBox(width: 16),
                      _leyenda(AppTheme.dorado, 'Casi lleno'),
                      const SizedBox(width: 16),
                      _leyenda(AppTheme.rojo, 'Agotado/Bloqueado'),
                    ],
                  ),
                ),

                // ── CALENDARIO ──────────────────────────────────────────────
                Container(
                  color: Colors.white,
                  padding: const EdgeInsets.all(8),
                  child: _cargando
                      ? const Padding(
                          padding: EdgeInsets.all(32),
                          child: CircularProgressIndicator(),
                        )
                      : TableCalendar(
                          firstDay: DateTime.now()
                              .subtract(const Duration(days: 365)),
                          lastDay:
                              DateTime.now().add(const Duration(days: 365)),
                          focusedDay: _mesFoco,
                          selectedDayPredicate: (day) =>
                              _fechaSeleccionada != null &&
                              isSameDay(day, _fechaSeleccionada!),
                          onDaySelected: (sel, _) {
                            setState(() => _fechaSeleccionada = sel);
                            _mostrarEditorFecha(sel);
                          },
                          onPageChanged: (fecha) {
                            setState(() => _mesFoco = fecha);
                            _cargarDisponibilidad();
                          },
                          calendarBuilders: CalendarBuilders(
                            defaultBuilder: (ctx, day, _) => _DiaAdmin(
                              dia: day,
                              color: _colorFecha(day),
                              info: _disponibilidad[
                                  day.toIso8601String().substring(0, 10)],
                            ),
                          ),
                          calendarStyle: const CalendarStyle(
                            todayDecoration: BoxDecoration(
                              color: AppTheme.azulMarino,
                              shape: BoxShape.circle,
                            ),
                          ),
                          headerStyle: HeaderStyle(
                            formatButtonVisible: false,
                            titleCentered: true,
                            titleTextStyle: GoogleFonts.poppins(
                                fontWeight: FontWeight.w600, fontSize: 15),
                          ),
                        ),
                ),

                const SizedBox(height: 16),

                // ── RESUMEN DEL MES ─────────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Resumen del mes',
                        style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.oscuro),
                      ),
                      const SizedBox(height: 12),
                      Row(children: [
                        Expanded(
                            child: _TarjetaResumen(
                          titulo: 'Días disponibles',
                          valor: '${_contarDias(AppTheme.verdeBosque)}',
                          color: AppTheme.verdeBosque,
                          icono: Icons.check_circle,
                        )),
                        const SizedBox(width: 12),
                        Expanded(
                            child: _TarjetaResumen(
                          titulo: 'Casi llenos',
                          valor: '${_contarDias(AppTheme.dorado)}',
                          color: AppTheme.dorado,
                          icono: Icons.warning,
                        )),
                        const SizedBox(width: 12),
                        Expanded(
                            child: _TarjetaResumen(
                          titulo: 'Agotados',
                          valor: '${_contarDias(AppTheme.rojo)}',
                          color: AppTheme.rojo,
                          icono: Icons.block,
                        )),
                      ]),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
              ]),
            ),
          ),
      ]),
    );
  }

  int _contarDias(Color color) {
    int count = 0;
    final diasEnMes =
        DateTime(_mesFoco.year, _mesFoco.month + 1, 0).day;
    for (int i = 1; i <= diasEnMes; i++) {
      final fecha = DateTime(_mesFoco.year, _mesFoco.month, i);
      if (_colorFecha(fecha) == color) count++;
    }
    return count;
  }

  Widget _leyenda(Color color, String texto) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
              width: 12,
              height: 12,
              decoration:
                  BoxDecoration(color: color, shape: BoxShape.circle)),
          const SizedBox(width: 4),
          Text(texto,
              style: GoogleFonts.poppins(
                  fontSize: 11, color: AppTheme.grisTexto)),
        ],
      );
}

class _DiaAdmin extends StatelessWidget {
  final DateTime dia;
  final Color color;
  final Map<String, dynamic>? info;

  const _DiaAdmin({
    required this.dia,
    required this.color,
    required this.info,
  });

  @override
  Widget build(BuildContext context) {
    final libres = info != null
        ? (info!['cupos_total'] as int) - (info!['cupos_reservados'] as int)
        : null;

    return Container(
      margin: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        shape: BoxShape.circle,
        border: Border.all(color: color, width: 1),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('${dia.day}',
              style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: color)),
          if (libres != null)
            Text('$libres',
                style: TextStyle(
                    fontSize: 8,
                    color: color,
                    fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

class _TarjetaResumen extends StatelessWidget {
  final String titulo, valor;
  final Color color;
  final IconData icono;

  const _TarjetaResumen({
    required this.titulo,
    required this.valor,
    required this.color,
    required this.icono,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.05), blurRadius: 8)
        ],
      ),
      child: Column(children: [
        Icon(icono, color: color, size: 24),
        const SizedBox(height: 6),
        Text(valor,
            style: GoogleFonts.poppins(
                fontSize: 22, fontWeight: FontWeight.w700, color: color)),
        Text(titulo,
            style: GoogleFonts.poppins(
                fontSize: 10, color: AppTheme.grisTexto),
            textAlign: TextAlign.center),
      ]),
    );
  }
}
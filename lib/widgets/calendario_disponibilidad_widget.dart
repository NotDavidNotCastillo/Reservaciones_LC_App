import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:table_calendar/table_calendar.dart';
import '../themes/app_theme.dart';
import '../models/models.dart';
import '../services/disponibilidad_service.dart';

// ── WIDGET CALENDARIO CON DISPONIBILIDAD ──────────────────────────────────────
class CalendarioDisponibilidad extends StatefulWidget {
  final Destino destino;
  final DateTime? llegada;
  final DateTime? salida;
  final int personas;
  final Function(DateTime?, DateTime?) onRangoSeleccionado;

  const CalendarioDisponibilidad({
    super.key,
    required this.destino,
    required this.llegada,
    required this.salida,
    required this.personas,
    required this.onRangoSeleccionado,
  });

  @override
  State<CalendarioDisponibilidad> createState() =>
      _CalendarioDisponibilidadState();
}

class _CalendarioDisponibilidadState
    extends State<CalendarioDisponibilidad> {
  DateTime _mesFoco = DateTime.now();
  Map<String, Map<String, dynamic>> _disponibilidad = {};
  bool _cargando = true;

  @override
  void initState() {
    super.initState();
    _cargarDisponibilidad();
  }

  Future<void> _cargarDisponibilidad() async {
    setState(() => _cargando = true);
    final data = await DisponibilidadService.obtenerDisponibilidad(
        widget.destino.id, _mesFoco);
    if (mounted) {
      setState(() {
        _disponibilidad = data;
        _cargando = false;
      });
    }
  }

  // ── COLOR SEGÚN DISPONIBILIDAD ────────────────────────────────────────────
  Color _colorFecha(DateTime fecha) {
    if (fecha.isBefore(DateTime.now().subtract(const Duration(days: 1)))) {
      return Colors.grey.shade300;
    }
    final key = fecha.toIso8601String().substring(0, 10);
    final info = _disponibilidad[key];

    if (info == null) return AppTheme.verdeBosque; // Disponible

    if (info['bloqueado'] == true) return AppTheme.rojo; // Bloqueado

    final total = info['cupos_total'] as int;
    final reservados = info['cupos_reservados'] as int;
    final libres = total - reservados;
    final pct = total > 0 ? libres / total : 1.0;

    if (libres <= 0) return AppTheme.rojo;        // Agotado
    if (pct <= 0.3) return AppTheme.dorado;       // Casi lleno
    return AppTheme.verdeBosque;                   // Disponible
  }

  // ── TEXTO CUPOS ───────────────────────────────────────────────────────────
  String? _textoCupos(DateTime fecha) {
    final key = fecha.toIso8601String().substring(0, 10);
    final info = _disponibilidad[key];
    if (info == null) return null;
    if (info['bloqueado'] == true) return null;
    final libres =
        (info['cupos_total'] as int) - (info['cupos_reservados'] as int);
    if (libres <= 0) return '0';
    return '$libres';
  }

  bool _fechaBloqueada(DateTime fecha) {
    if (fecha.isBefore(DateTime.now().subtract(const Duration(days: 1)))) {
      return true;
    }
    final key = fecha.toIso8601String().substring(0, 10);
    final info = _disponibilidad[key];
    if (info == null) return false;
    if (info['bloqueado'] == true) return true;
    final libres =
        (info['cupos_total'] as int) - (info['cupos_reservados'] as int);
    return libres < widget.personas;
  }

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      // ── LEYENDA ─────────────────────────────────────────────────────────
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _leyenda(AppTheme.verdeBosque, 'Disponible'),
            const SizedBox(width: 16),
            _leyenda(AppTheme.dorado, 'Casi lleno'),
            const SizedBox(width: 16),
            _leyenda(AppTheme.rojo, 'Agotado'),
          ],
        ),
      ),

      // ── CALENDARIO ──────────────────────────────────────────────────────
      _cargando
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: CircularProgressIndicator(),
              ),
            )
          : TableCalendar(
              firstDay: DateTime.now(),
              lastDay: DateTime.now().add(const Duration(days: 365)),
              focusedDay: _mesFoco,
              rangeStartDay: widget.llegada,
              rangeEndDay: widget.salida,
              rangeSelectionMode: RangeSelectionMode.toggledOn,
              onPageChanged: (fecha) {
                setState(() => _mesFoco = fecha);
                _cargarDisponibilidad();
              },
              enabledDayPredicate: (day) => !_fechaBloqueada(day),
              onDaySelected: (sel, _) {
                if (_fechaBloqueada(sel)) return;
                DateTime? llegada = widget.llegada;
                DateTime? salida = widget.salida;

                if (llegada == null ||
                    (llegada != null && salida != null)) {
                  llegada = sel;
                  salida = null;
                } else {
                  if (sel.isAfter(llegada)) {
                    salida = sel;
                  } else {
                    llegada = sel;
                    salida = null;
                  }
                }
                widget.onRangoSeleccionado(llegada, salida);
              },
              calendarBuilders: CalendarBuilders(
                defaultBuilder: (ctx, day, _) =>
                    _DiaWidget(
                  dia: day,
                  color: _colorFecha(day),
                  cupos: _textoCupos(day),
                  seleccionado: false,
                  enRango: false,
                  bloqueado: _fechaBloqueada(day),
                ),
                selectedBuilder: (ctx, day, _) =>
                    _DiaWidget(
                  dia: day,
                  color: AppTheme.verdeBosque,
                  cupos: _textoCupos(day),
                  seleccionado: true,
                  enRango: false,
                  bloqueado: false,
                ),
                rangeStartBuilder: (ctx, day, _) =>
                    _DiaWidget(
                  dia: day,
                  color: AppTheme.verdeBosque,
                  cupos: null,
                  seleccionado: true,
                  enRango: false,
                  bloqueado: false,
                ),
                rangeEndBuilder: (ctx, day, _) =>
                    _DiaWidget(
                  dia: day,
                  color: AppTheme.verdeBosque,
                  cupos: null,
                  seleccionado: true,
                  enRango: false,
                  bloqueado: false,
                ),
                withinRangeBuilder: (ctx, day, _) =>
                    _DiaWidget(
                  dia: day,
                  color: _colorFecha(day),
                  cupos: _textoCupos(day),
                  seleccionado: false,
                  enRango: true,
                  bloqueado: _fechaBloqueada(day),
                ),
                disabledBuilder: (ctx, day, _) =>
                    _DiaWidget(
                  dia: day,
                  color: Colors.grey.shade300,
                  cupos: null,
                  seleccionado: false,
                  enRango: false,
                  bloqueado: true,
                ),
              ),
              calendarStyle: CalendarStyle(
                rangeHighlightColor:
                    AppTheme.verdeBosque.withValues(alpha: 0.15),
                todayDecoration: BoxDecoration(
                  border: Border.all(
                      color: AppTheme.verdeBosque, width: 2),
                  shape: BoxShape.circle,
                ),
                todayTextStyle: GoogleFonts.poppins(
                    color: AppTheme.verdeBosque,
                    fontWeight: FontWeight.w700),
              ),
              headerStyle: HeaderStyle(
                formatButtonVisible: false,
                titleCentered: true,
                titleTextStyle: GoogleFonts.poppins(
                    fontWeight: FontWeight.w600, fontSize: 15),
              ),
            ),
    ]);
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

// ── WIDGET DE DÍA PERSONALIZADO ───────────────────────────────────────────────
class _DiaWidget extends StatelessWidget {
  final DateTime dia;
  final Color color;
  final String? cupos;
  final bool seleccionado;
  final bool enRango;
  final bool bloqueado;

  const _DiaWidget({
    required this.dia,
    required this.color,
    required this.cupos,
    required this.seleccionado,
    required this.enRango,
    required this.bloqueado,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: seleccionado
            ? color
            : enRango
                ? color.withValues(alpha: 0.15)
                : bloqueado
                    ? Colors.grey.shade100
                    : color.withValues(alpha: 0.12),
        shape: BoxShape.circle,
        border: seleccionado
            ? null
            : Border.all(
                color: bloqueado ? Colors.grey.shade300 : color,
                width: 1),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            '${dia.day}',
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight:
                  seleccionado ? FontWeight.w700 : FontWeight.w500,
              color: seleccionado
                  ? Colors.white
                  : bloqueado
                      ? Colors.grey.shade400
                      : color == AppTheme.verdeBosque
                          ? AppTheme.verdeBosque
                          : color,
            ),
          ),
          if (cupos != null && !bloqueado)
            Text(
              cupos!,
              style: TextStyle(
                fontSize: 8,
                color: seleccionado
                    ? Colors.white70
                    : color,
                fontWeight: FontWeight.w600,
              ),
            ),
        ],
      ),
    );
  }
}
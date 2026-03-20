import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../themes/app_theme.dart';
import '../providers/app_provider.dart';
import '../models/models.dart';

class AdminGraficasScreen extends StatefulWidget {
  const AdminGraficasScreen({super.key});
  @override
  State<AdminGraficasScreen> createState() => _AdminGraficasScreenState();
}

class _AdminGraficasScreenState extends State<AdminGraficasScreen> {
  int _anio = DateTime.now().year;
  int? _barraSeleccionada;

  static const _meses = [
    'Ene','Feb','Mar','Abr','May','Jun',
    'Jul','Ago','Sep','Oct','Nov','Dic'
  ];

  static const _colores = [
    Color(0xFF2E7D32),
    Color(0xFF1565C0),
    Color(0xFFF9A825),
    Color(0xFF6A1B9A),
    Color(0xFF00695C),
  ];

  List<double> _ingresosPorMes(List<Reserva> reservas) {
    final datos = List<double>.filled(12, 0);
    for (final r in reservas) {
      if (r.estado == 'confirmada' && r.fechaLlegada.year == _anio) {
        datos[r.fechaLlegada.month - 1] += r.total;
      }
    }
    return datos;
  }

  List<int> _reservasPorMes(List<Reserva> reservas) {
    final datos = List<int>.filled(12, 0);
    for (final r in reservas) {
      if (r.fechaLlegada.year == _anio) {
        datos[r.fechaLlegada.month - 1]++;
      }
    }
    return datos;
  }

  Map<String, double> _porDestino(List<Reserva> reservas) {
    final mapa = <String, double>{};
    for (final r in reservas) {
      if (r.estado == 'confirmada') {
        mapa[r.destino.nombre] = (mapa[r.destino.nombre] ?? 0) + r.total;
      }
    }
    final sorted = mapa.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return Map.fromEntries(sorted.take(5));
  }

  String _fmt(double v) {
    if (v >= 1000000) return '${(v / 1000000).toStringAsFixed(1)}M';
    if (v >= 1000) return '${(v / 1000).toStringAsFixed(1)}K';
    return v.toStringAsFixed(0);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final reservas = provider.reservas;
    final ingresos = _ingresosPorMes(reservas);
    final cantidades = _reservasPorMes(reservas);
    final destinos = _porDestino(reservas);
    final totalAnio = ingresos.fold(0.0, (a, b) => a + b);
    final maxIngreso = ingresos.isEmpty ? 1.0 : ingresos.reduce((a, b) => a > b ? a : b);
    final mesActual = DateTime.now().month - 1;
    final totalReservas = cantidades.fold(0, (a, b) => a + b);

    return Scaffold(
      backgroundColor: AppTheme.fondoClaro,
      appBar: AppBar(
        title: Text('Gráficas e Ingresos',
            style: GoogleFonts.poppins(
                fontWeight: FontWeight.w700, color: Colors.white)),
        backgroundColor: AppTheme.azulMarino,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          PopupMenuButton<int>(
            initialValue: _anio,
            onSelected: (v) => setState(() {
              _anio = v;
              _barraSeleccionada = null;
            }),
            itemBuilder: (_) => [
              DateTime.now().year,
              DateTime.now().year - 1,
              DateTime.now().year - 2,
            ].map((a) => PopupMenuItem(
                  value: a,
                  child: Text('$a', style: GoogleFonts.poppins()),
                )).toList(),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(children: [
                Text('$_anio',
                    style: GoogleFonts.poppins(
                        color: Colors.white, fontWeight: FontWeight.w600)),
                const Icon(Icons.arrow_drop_down, color: Colors.white),
              ]),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

          // ── TARJETAS ─────────────────────────────────────────────────
          Row(children: [
            Expanded(child: _Tarjeta(
              titulo: 'Ingresos $_anio',
              valor: 'L ${_fmt(totalAnio)}',
              icono: Icons.attach_money,
              color: AppTheme.verdeBosque,
            )),
            const SizedBox(width: 12),
            Expanded(child: _Tarjeta(
              titulo: 'Mes actual',
              valor: 'L ${_fmt(ingresos[mesActual])}',
              icono: Icons.calendar_today,
              color: AppTheme.azulMarino,
            )),
          ]),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: _Tarjeta(
              titulo: 'Total reservas',
              valor: '$totalReservas',
              icono: Icons.book_online,
              color: AppTheme.dorado,
            )),
            const SizedBox(width: 12),
            Expanded(child: _Tarjeta(
              titulo: 'Promedio/mes',
              valor: 'L ${_fmt(totalAnio / 12)}',
              icono: Icons.trending_up,
              color: Colors.purple,
            )),
          ]),

          const SizedBox(height: 24),

          // ── GRÁFICA BARRAS ────────────────────────────────────────────
          _titulo('Ingresos por Mes'),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.fromLTRB(8, 16, 16, 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10)],
            ),
            child: Column(children: [
              if (_barraSeleccionada != null)
                Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppTheme.verdeLigero,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${_meses[_barraSeleccionada!]}: L ${_fmt(ingresos[_barraSeleccionada!])} — ${cantidades[_barraSeleccionada!]} reservas',
                    style: GoogleFonts.poppins(
                        color: AppTheme.verdeBosque,
                        fontWeight: FontWeight.w600,
                        fontSize: 12),
                    textAlign: TextAlign.center,
                  ),
                ),
              SizedBox(
                height: 220,
                child: BarChart(
                  BarChartData(
                    maxY: maxIngreso > 0 ? maxIngreso * 1.35 : 10,
                    barTouchData: BarTouchData(
                      enabled: true,
                      touchCallback: (FlTouchEvent event,
                          BarTouchResponse? response) {
                        if (event is FlTapUpEvent) {
                          setState(() {
                            final idx = response
                                ?.spot?.touchedBarGroupIndex;
                            if (idx != null) {
                              _barraSeleccionada =
                                  _barraSeleccionada == idx
                                      ? null
                                      : idx;
                            }
                          });
                        }
                      },
                      touchTooltipData: BarTouchTooltipData(
                        getTooltipColor: (group) =>
                            AppTheme.verdeBosque,
                        getTooltipItem: (group, groupIndex,
                                rod, rodIndex) =>
                            BarTooltipItem(
                          'L ${_fmt(rod.toY)}',
                          GoogleFonts.poppins(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                    titlesData: FlTitlesData(
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 48,
                          getTitlesWidget: (value, meta) => Text(
                            'L${_fmt(value)}',
                            style: GoogleFonts.poppins(
                                fontSize: 9,
                                color: AppTheme.grisTexto),
                          ),
                        ),
                      ),
                      rightTitles: const AxisTitles(
                          sideTitles:
                              SideTitles(showTitles: false)),
                      topTitles: const AxisTitles(
                          sideTitles:
                              SideTitles(showTitles: false)),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: (value, meta) =>
                              Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              _meses[value.toInt()],
                              style: GoogleFonts.poppins(
                                fontSize: 9,
                                color: _barraSeleccionada ==
                                        value.toInt()
                                    ? AppTheme.verdeBosque
                                    : AppTheme.grisTexto,
                                fontWeight:
                                    _barraSeleccionada ==
                                            value.toInt()
                                        ? FontWeight.w700
                                        : FontWeight.normal,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    gridData: FlGridData(
                      show: true,
                      drawVerticalLine: false,
                      getDrawingHorizontalLine: (value) => FlLine(
                        color: AppTheme.grisClaro,
                        strokeWidth: 1,
                      ),
                    ),
                    borderData: FlBorderData(show: false),
                    barGroups: List.generate(12, (i) {
                      final sel = _barraSeleccionada == i;
                      return BarChartGroupData(
                        x: i,
                        barRods: [
                          BarChartRodData(
                            toY: ingresos[i],
                            color: sel
                                ? AppTheme.dorado
                                : AppTheme.verdeBosque,
                            width: 16,
                            borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(6)),
                          ),
                        ],
                      );
                    }),
                  ),
                ),
              ),
            ]),
          ),

          const SizedBox(height: 24),

          // ── GRÁFICA LÍNEA ─────────────────────────────────────────────
          _titulo('Reservas por Mes'),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.fromLTRB(8, 16, 16, 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10)],
            ),
            child: SizedBox(
              height: 200,
              child: LineChart(
                LineChartData(
                  minY: 0,
                  maxY: cantidades
                              .reduce((a, b) => a > b ? a : b)
                              .toDouble() +
                          2,
                  lineTouchData: LineTouchData(
                    touchTooltipData: LineTouchTooltipData(
                      getTooltipColor: (spot) =>
                          AppTheme.azulMarino,
                      getTooltipItems: (spots) => spots
                          .map((s) => LineTooltipItem(
                                '${s.y.toInt()} reservas',
                                GoogleFonts.poppins(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600),
                              ))
                          .toList(),
                    ),
                  ),
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 28,
                        getTitlesWidget: (value, meta) => Text(
                          '${value.toInt()}',
                          style: GoogleFonts.poppins(
                              fontSize: 9,
                              color: AppTheme.grisTexto),
                        ),
                      ),
                    ),
                    rightTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) => Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            _meses[value.toInt()],
                            style: GoogleFonts.poppins(
                                fontSize: 9,
                                color: AppTheme.grisTexto),
                          ),
                        ),
                      ),
                    ),
                  ),
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    getDrawingHorizontalLine: (value) => FlLine(
                      color: AppTheme.grisClaro,
                      strokeWidth: 1,
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  lineBarsData: [
                    LineChartBarData(
                      spots: List.generate(
                        12,
                        (i) => FlSpot(
                            i.toDouble(), cantidades[i].toDouble()),
                      ),
                      isCurved: true,
                      color: AppTheme.azulMarino,
                      barWidth: 3,
                      isStrokeCapRound: true,
                      dotData: FlDotData(
                        getDotPainter: (spot, percent,
                                barData, index) =>
                            FlDotCirclePainter(
                          radius: 4,
                          color: Colors.white,
                          strokeWidth: 2.5,
                          strokeColor: AppTheme.azulMarino,
                        ),
                      ),
                      belowBarData: BarAreaData(
                        show: true,
                        color: AppTheme.azulMarino
                            .withValues(alpha: 0.08),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: 24),

          // ── TORTA DESTINOS ────────────────────────────────────────────
          _titulo('Top 5 Destinos por Ingresos'),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10)],
            ),
            child: destinos.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Text(
                        'No hay reservas confirmadas aún',
                        style: GoogleFonts.poppins(
                            color: AppTheme.grisTexto),
                      ),
                    ),
                  )
                : Column(children: [
                    SizedBox(
                      height: 200,
                      child: PieChart(
                        PieChartData(
                          sectionsSpace: 3,
                          centerSpaceRadius: 50,
                          sections: destinos.entries
                              .toList()
                              .asMap()
                              .entries
                              .map((e) {
                            final total = destinos.values
                                .fold(0.0, (a, b) => a + b);
                            final pct = total > 0
                                ? e.value.value / total * 100
                                : 0.0;
                            return PieChartSectionData(
                              color: _colores[
                                  e.key % _colores.length],
                              value: e.value.value,
                              title: '${pct.toStringAsFixed(0)}%',
                              radius: 60,
                              titleStyle: GoogleFonts.poppins(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white),
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 12,
                      runSpacing: 8,
                      children: destinos.entries
                          .toList()
                          .asMap()
                          .entries
                          .map((e) => Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 12,
                                    height: 12,
                                    decoration: BoxDecoration(
                                      color: _colores[
                                          e.key % _colores.length],
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    '${e.value.key} (L${_fmt(e.value.value)})',
                                    style: GoogleFonts.poppins(
                                        fontSize: 11,
                                        color: AppTheme.grisTexto),
                                  ),
                                ],
                              ))
                          .toList(),
                    ),
                  ]),
          ),

          const SizedBox(height: 24),

          // ── TABLA MENSUAL ─────────────────────────────────────────────
          _titulo('Detalle Mensual $_anio'),
          const SizedBox(height: 12),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10)],
            ),
            child: Column(children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: const BoxDecoration(
                  color: AppTheme.azulMarino,
                  borderRadius:
                      BorderRadius.vertical(top: Radius.circular(16)),
                ),
                child: Row(children: [
                  Expanded(
                      child: Text('Mes',
                          style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 13))),
                  Text('Reservas',
                      style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 13)),
                  const SizedBox(width: 16),
                  Text('Ingresos',
                      style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 13)),
                ]),
              ),
              ...List.generate(12, (i) {
                final esMejor =
                    ingresos[i] == maxIngreso && maxIngreso > 0;
                return Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: esMejor
                        ? AppTheme.verdeLigero
                        : i % 2 == 0
                            ? Colors.white
                            : AppTheme.fondoClaro,
                    border: Border(
                        bottom: BorderSide(
                            color: AppTheme.grisClaro,
                            width: 0.5)),
                  ),
                  child: Row(children: [
                    Expanded(
                      child: Row(children: [
                        Text(_meses[i],
                            style: GoogleFonts.poppins(
                                fontSize: 13,
                                fontWeight: esMejor
                                    ? FontWeight.w700
                                    : FontWeight.normal,
                                color: esMejor
                                    ? AppTheme.verdeBosque
                                    : AppTheme.oscuro)),
                        if (esMejor) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppTheme.verdeBosque,
                              borderRadius:
                                  BorderRadius.circular(10),
                            ),
                            child: Text('TOP',
                                style: GoogleFonts.poppins(
                                    color: Colors.white,
                                    fontSize: 9,
                                    fontWeight: FontWeight.w700)),
                          ),
                        ],
                      ]),
                    ),
                    Text('${cantidades[i]}',
                        style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.oscuro)),
                    const SizedBox(width: 24),
                    Text('L ${_fmt(ingresos[i])}',
                        style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: ingresos[i] > 0
                                ? AppTheme.verdeBosque
                                : AppTheme.grisTexto)),
                  ]),
                );
              }),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: const BoxDecoration(
                  color: AppTheme.verdeBosque,
                  borderRadius: BorderRadius.vertical(
                      bottom: Radius.circular(16)),
                ),
                child: Row(children: [
                  Expanded(
                      child: Text('TOTAL $_anio',
                          style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 14))),
                  Text('$totalReservas',
                      style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 14)),
                  const SizedBox(width: 16),
                  Text('L ${_fmt(totalAnio)}',
                      style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 14)),
                ]),
              ),
            ]),
          ),

          const SizedBox(height: 24),
        ]),
      ),
    );
  }

  Widget _titulo(String t) => Row(children: [
        Container(
            width: 4,
            height: 20,
            decoration: BoxDecoration(
                color: AppTheme.verdeBosque,
                borderRadius: BorderRadius.circular(2))),
        const SizedBox(width: 8),
        Text(t,
            style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppTheme.oscuro)),
      ]);
}

class _Tarjeta extends StatelessWidget {
  final String titulo, valor;
  final IconData icono;
  final Color color;

  const _Tarjeta({
    required this.titulo,
    required this.valor,
    required this.icono,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(
            color: Colors.black.withValues(alpha: 0.05), blurRadius: 8)],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10)),
          child: Icon(icono, color: color, size: 20),
        ),
        const SizedBox(height: 10),
        Text(valor,
            style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: color)),
        Text(titulo,
            style: GoogleFonts.poppins(
                fontSize: 11, color: AppTheme.grisTexto)),
      ]),
    );
  }
}
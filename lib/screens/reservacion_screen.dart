import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';
import '../themes/app_theme.dart';
import '../providers/app_provider.dart';
import '../models/models.dart';
import 'main_screen.dart';
import 'pago_transferencia_screen.dart';
import '../widgets/calendario_disponibilidad_widget.dart';

class ReservacionScreen extends StatefulWidget {
  final Destino destino;
  const ReservacionScreen({super.key, required this.destino});
  @override
  State<ReservacionScreen> createState() => _ReservacionScreenState();
}

class _ReservacionScreenState extends State<ReservacionScreen> {
  int _paso = 0;
  DateTime? _llegada, _salida;
  int _adultos = 2, _ninos = 0;
  final _nombreCtrl = TextEditingController();
  final _telCtrl    = TextEditingController();
  final _emailCtrl  = TextEditingController();
  final _solCtrl    = TextEditingController();
  String _metodo = 'Tarjeta de crédito/débito';

  double get _base   => widget.destino.precio * (_adultos + _ninos * 0.5);
  double get _imp    => _base * 0.15;
  double get _total  => _base + _imp;

  String _mes(int m) => ['Ene','Feb','Mar','Abr','May','Jun','Jul','Ago','Sep','Oct','Nov','Dic'][m-1];

  void _siguiente() {
    if (_paso < 2) { setState(() => _paso++); } else { _confirmar(); }
  }

  void _confirmar() {
    final provider = context.read<AppProvider>();

    // Estado inicial según método de pago
    final esTransferencia = _metodo == 'Transferencia bancaria';
    final estadoInicial = esTransferencia ? 'pendiente' : 'confirmada';

    final reserva = Reserva(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      destino: widget.destino,
      fechaLlegada: _llegada ?? DateTime.now(),
      fechaSalida: _salida ?? DateTime.now().add(const Duration(days: 3)),
      adultos: _adultos, ninos: _ninos,
      nombreContacto: _nombreCtrl.text.isEmpty ? 'Carlos Mejía' : _nombreCtrl.text,
      telefono: _telCtrl.text.isEmpty ? '+504 9999-9999' : _telCtrl.text,
      email: _emailCtrl.text.isEmpty ? (provider.usuarioActual?.email ?? '') : _emailCtrl.text,
      metodoPago: _metodo, total: _total, estado: estadoInicial,
    );

    provider.agregarReserva(reserva);

    // Si eligió transferencia → ir a pantalla de comprobante
    if (esTransferencia) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => PagoTransferenciaScreen(reserva: reserva),
        ),
      );
      return;
    }

    // Otro método → mostrar diálogo de confirmación normal
    showDialog(context: context, barrierDismissible: false, builder: (_) => Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(padding: const EdgeInsets.all(32), child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 80, height: 80,
          decoration: const BoxDecoration(color: AppTheme.verdeLigero, shape: BoxShape.circle),
          child: const Icon(Icons.check_circle, size: 50, color: AppTheme.verdeBosque)),
        const SizedBox(height: 16),
        Text('¡Reserva Confirmada!', style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w700, color: AppTheme.oscuro)),
        const SizedBox(height: 8),
        Text('Tu viaje a ${widget.destino.nombre} ha sido reservado exitosamente.',
            textAlign: TextAlign.center, style: GoogleFonts.poppins(color: AppTheme.grisTexto, fontSize: 14)),
        const SizedBox(height: 24),
        ElevatedButton(
          onPressed: () => Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const MainScreen()), (_) => false),
          child: const Text('Ver mis reservas')),
      ])),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.fondoClaro,
      appBar: AppBar(title: Text('Reservar', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
          backgroundColor: Colors.white, elevation: 0),
      body: Column(children: [
        // Stepper
        Container(color: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Row(children: List.generate(3, (i) {
            final labels = ['Fechas', 'Personas', 'Pago'];
            final done = i < _paso; final active = i == _paso;
            return Expanded(child: Row(children: [
              Column(children: [
                Container(width: 32, height: 32,
                  decoration: BoxDecoration(color: done || active ? AppTheme.verdeBosque : AppTheme.grisClaro, shape: BoxShape.circle),
                  child: Center(child: done
                      ? const Icon(Icons.check, color: Colors.white, size: 16)
                      : Text('${i+1}', style: GoogleFonts.poppins(color: active ? Colors.white : AppTheme.grisTexto, fontWeight: FontWeight.w600)))),
                const SizedBox(height: 4),
                Text(labels[i], style: GoogleFonts.poppins(fontSize: 11,
                    color: active ? AppTheme.verdeBosque : AppTheme.grisTexto,
                    fontWeight: active ? FontWeight.w600 : FontWeight.normal)),
              ]),
              if (i < 2) Expanded(child: Container(height: 2, margin: const EdgeInsets.only(bottom: 20),
                color: i < _paso ? AppTheme.verdeBosque : AppTheme.grisClaro)),
            ]));
          }))),
        Expanded(child: SingleChildScrollView(padding: const EdgeInsets.all(20),
          child: [_paso0(), _paso1(), _paso2()][_paso])),
        Container(color: Colors.white, padding: const EdgeInsets.all(16),
          child: SizedBox(width: double.infinity,
            child: ElevatedButton(onPressed: _siguiente,
              child: Text(_paso < 2 ? 'Continuar' : 'Confirmar Reserva')))),
      ]),
    );
  }

  Widget _paso0() => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text('Selecciona las fechas', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w700, color: AppTheme.oscuro)),
    const SizedBox(height: 16),
    Row(children: [
      Expanded(child: _fechaBox('Llegada', _llegada)),
      const SizedBox(width: 12),
      Expanded(child: _fechaBox('Salida', _salida)),
    ]),
    const SizedBox(height: 16),
   
CalendarioDisponibilidad(
  destino: widget.destino,
  llegada: _llegada,
  salida: _salida,
  personas: _adultos + _ninos,
  onRangoSeleccionado: (llegada, salida) {
    setState(() {
      _llegada = llegada;
      _salida = salida;
    });
  },
),
  ]);

  Widget _fechaBox(String label, DateTime? fecha) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppTheme.grisClaro)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: GoogleFonts.poppins(fontSize: 11, color: AppTheme.grisTexto)),
      const SizedBox(height: 4),
      Text(fecha != null ? '${fecha.day} ${_mes(fecha.month)} ${fecha.year}' : '-- --- ----',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 13)),
    ]),
  );

  Widget _paso1() => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text('Datos del viaje', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w700, color: AppTheme.oscuro)),
    const SizedBox(height: 20),
    _contador('Adultos', _adultos, (v) => setState(() => _adultos = v)),
    const SizedBox(height: 12),
    _contador('Niños', _ninos, (v) => setState(() => _ninos = v)),
    const SizedBox(height: 24),
    Text('Contacto', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600, color: AppTheme.oscuro)),
    const SizedBox(height: 16),
    _campo('Nombre completo', _nombreCtrl, 'Carlos Mejía'),
    const SizedBox(height: 12),
    _campo('Teléfono', _telCtrl, '+504 9999-9999', tipo: TextInputType.phone),
    const SizedBox(height: 12),
    _campo('Email', _emailCtrl, 'carlos@email.com', tipo: TextInputType.emailAddress),
    const SizedBox(height: 12),
    _campo('Solicitudes especiales', _solCtrl, 'Alergias, requerimientos especiales...', maxLines: 3),
  ]);

  Widget _contador(String label, int val, Function(int) onChange) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppTheme.grisClaro)),
    child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Text(label, style: GoogleFonts.poppins(fontWeight: FontWeight.w500)),
      Row(children: [
        GestureDetector(onTap: () { if (val > 0) onChange(val - 1); },
          child: Container(width: 32, height: 32, decoration: BoxDecoration(border: Border.all(color: AppTheme.grisClaro), borderRadius: BorderRadius.circular(8)),
            child: const Icon(Icons.remove, size: 16))),
        Padding(padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text('$val', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600))),
        GestureDetector(onTap: () { if (val < 10) onChange(val + 1); },
          child: Container(width: 32, height: 32, decoration: BoxDecoration(color: AppTheme.verdeBosque, borderRadius: BorderRadius.circular(8)),
            child: const Icon(Icons.add, size: 16, color: Colors.white))),
      ]),
    ]),
  );

  Widget _campo(String label, TextEditingController ctrl, String hint,
      {TextInputType tipo = TextInputType.text, int maxLines = 1}) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w500, color: AppTheme.oscuro)),
      const SizedBox(height: 6),
      TextField(controller: ctrl, keyboardType: tipo, maxLines: maxLines, decoration: InputDecoration(hintText: hint)),
    ]);
  }

  Widget _paso2() {
    final metodos = ['Tarjeta de crédito/débito', 'Transferencia bancaria', 'Efectivo'];
    final iconos  = [Icons.credit_card, Icons.account_balance, Icons.money];
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Resumen de pago', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w700, color: AppTheme.oscuro)),
      const SizedBox(height: 16),
      Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)]),
        child: Column(children: [
          _fila('Precio base ($_adultos adultos)', 'L ${_base.toStringAsFixed(0)}'),
          const Divider(height: 20),
          _fila('Impuestos (15%)', 'L ${_imp.toStringAsFixed(0)}'),
          const Divider(height: 20),
          _fila('Total', 'L ${_total.toStringAsFixed(0)}', bold: true),
        ])),
      const SizedBox(height: 24),
      Text('Método de pago', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600, color: AppTheme.oscuro)),
      const SizedBox(height: 12),
      ...List.generate(metodos.length, (i) => GestureDetector(
        onTap: () => setState(() => _metodo = metodos[i]),
        child: Container(margin: const EdgeInsets.only(bottom: 10), padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _metodo == metodos[i] ? AppTheme.verdeBosque : AppTheme.grisClaro,
                width: _metodo == metodos[i] ? 2 : 1)),
          child: Row(children: [
            Icon(iconos[i], color: _metodo == metodos[i] ? AppTheme.verdeBosque : AppTheme.grisTexto),
            const SizedBox(width: 12),
            Text(metodos[i], style: GoogleFonts.poppins(fontWeight: FontWeight.w500)),
            const Spacer(),
            if (_metodo == metodos[i]) const Icon(Icons.check_circle, color: AppTheme.verdeBosque),
          ])),
      )),

      // Aviso si el método elegido es Transferencia
      if (_metodo == 'Transferencia bancaria') ...[
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF8E1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppTheme.dorado),
          ),
          child: Row(children: [
            const Icon(Icons.info_outline, color: AppTheme.dorado, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Deberás subir el comprobante de pago en el siguiente paso. '
                'Tu reserva quedará como pendiente hasta que sea verificada.',
                style: GoogleFonts.poppins(fontSize: 12, color: Color(0xFF795548)),
              ),
            ),
          ]),
        ),
      ],
    ]);
  }

  Widget _fila(String label, String val, {bool bold = false}) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(label, style: GoogleFonts.poppins(fontSize: bold ? 16 : 14,
          fontWeight: bold ? FontWeight.w700 : FontWeight.normal,
          color: bold ? AppTheme.oscuro : AppTheme.grisTexto)),
      Text(val, style: GoogleFonts.poppins(fontSize: bold ? 18 : 14,
          fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
          color: bold ? AppTheme.verdeBosque : AppTheme.oscuro)),
    ],
  );
}
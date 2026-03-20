import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../themes/app_theme.dart';
import '../providers/app_provider.dart';
import '../models/models.dart';

class PagoTransferenciaScreen extends StatefulWidget {
  final Reserva reserva;
  const PagoTransferenciaScreen({super.key, required this.reserva});

  @override
  State<PagoTransferenciaScreen> createState() =>
      _PagoTransferenciaScreenState();
}

class _PagoTransferenciaScreenState
    extends State<PagoTransferenciaScreen> {
  final _referenciaCtrl = TextEditingController();
  String _banco = 'BAC Credomatic';
  Uint8List? _imagenBytes;
  bool _subiendo = false;
  bool _enviado = false;

  static const _bancos = [
    'BAC Credomatic',
    'Banco Atlántida',
    'Banco de Occidente',
    'Banpais',
    'Ficohsa',
    'Otro',
  ];

  static const _cuentas = [
    {'banco': 'BAC Credomatic', 'cuenta': '1234-5678-9012', 'tipo': 'Corriente'},
    {'banco': 'Banco Atlántida', 'cuenta': '0987-6543-2100', 'tipo': 'Ahorro'},
  ];

  Future<void> _seleccionarImagen() async {
    final picker = ImagePicker();
    final img = await picker.pickImage(
        source: ImageSource.gallery, imageQuality: 70, maxWidth: 1200);
    if (img != null) {
      final bytes = await img.readAsBytes();
      setState(() => _imagenBytes = bytes);
    }
  }

  Future<void> _tomarFoto() async {
    final picker = ImagePicker();
    final img = await picker.pickImage(
        source: ImageSource.camera, imageQuality: 70, maxWidth: 1200);
    if (img != null) {
      final bytes = await img.readAsBytes();
      setState(() => _imagenBytes = bytes);
    }
  }

  Future<void> _enviarComprobante() async {
    if (_imagenBytes == null) {
      _error('Por favor adjunta el comprobante'); return;
    }
    if (_referenciaCtrl.text.trim().isEmpty) {
      _error('Por favor ingresa el número de referencia'); return;
    }
    setState(() => _subiendo = true);
    try {
      final provider = context.read<AppProvider>();
      final email = provider.usuarioActual?.email ?? 'anonimo';
      final nombre =
          'comprobante_${widget.reserva.id}_${DateTime.now().millisecondsSinceEpoch}.jpg';

      await Supabase.instance.client.storage
          .from('comprobantes')
          .uploadBinary(nombre, _imagenBytes!);

      final url = Supabase.instance.client.storage
          .from('comprobantes')
          .getPublicUrl(nombre);

      await Supabase.instance.client.from('comprobantes_pago').insert({
        'reserva_id': widget.reserva.id,
        'usuario_email': email,
        'imagen_url': url,
        'monto': widget.reserva.total,
        'banco': _banco,
        'numero_referencia': _referenciaCtrl.text.trim(),
        'estado': 'pendiente',
      });

      setState(() { _subiendo = false; _enviado = true; });
    } catch (e) {
      setState(() => _subiendo = false);
      _error('Error: $e');
    }
  }

  void _error(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg, style: const TextStyle(color: Colors.white)),
      backgroundColor: AppTheme.rojo,
    ));
  }

  @override
  void dispose() { _referenciaCtrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    if (_enviado) {
      return Scaffold(
        backgroundColor: AppTheme.fondoClaro,
        appBar: AppBar(
          title: Text('Pago enviado',
              style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
          backgroundColor: Colors.white, elevation: 0,
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Container(
                width: 100, height: 100,
                decoration: const BoxDecoration(
                    color: AppTheme.verdeLigero, shape: BoxShape.circle),
                child: const Icon(Icons.check_circle,
                    size: 64, color: AppTheme.verdeBosque),
              ),
              const SizedBox(height: 24),
              Text('¡Comprobante enviado!',
                  style: GoogleFonts.poppins(
                      fontSize: 22, fontWeight: FontWeight.w700),
                  textAlign: TextAlign.center),
              const SizedBox(height: 12),
              Text(
                'Tu pago será verificado en máximo 24 horas '
                'y confirmaremos tu reserva.',
                style: GoogleFonts.poppins(
                    color: AppTheme.grisTexto, fontSize: 14, height: 1.6),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text('Volver',
                      style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                ),
              ),
            ]),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppTheme.fondoClaro,
      appBar: AppBar(
        title: Text('Pago por Transferencia',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
        backgroundColor: Colors.white, elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

          // MONTO
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppTheme.verdeBosque,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(children: [
              Text('Monto a transferir',
                  style: GoogleFonts.poppins(
                      color: Colors.white70, fontSize: 13)),
              const SizedBox(height: 4),
              Text('L ${widget.reserva.total.toStringAsFixed(2)}',
                  style: GoogleFonts.poppins(
                      color: Colors.white, fontSize: 32,
                      fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              Text(widget.reserva.destino.nombre,
                  style: GoogleFonts.poppins(
                      color: Colors.white70, fontSize: 13)),
            ]),
          ),

          const SizedBox(height: 20),

          // DATOS BANCARIOS
          _titulo('Datos para transferir'),
          const SizedBox(height: 12),
          ..._cuentas.map((c) => Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.grisClaro),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start,
                children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.verdeLigero,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(c['banco']!,
                    style: GoogleFonts.poppins(
                        color: AppTheme.verdeBosque, fontSize: 12,
                        fontWeight: FontWeight.w600)),
              ),
              const SizedBox(height: 10),
              _fila('Cuenta', c['cuenta']!),
              _fila('Tipo', c['tipo']!),
              _fila('Nombre', 'Reservaciones La Ceiba S.A.'),
              _fila('RTN', '08011990123456'),
            ]),
          )),

          const SizedBox(height: 20),

          // FORMULARIO
          _titulo('Sube tu comprobante'),
          const SizedBox(height: 12),

          Text('Banco desde donde transferiste:',
              style: GoogleFonts.poppins(
                  fontSize: 13, fontWeight: FontWeight.w500)),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            value: _banco,
            decoration: InputDecoration(
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12)),
              prefixIcon: const Icon(Icons.account_balance,
                  color: AppTheme.verdeBosque),
            ),
            items: _bancos.map((b) => DropdownMenuItem(
                value: b,
                child: Text(b, style: GoogleFonts.poppins(fontSize: 14))
            )).toList(),
            onChanged: (v) => setState(() => _banco = v!),
          ),
          const SizedBox(height: 16),

          Text('Número de referencia:',
              style: GoogleFonts.poppins(
                  fontSize: 13, fontWeight: FontWeight.w500)),
          const SizedBox(height: 8),
          TextField(
            controller: _referenciaCtrl,
            decoration: InputDecoration(
              hintText: 'Ej: TXN-20240315-001234',
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12)),
              prefixIcon: const Icon(Icons.tag, color: AppTheme.verdeBosque),
            ),
          ),
          const SizedBox(height: 16),

          Text('Foto del comprobante:',
              style: GoogleFonts.poppins(
                  fontSize: 13, fontWeight: FontWeight.w500)),
          const SizedBox(height: 8),

          if (_imagenBytes != null)
            Stack(children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.memory(_imagenBytes!,
                    width: double.infinity, height: 200, fit: BoxFit.cover),
              ),
              Positioned(
                top: 8, right: 8,
                child: GestureDetector(
                  onTap: () => setState(() => _imagenBytes = null),
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: const BoxDecoration(
                        color: AppTheme.rojo, shape: BoxShape.circle),
                    child: const Icon(Icons.close, color: Colors.white, size: 16),
                  ),
                ),
              ),
            ])
          else
            Row(children: [
              Expanded(
                child: GestureDetector(
                  onTap: _seleccionarImagen,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppTheme.verdeBosque),
                    ),
                    child: Column(children: [
                      const Icon(Icons.photo_library,
                          color: AppTheme.verdeBosque, size: 32),
                      const SizedBox(height: 8),
                      Text('Galería',
                          style: GoogleFonts.poppins(
                              color: AppTheme.verdeBosque,
                              fontWeight: FontWeight.w500)),
                    ]),
                  ),
                ),
              ),
              if (!kIsWeb) ...[
                const SizedBox(width: 12),
                Expanded(
                  child: GestureDetector(
                    onTap: _tomarFoto,
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppTheme.azulMarino),
                      ),
                      child: Column(children: [
                        const Icon(Icons.camera_alt,
                            color: AppTheme.azulMarino, size: 32),
                        const SizedBox(height: 8),
                        Text('Cámara',
                            style: GoogleFonts.poppins(
                                color: AppTheme.azulMarino,
                                fontWeight: FontWeight.w500)),
                      ]),
                    ),
                  ),
                ),
              ],
            ]),

          const SizedBox(height: 20),

          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.verdeLigero,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.verdeBosque),
            ),
            child: Row(children: [
              const Icon(Icons.info_outline,
                  color: AppTheme.verdeBosque, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Tu reserva será confirmada en máximo 24 horas '
                  'después de verificar el comprobante.',
                  style: GoogleFonts.poppins(
                      fontSize: 12, color: AppTheme.verdeBosque),
                ),
              ),
            ]),
          ),

          const SizedBox(height: 20),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _subiendo ? null : _enviarComprobante,
              icon: _subiendo
                  ? const SizedBox(
                      width: 20, height: 20,
                      child: CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 2))
                  : const Icon(Icons.send),
              label: Text(
                _subiendo ? 'Enviando...' : 'Enviar Comprobante',
                style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w600, fontSize: 15),
              ),
              style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14)),
            ),
          ),
          const SizedBox(height: 24),
        ]),
      ),
    );
  }

  Widget _titulo(String t) => Row(children: [
        Container(
            width: 4, height: 20,
            decoration: BoxDecoration(
                color: AppTheme.verdeBosque,
                borderRadius: BorderRadius.circular(2))),
        const SizedBox(width: 8),
        Text(t, style: GoogleFonts.poppins(
            fontSize: 16, fontWeight: FontWeight.w700, color: AppTheme.oscuro)),
      ]);

  Widget _fila(String label, String valor) => Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Row(children: [
          Text('$label: ',
              style: GoogleFonts.poppins(
                  fontSize: 12, color: AppTheme.grisTexto)),
          Text(valor,
              style: GoogleFonts.poppins(
                  fontSize: 12, fontWeight: FontWeight.w600,
                  color: AppTheme.oscuro)),
        ]),
      );
}
import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../models/models.dart';
import 'comprobante_descarga_interface.dart'
    if (dart.library.html) 'comprobante_descarga_web.dart'
    if (dart.library.io) 'comprobante_descarga_movil.dart';

class ComprobanteService {
  static Future<void> generarComprobante(
      BuildContext context, Reserva reserva) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final pdf = pw.Document();
      final verdeBosque = PdfColor.fromHex('#2E7D32');
      final dorado = PdfColor.fromHex('#F9A825');
      final grisClaro = PdfColor.fromHex('#F5F5F5');
      final grisTexto = PdfColor.fromHex('#757575');
      final oscuro = PdfColor.fromHex('#212121');

      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(32),
          build: (pw.Context ctx) {
            return pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                // ENCABEZADO
                pw.Container(
                  width: double.infinity,
                  padding: const pw.EdgeInsets.all(24),
                  decoration: pw.BoxDecoration(
                    color: verdeBosque,
                    borderRadius: pw.BorderRadius.circular(12),
                  ),
                  child: pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text('Reservaciones',
                              style: pw.TextStyle(
                                  color: PdfColors.white,
                                  fontSize: 22,
                                  fontWeight: pw.FontWeight.bold)),
                          pw.Text('La Ceiba',
                              style:
                                  pw.TextStyle(color: dorado, fontSize: 16)),
                          pw.SizedBox(height: 4),
                          pw.Text('Conectando tus destinos',
                              style: pw.TextStyle(
                                  color: PdfColors.white, fontSize: 10)),
                        ],
                      ),
                      pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.end,
                        children: [
                          pw.Text('COMPROBANTE DE RESERVA',
                              style: pw.TextStyle(
                                  color: PdfColors.white,
                                  fontSize: 12,
                                  fontWeight: pw.FontWeight.bold)),
                          pw.SizedBox(height: 4),
                          pw.Container(
                            padding: const pw.EdgeInsets.symmetric(
                                horizontal: 12, vertical: 6),
                            decoration: pw.BoxDecoration(
                              color: dorado,
                              borderRadius: pw.BorderRadius.circular(20),
                            ),
                            child: pw.Text(
                              '# ${reserva.id.length > 8 ? reserva.id.substring(0, 8).toUpperCase() : reserva.id.toUpperCase()}',
                              style: pw.TextStyle(
                                  color: PdfColors.white,
                                  fontSize: 13,
                                  fontWeight: pw.FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                pw.SizedBox(height: 24),
                // ESTADO
                pw.Container(
                  width: double.infinity,
                  padding: const pw.EdgeInsets.all(12),
                  decoration: pw.BoxDecoration(
                    color: reserva.estado == 'confirmada'
                        ? PdfColor.fromHex('#E8F5E9')
                        : reserva.estado == 'cancelada'
                            ? PdfColor.fromHex('#FFEBEE')
                            : PdfColor.fromHex('#FFF8E1'),
                    borderRadius: pw.BorderRadius.circular(8),
                    border: pw.Border.all(
                      color: reserva.estado == 'confirmada'
                          ? verdeBosque
                          : reserva.estado == 'cancelada'
                              ? PdfColor.fromHex('#C62828')
                              : dorado,
                      width: 1,
                    ),
                  ),
                  child: pw.Row(children: [
                    pw.Text('Estado: ',
                        style:
                            pw.TextStyle(fontSize: 12, color: grisTexto)),
                    pw.Text(
                      reserva.estado[0].toUpperCase() +
                          reserva.estado.substring(1),
                      style: pw.TextStyle(
                        fontSize: 12,
                        fontWeight: pw.FontWeight.bold,
                        color: reserva.estado == 'confirmada'
                            ? verdeBosque
                            : reserva.estado == 'cancelada'
                                ? PdfColor.fromHex('#C62828')
                                : dorado,
                      ),
                    ),
                    pw.Spacer(),
                    pw.Text('Emisión: ${_formatFecha(DateTime.now())}',
                        style:
                            pw.TextStyle(fontSize: 10, color: grisTexto)),
                  ]),
                ),
                pw.SizedBox(height: 20),
                // DESTINO
                _seccion('DESTINO', verdeBosque),
                pw.SizedBox(height: 10),
                pw.Container(
                  width: double.infinity,
                  padding: const pw.EdgeInsets.all(16),
                  decoration: pw.BoxDecoration(
                      color: grisClaro,
                      borderRadius: pw.BorderRadius.circular(8)),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(reserva.destino.nombre,
                          style: pw.TextStyle(
                              fontSize: 18,
                              fontWeight: pw.FontWeight.bold,
                              color: oscuro)),
                      pw.SizedBox(height: 4),
                      pw.Text(reserva.destino.ubicacion,
                          style: pw.TextStyle(
                              fontSize: 12, color: grisTexto)),
                      pw.SizedBox(height: 8),
                      pw.Row(children: [
                        _chip(
                            'Categoría: ${reserva.destino.categoria}',
                            verdeBosque),
                        pw.SizedBox(width: 8),
                        _chip('Duración: ${reserva.destino.duracion}',
                            grisTexto),
                      ]),
                    ],
                  ),
                ),
                pw.SizedBox(height: 20),
                // FECHAS Y PERSONAS
                pw.Row(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Expanded(
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          _seccion('FECHAS DEL VIAJE', verdeBosque),
                          pw.SizedBox(height: 10),
                          pw.Container(
                            padding: const pw.EdgeInsets.all(14),
                            decoration: pw.BoxDecoration(
                                color: grisClaro,
                                borderRadius:
                                    pw.BorderRadius.circular(8)),
                            child: pw.Column(children: [
                              _filaDato(
                                  'Llegada',
                                  _formatFecha(reserva.fechaLlegada),
                                  oscuro),
                              pw.SizedBox(height: 6),
                              _filaDato(
                                  'Salida',
                                  _formatFecha(reserva.fechaSalida),
                                  oscuro),
                              pw.SizedBox(height: 6),
                              _filaDato(
                                'Noches',
                                '${reserva.fechaSalida.difference(reserva.fechaLlegada).inDays} noches',
                                verdeBosque,
                              ),
                            ]),
                          ),
                        ],
                      ),
                    ),
                    pw.SizedBox(width: 16),
                    pw.Expanded(
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          _seccion('PERSONAS', verdeBosque),
                          pw.SizedBox(height: 10),
                          pw.Container(
                            padding: const pw.EdgeInsets.all(14),
                            decoration: pw.BoxDecoration(
                                color: grisClaro,
                                borderRadius:
                                    pw.BorderRadius.circular(8)),
                            child: pw.Column(children: [
                              _filaDato('Adultos',
                                  '${reserva.adultos}', oscuro),
                              pw.SizedBox(height: 6),
                              _filaDato(
                                  'Niños', '${reserva.ninos}', oscuro),
                              pw.SizedBox(height: 6),
                              _filaDato(
                                'Total personas',
                                '${reserva.adultos + reserva.ninos}',
                                verdeBosque,
                              ),
                            ]),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                pw.SizedBox(height: 20),
                // CONTACTO
                _seccion('DATOS DE CONTACTO', verdeBosque),
                pw.SizedBox(height: 10),
                pw.Container(
                  width: double.infinity,
                  padding: const pw.EdgeInsets.all(14),
                  decoration: pw.BoxDecoration(
                      color: grisClaro,
                      borderRadius: pw.BorderRadius.circular(8)),
                  child: pw.Row(children: [
                    pw.Expanded(
                      child: pw.Column(children: [
                        _filaDato(
                            'Nombre', reserva.nombreContacto, oscuro),
                        pw.SizedBox(height: 6),
                        _filaDato('Teléfono', reserva.telefono, oscuro),
                      ]),
                    ),
                    pw.SizedBox(width: 16),
                    pw.Expanded(
                      child: pw.Column(children: [
                        _filaDato('Email', reserva.email, oscuro),
                        pw.SizedBox(height: 6),
                        _filaDato('Método de pago', reserva.metodoPago,
                            oscuro),
                      ]),
                    ),
                  ]),
                ),
                pw.SizedBox(height: 20),
                // PAGO
                _seccion('RESUMEN DE PAGO', verdeBosque),
                pw.SizedBox(height: 10),
                pw.Container(
                  width: double.infinity,
                  padding: const pw.EdgeInsets.all(14),
                  decoration: pw.BoxDecoration(
                      color: grisClaro,
                      borderRadius: pw.BorderRadius.circular(8)),
                  child: pw.Column(children: [
                    _filaTotal(
                      'Precio base (${reserva.adultos} adultos)',
                      'L ${(reserva.total / 1.15).toStringAsFixed(0)}',
                      oscuro, grisTexto,
                    ),
                    pw.Divider(color: PdfColor.fromHex('#E0E0E0')),
                    _filaTotal(
                      'Impuestos (15%)',
                      'L ${(reserva.total - reserva.total / 1.15).toStringAsFixed(0)}',
                      oscuro, grisTexto,
                    ),
                    pw.Divider(color: verdeBosque, thickness: 1.5),
                    _filaTotal(
                      'TOTAL',
                      'L ${reserva.total.toStringAsFixed(0)}',
                      verdeBosque, verdeBosque,
                      bold: true, fontSize: 16,
                    ),
                  ]),
                ),
                pw.Spacer(),
                pw.Divider(color: PdfColor.fromHex('#E0E0E0')),
                pw.SizedBox(height: 8),
                pw.Center(
                  child: pw.Text(
                    'Reservaciones La Ceiba • La Ceiba, Atlántida, Honduras',
                    style: pw.TextStyle(fontSize: 9, color: grisTexto),
                  ),
                ),
                pw.SizedBox(height: 4),
                pw.Center(
                  child: pw.Text(
                    'Este documento es un comprobante oficial de su reservación.',
                    style: pw.TextStyle(
                        fontSize: 9,
                        color: grisTexto,
                        fontStyle: pw.FontStyle.italic),
                  ),
                ),
              ],
            );
          },
        ),
      );

      final bytes = await pdf.save();
      final nombreArchivo =
          'Comprobante_${reserva.destino.nombre.replaceAll(' ', '_')}_${reserva.id.substring(0, 6)}.pdf';

      // Llama al método correcto según la plataforma
      await descargarPdf(bytes, nombreArchivo);

      if (context.mounted) Navigator.pop(context);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('PDF descargado: $nombreArchivo',
                style: const TextStyle(color: Colors.white)),
            backgroundColor: const Color(0xFF2E7D32),
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) Navigator.pop(context);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al generar PDF: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  static pw.Widget _seccion(String titulo, PdfColor color) {
    return pw.Row(children: [
      pw.Container(width: 4, height: 16, color: color),
      pw.SizedBox(width: 8),
      pw.Text(titulo,
          style: pw.TextStyle(
              fontSize: 11,
              fontWeight: pw.FontWeight.bold,
              color: color)),
    ]);
  }

  static pw.Widget _chip(String texto, PdfColor color) {
    return pw.Container(
      padding:
          const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: color, width: 0.8),
        borderRadius: pw.BorderRadius.circular(20),
      ),
      child:
          pw.Text(texto, style: pw.TextStyle(fontSize: 10, color: color)),
    );
  }

  static pw.Widget _filaDato(
      String label, String valor, PdfColor colorValor) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(label,
            style: pw.TextStyle(
                fontSize: 11, color: PdfColor.fromHex('#757575'))),
        pw.Text(valor,
            style: pw.TextStyle(
                fontSize: 11,
                fontWeight: pw.FontWeight.bold,
                color: colorValor)),
      ],
    );
  }

  static pw.Widget _filaTotal(
    String label, String valor,
    PdfColor colorLabel, PdfColor colorValor, {
    bool bold = false,
    double fontSize = 12,
  }) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(label,
            style: pw.TextStyle(
                fontSize: fontSize,
                fontWeight:
                    bold ? pw.FontWeight.bold : pw.FontWeight.normal,
                color: colorLabel)),
        pw.Text(valor,
            style: pw.TextStyle(
                fontSize: fontSize,
                fontWeight:
                    bold ? pw.FontWeight.bold : pw.FontWeight.normal,
                color: colorValor)),
      ],
    );
  }

  static String _formatFecha(DateTime fecha) {
    const meses = [
      'Enero', 'Febrero', 'Marzo', 'Abril', 'Mayo', 'Junio',
      'Julio', 'Agosto', 'Septiembre', 'Octubre', 'Noviembre', 'Diciembre'
    ];
    return '${fecha.day} de ${meses[fecha.month - 1]} ${fecha.year}';
  }
}
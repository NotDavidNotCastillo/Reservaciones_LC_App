import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../themes/app_theme.dart';

class TerminosScreen extends StatelessWidget {
  const TerminosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.fondoClaro,
      appBar: AppBar(
        title: Text('Terminos y Condiciones', style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
        backgroundColor: Colors.white, elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Ultima actualizacion: 1 de Enero de 2025',
              style: GoogleFonts.poppins(fontSize: 12, color: AppTheme.grisTexto)),
          const SizedBox(height: 20),
          ...[
            {'titulo': '1. Aceptacion de los Terminos', 'texto': 'Al utilizar la aplicacion Reservaciones La Ceiba, usted acepta cumplir estos terminos. Si no esta de acuerdo, por favor no utilice nuestros servicios.'},
            {'titulo': '2. Uso del Servicio', 'texto': 'Nuestros servicios estan disponibles para usuarios mayores de 18 anos. Usted es responsable de mantener la confidencialidad de su cuenta y contrasena.'},
            {'titulo': '3. Reservas y Pagos', 'texto': 'Todas las reservas estan sujetas a disponibilidad. El pago se realiza al momento de confirmar la reserva. Aceptamos tarjetas de credito/debito y transferencias bancarias.'},
            {'titulo': '4. Politica de Cancelacion', 'texto': 'Las cancelaciones con mas de 72 horas de anticipacion reciben reembolso completo. Entre 24-72 horas: 50% de reembolso. Menos de 24 horas: sin reembolso.'},
            {'titulo': '5. Responsabilidad', 'texto': 'Reservaciones La Ceiba actua como intermediario entre los viajeros y los operadores turisticos. No somos responsables por condiciones climaticas, cambios en itinerarios por causas de fuerza mayor.'},
            {'titulo': '6. Privacidad', 'texto': 'Recopilamos informacion personal necesaria para procesar reservas. No compartimos su informacion con terceros sin su consentimiento, excepto cuando sea requerido por ley.'},
            {'titulo': '7. Modificaciones', 'texto': 'Nos reservamos el derecho de modificar estos terminos en cualquier momento. Los cambios entraran en vigor al ser publicados en la aplicacion.'},
          ].map((s) => Padding(
            padding: const EdgeInsets.only(bottom: 20),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(s['titulo']!, style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w700, color: AppTheme.oscuro)),
              const SizedBox(height: 8),
              Text(s['texto']!, style: GoogleFonts.poppins(fontSize: 13, color: AppTheme.grisTexto, height: 1.6)),
            ]),
          )),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: AppTheme.verdeLigero, borderRadius: BorderRadius.circular(12)),
            child: Row(children: [
              const Icon(Icons.info_outline, color: AppTheme.verdeBosque),
              const SizedBox(width: 12),
              Expanded(child: Text('Para consultas sobre nuestros terminos escribe a legal@reservaciones.hn',
                  style: GoogleFonts.poppins(fontSize: 12, color: AppTheme.verdeBosque))),
            ]),
          ),
          const SizedBox(height: 20),
        ]),
      ),
    );
  }
}

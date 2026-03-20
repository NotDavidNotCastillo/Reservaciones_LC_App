import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../themes/app_theme.dart';
import '../providers/app_provider.dart';

class IdiomaScreen extends StatelessWidget {
  const IdiomaScreen({super.key});

  final List<Map<String, String>> _idiomas = const [
    {'nombre': 'Espanol', 'bandera': '🇭🇳', 'codigo': 'es'},
    {'nombre': 'English', 'bandera': '🇺🇸', 'codigo': 'en'},
    {'nombre': 'Portugues', 'bandera': '🇧🇷', 'codigo': 'pt'},
    {'nombre': 'Francais', 'bandera': '🇫🇷', 'codigo': 'fr'},
  ];

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    return Scaffold(
      backgroundColor: AppTheme.fondoClaro,
      appBar: AppBar(
        title: Text('Idioma', style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
        backgroundColor: Colors.white, elevation: 0,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _idiomas.length,
        itemBuilder: (_, i) {
          final idioma = _idiomas[i];
          final seleccionado = provider.idiomaSeleccionado == idioma['codigo'];
          return GestureDetector(
            onTap: () {
              provider.setIdioma(idioma['codigo']!);
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content: Text('Idioma cambiado a ${idioma['nombre']}',
                    style: GoogleFonts.poppins()),
                backgroundColor: AppTheme.verdeBosque,
              ));
            },
            child: Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: seleccionado ? AppTheme.verdeLigero : Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: seleccionado ? AppTheme.verdeBosque : AppTheme.grisClaro,
                    width: seleccionado ? 2 : 1),
                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 6)],
              ),
              child: Row(children: [
                Text(idioma['bandera']!, style: const TextStyle(fontSize: 32)),
                const SizedBox(width: 16),
                Expanded(child: Text(idioma['nombre']!,
                    style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w500,
                        color: seleccionado ? AppTheme.verdeBosque : AppTheme.oscuro))),
                if (seleccionado)
                  const Icon(Icons.check_circle, color: AppTheme.verdeBosque),
              ]),
            ),
          );
        },
      ),
    );
  }
}

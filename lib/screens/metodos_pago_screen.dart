import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../themes/app_theme.dart';
import '../providers/app_provider.dart';

class MetodosPagoScreen extends StatelessWidget {
  const MetodosPagoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final metodos = provider.metodosPago;

    return Scaffold(
      backgroundColor: AppTheme.fondoClaro,
      appBar: AppBar(
        title: Text('Metodos de Pago', style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
        backgroundColor: Colors.white, elevation: 0,
      ),
      body: Column(children: [
        Expanded(
          child: metodos.isEmpty
              ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.credit_card_off, size: 64, color: AppTheme.grisClaro),
                  const SizedBox(height: 12),
                  Text('No tienes metodos de pago guardados',
                      style: GoogleFonts.poppins(color: AppTheme.grisTexto)),
                ]))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: metodos.length,
                  itemBuilder: (_, i) {
                    final m = metodos[i];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white, borderRadius: BorderRadius.circular(16),
                        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8)],
                      ),
                      child: Row(children: [
                        Container(width: 48, height: 48,
                          decoration: BoxDecoration(
                              color: AppTheme.azulMarino.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(12)),
                          child: Icon(_iconoMetodo(m['tipo']!), color: AppTheme.azulMarino)),
                        const SizedBox(width: 14),
                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(m['nombre']!, style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                          Text(m['detalle']!, style: GoogleFonts.poppins(fontSize: 12, color: AppTheme.grisTexto)),
                        ])),
                        if (m['principal'] == 'true')
                          Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(color: AppTheme.verdeLigero, borderRadius: BorderRadius.circular(20)),
                            child: Text('Principal', style: GoogleFonts.poppins(color: AppTheme.verdeBosque, fontSize: 11, fontWeight: FontWeight.w600))),
                        IconButton(
                          icon: const Icon(Icons.delete_outline, color: AppTheme.rojo),
                          onPressed: () => provider.eliminarMetodoPago(i),
                        ),
                      ]),
                    );
                  },
                ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: SizedBox(width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => _agregarMetodo(context, provider),
              icon: const Icon(Icons.add),
              label: Text('Agregar metodo de pago', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
            )),
        ),
      ]),
    );
  }

  IconData _iconoMetodo(String tipo) {
    switch (tipo) {
      case 'tarjeta': return Icons.credit_card;
      case 'banco': return Icons.account_balance;
      default: return Icons.money;
    }
  }

  void _agregarMetodo(BuildContext context, AppProvider provider) {
    String tipo = 'tarjeta';
    final numCtrl = TextEditingController();
    final nombreCtrl = TextEditingController();

    showDialog(context: context, builder: (_) => StatefulBuilder(
      builder: (ctx, setS) => AlertDialog(
        title: Text('Agregar metodo de pago', style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          DropdownButtonFormField<String>(
            value: tipo,
            decoration: InputDecoration(labelText: 'Tipo',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8))),
            items: [
              const DropdownMenuItem(value: 'tarjeta', child: Text('Tarjeta de credito/debito')),
              const DropdownMenuItem(value: 'banco', child: Text('Transferencia bancaria')),
              const DropdownMenuItem(value: 'efectivo', child: Text('Efectivo')),
            ],
            onChanged: (v) => setS(() => tipo = v!),
          ),
          const SizedBox(height: 12),
          TextField(controller: nombreCtrl,
              decoration: InputDecoration(labelText: 'Nombre en la tarjeta',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)))),
          const SizedBox(height: 12),
          TextField(controller: numCtrl, keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: tipo == 'tarjeta' ? 'Ultimos 4 digitos' : 'Numero de cuenta',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)))),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () {
              provider.agregarMetodoPago({
                'tipo': tipo,
                'nombre': tipo == 'tarjeta' ? 'Tarjeta ****${numCtrl.text}' : 'Cuenta ${numCtrl.text}',
                'detalle': nombreCtrl.text,
                'principal': provider.metodosPago.isEmpty ? 'true' : 'false',
              });
              Navigator.pop(ctx);
            },
            child: const Text('Agregar'),
          ),
        ],
      ),
    ));
  }
}

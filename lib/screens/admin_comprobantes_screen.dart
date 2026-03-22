import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../themes/app_theme.dart';

class AdminComprobantesScreen extends StatefulWidget {
  const AdminComprobantesScreen({super.key});

  @override
  State<AdminComprobantesScreen> createState() =>
      _AdminComprobantesScreenState();
}

class _AdminComprobantesScreenState extends State<AdminComprobantesScreen> {
  List<Map<String, dynamic>> _comprobantes = [];
  bool _cargando = true;
  String _filtro = 'pendiente';
  RealtimeChannel? _canal; // ← NUEVO

  @override
  void initState() {
    super.initState();
    _cargarComprobantes();
    _suscribirRealtime(); // ← NUEVO
  }

  @override
  void dispose() {
    _canal?.unsubscribe(); // ← NUEVO
    super.dispose();
  }

  // ── Tiempo real: escucha INSERT y UPDATE en comprobantes_pago ─────────────
  void _suscribirRealtime() {
    _canal = Supabase.instance.client
        .channel('admin_comprobantes')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'comprobantes_pago',
          callback: (payload) {
            final nuevo = Map<String, dynamic>.from(payload.newRecord);
            if (!mounted) return;
            setState(() {
              // Insertar al principio (más reciente primero)
              _comprobantes.insert(0, nuevo);
            });
            // Mostrar badge de nuevo comprobante
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Row(children: [
                  const Icon(Icons.receipt_long, color: Colors.white, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '🆕 Nuevo comprobante de ${nuevo['usuario_email'] ?? 'usuario'}',
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                ]),
                backgroundColor: AppTheme.azulMarino,
                duration: const Duration(seconds: 4),
                action: SnackBarAction(
                  label: 'Ver',
                  textColor: AppTheme.dorado,
                  onPressed: () => setState(() => _filtro = 'pendiente'),
                ),
              ),
            );
          },
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.update,
          schema: 'public',
          table: 'comprobantes_pago',
          callback: (payload) {
            final actualizado = Map<String, dynamic>.from(payload.newRecord);
            if (!mounted) return;
            setState(() {
              final idx = _comprobantes
                  .indexWhere((c) => c['id'] == actualizado['id']);
              if (idx != -1) {
                _comprobantes[idx] = actualizado;
              }
            });
          },
        )
        .subscribe();
  }

  Future<void> _cargarComprobantes() async {
    setState(() => _cargando = true);
    try {
      final res = await Supabase.instance.client
          .from('comprobantes_pago')
          .select()
          .order('created_at', ascending: false);
      setState(() {
        _comprobantes = List<Map<String, dynamic>>.from(res);
        _cargando = false;
      });
    } catch (e) {
      setState(() => _cargando = false);
    }
  }

  Future<void> _actualizarEstado(String id, String estado) async {
    try {
      await Supabase.instance.client
          .from('comprobantes_pago')
          .update({'estado': estado}).eq('id', id);
      // No hace falta recargar: el canal UPDATE ya actualiza la lista
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              estado == 'aprobado'
                  ? '✅ Comprobante aprobado'
                  : '❌ Comprobante rechazado',
              style: const TextStyle(color: Colors.white),
            ),
            backgroundColor:
                estado == 'aprobado' ? AppTheme.verdeBosque : AppTheme.rojo,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final filtrados = _comprobantes
        .where((c) => _filtro == 'Todos' || c['estado'] == _filtro)
        .toList();

    // Contador de pendientes para el badge
    final pendientesCount =
        _comprobantes.where((c) => c['estado'] == 'pendiente').length;

    return Scaffold(
      backgroundColor: AppTheme.fondoClaro,
      appBar: AppBar(
        title: Text('Comprobantes de Pago',
            style: GoogleFonts.poppins(
                fontWeight: FontWeight.w700, color: Colors.white)),
        backgroundColor: AppTheme.azulMarino,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          // Badge con número de pendientes
          if (pendientesCount > 0)
            Padding(
              padding: const EdgeInsets.only(right: 4),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  IconButton(
                    icon: const Icon(Icons.pending_actions),
                    onPressed: () => setState(() => _filtro = 'pendiente'),
                  ),
                  Positioned(
                    top: 8, right: 8,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: AppTheme.dorado,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '$pendientesCount',
                        style: const TextStyle(
                            fontSize: 10,
                            color: Colors.white,
                            fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _cargarComprobantes,
          ),
        ],
      ),
      body: Column(children: [
        // ── Indicador en tiempo real ────────────────────────────────────────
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
            Text('Escuchando nuevos comprobantes en tiempo real',
                style: GoogleFonts.poppins(
                    fontSize: 11, color: AppTheme.verdeBosque)),
          ]),
        ),

        // ── FILTROS ──────────────────────────────────────────────────────────
        Container(
          color: Colors.white,
          padding: const EdgeInsets.all(12),
          child: Row(
            children: ['pendiente', 'aprobado', 'rechazado'].map((f) {
              final sel = f == _filtro;
              final color = f == 'aprobado'
                  ? AppTheme.verdeBosque
                  : f == 'rechazado'
                      ? AppTheme.rojo
                      : AppTheme.dorado;
              final count = _comprobantes
                  .where((c) => c['estado'] == f)
                  .length;
              return Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _filtro = f),
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: sel ? color : Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: color),
                    ),
                    child: Text(
                      '${f[0].toUpperCase()}${f.substring(1)} ($count)',
                      style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: sel ? Colors.white : color),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),

        // ── LISTA ────────────────────────────────────────────────────────────
        Expanded(
          child: _cargando
              ? const Center(child: CircularProgressIndicator())
              : filtrados.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.receipt_long,
                              size: 64, color: AppTheme.grisClaro),
                          const SizedBox(height: 16),
                          Text('No hay comprobantes $_filtro',
                              style: GoogleFonts.poppins(
                                  color: AppTheme.grisTexto)),
                        ],
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: _cargarComprobantes,
                      child: ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: filtrados.length,
                        itemBuilder: (_, i) => _ComprobanteCard(
                          comprobante: filtrados[i],
                          onAprobar: () =>
                              _actualizarEstado(filtrados[i]['id'], 'aprobado'),
                          onRechazar: () =>
                              _actualizarEstado(filtrados[i]['id'], 'rechazado'),
                        ),
                      ),
                    ),
        ),
      ]),
    );
  }
}

class _ComprobanteCard extends StatelessWidget {
  final Map<String, dynamic> comprobante;
  final VoidCallback onAprobar;
  final VoidCallback onRechazar;

  const _ComprobanteCard({
    required this.comprobante,
    required this.onAprobar,
    required this.onRechazar,
  });

  @override
  Widget build(BuildContext context) {
    final estado = comprobante['estado'] as String? ?? 'pendiente';
    final esPendiente = estado == 'pendiente';

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.06), blurRadius: 10)
        ],
      ),
      child: Column(children: [
        // Imagen del comprobante
        GestureDetector(
          onTap: () => _verImagen(context, comprobante['imagen_url']),
          child: ClipRRect(
            borderRadius:
                const BorderRadius.vertical(top: Radius.circular(16)),
            child: Image.network(
              comprobante['imagen_url'] ?? '',
              width: double.infinity,
              height: 180,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                height: 180,
                color: AppTheme.fondoClaro,
                child: const Center(
                  child: Icon(Icons.image_not_supported,
                      size: 48, color: AppTheme.grisClaro),
                ),
              ),
            ),
          ),
        ),

        Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(comprobante['usuario_email'] ?? '',
                        style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w600, fontSize: 13),
                        overflow: TextOverflow.ellipsis),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: estado == 'aprobado'
                          ? AppTheme.verdeLigero
                          : estado == 'rechazado'
                              ? Colors.red.shade50
                              : Colors.amber.shade50,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      estado[0].toUpperCase() + estado.substring(1),
                      style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: estado == 'aprobado'
                              ? AppTheme.verdeBosque
                              : estado == 'rechazado'
                                  ? AppTheme.rojo
                                  : AppTheme.dorado),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              _fila('Reserva', () {
  final rid = (comprobante['reserva_id'] ?? '').toString();
  return '#${rid.length >= 8 ? rid.substring(0, 8) : rid}';
}()),
              _fila('Banco', comprobante['banco'] ?? '-'),
              _fila('Referencia', comprobante['numero_referencia'] ?? '-'),
              _fila('Monto',
                  'L ${(comprobante['monto'] as num? ?? 0).toStringAsFixed(2)}'),

              if (esPendiente) ...[
                const SizedBox(height: 12),
                Row(children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppTheme.rojo),
                        foregroundColor: AppTheme.rojo,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30)),
                      ),
                      onPressed: onRechazar,
                      icon: const Icon(Icons.close, size: 16),
                      label: Text('Rechazar',
                          style: GoogleFonts.poppins(fontSize: 13)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30)),
                      ),
                      onPressed: onAprobar,
                      icon: const Icon(Icons.check, size: 16),
                      label: Text('Aprobar',
                          style: GoogleFonts.poppins(fontSize: 13)),
                    ),
                  ),
                ]),
              ],
            ],
          ),
        ),
      ]),
    );
  }

  void _verImagen(BuildContext context, String? url) {
    if (url == null || url.isEmpty) return;
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.black,
        child: Stack(children: [
          InteractiveViewer(
            child: Image.network(url, fit: BoxFit.contain),
          ),
          Positioned(
            top: 8, right: 8,
            child: IconButton(
              icon: const Icon(Icons.close, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _fila(String label, String valor) => Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Row(children: [
          Text('$label: ',
              style: GoogleFonts.poppins(
                  fontSize: 12, color: AppTheme.grisTexto)),
          Text(valor,
              style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.oscuro)),
        ]),
      );
}
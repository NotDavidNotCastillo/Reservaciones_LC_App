import 'package:supabase_flutter/supabase_flutter.dart';

class DisponibilidadService {
  static final _client = Supabase.instance.client;

  // ── OBTENER DISPONIBILIDAD DE UN DESTINO ─────────────────────────────────
  static Future<Map<String, Map<String, dynamic>>> obtenerDisponibilidad(
      String destinoId, DateTime mes) async {
    final inicio = DateTime(mes.year, mes.month, 1);
    final fin = DateTime(mes.year, mes.month + 1, 0);

    try {
      final res = await _client
          .from('disponibilidad')
          .select()
          .eq('destino_id', destinoId)
          .gte('fecha', inicio.toIso8601String().substring(0, 10))
          .lte('fecha', fin.toIso8601String().substring(0, 10));

      final mapa = <String, Map<String, dynamic>>{};
      for (final row in List<Map<String, dynamic>>.from(res)) {
        mapa[row['fecha']] = row;
      }
      return mapa;
    } catch (_) {
      return {};
    }
  }

  // ── VERIFICAR SI UNA FECHA TIENE CUPOS ───────────────────────────────────
  static Future<bool> tieneCupos(
      String destinoId, DateTime fecha, int personasRequeridas) async {
    final fechaStr = fecha.toIso8601String().substring(0, 10);
    try {
      final res = await _client
          .from('disponibilidad')
          .select()
          .eq('destino_id', destinoId)
          .eq('fecha', fechaStr)
          .maybeSingle();

      if (res == null) return true; // Sin registro = disponible
      if (res['bloqueado'] == true) return false;
      final libres =
          (res['cupos_total'] as int) - (res['cupos_reservados'] as int);
      return libres >= personasRequeridas;
    } catch (_) {
      return true;
    }
  }

  // ── RESERVAR CUPOS ───────────────────────────────────────────────────────
  static Future<bool> reservarCupos(
      String destinoId, DateTime fechaLlegada, DateTime fechaSalida,
      int personas) async {
    try {
      DateTime actual = fechaLlegada;
      while (!actual.isAfter(fechaSalida)) {
        final fechaStr = actual.toIso8601String().substring(0, 10);

        final res = await _client
            .from('disponibilidad')
            .select()
            .eq('destino_id', destinoId)
            .eq('fecha', fechaStr)
            .maybeSingle();

        if (res == null) {
          // Crear registro
          await _client.from('disponibilidad').insert({
            'destino_id': destinoId,
            'fecha': fechaStr,
            'cupos_total': 10,
            'cupos_reservados': personas,
            'bloqueado': false,
          });
        } else {
          // Actualizar reservados
          await _client.from('disponibilidad').update({
            'cupos_reservados':
                (res['cupos_reservados'] as int) + personas,
          }).eq('destino_id', destinoId).eq('fecha', fechaStr);
        }
        actual = actual.add(const Duration(days: 1));
      }
      return true;
    } catch (_) {
      return false;
    }
  }

  // ── LIBERAR CUPOS (al cancelar) ──────────────────────────────────────────
  static Future<void> liberarCupos(
      String destinoId, DateTime fechaLlegada, DateTime fechaSalida,
      int personas) async {
    try {
      DateTime actual = fechaLlegada;
      while (!actual.isAfter(fechaSalida)) {
        final fechaStr = actual.toIso8601String().substring(0, 10);
        final res = await _client
            .from('disponibilidad')
            .select()
            .eq('destino_id', destinoId)
            .eq('fecha', fechaStr)
            .maybeSingle();

        if (res != null) {
          final nuevos =
              ((res['cupos_reservados'] as int) - personas).clamp(0, 999);
          await _client.from('disponibilidad').update({
            'cupos_reservados': nuevos,
          }).eq('destino_id', destinoId).eq('fecha', fechaStr);
        }
        actual = actual.add(const Duration(days: 1));
      }
    } catch (_) {}
  }

  // ── ADMIN: BLOQUEAR FECHA ────────────────────────────────────────────────
  static Future<void> bloquearFecha(
      String destinoId, DateTime fecha, bool bloqueado) async {
    final fechaStr = fecha.toIso8601String().substring(0, 10);
    try {
      final res = await _client
          .from('disponibilidad')
          .select()
          .eq('destino_id', destinoId)
          .eq('fecha', fechaStr)
          .maybeSingle();

      if (res == null) {
        await _client.from('disponibilidad').insert({
          'destino_id': destinoId,
          'fecha': fechaStr,
          'cupos_total': 10,
          'cupos_reservados': 0,
          'bloqueado': bloqueado,
        });
      } else {
        await _client.from('disponibilidad').update({
          'bloqueado': bloqueado,
        }).eq('destino_id', destinoId).eq('fecha', fechaStr);
      }
    } catch (_) {}
  }

  // ── ADMIN: ACTUALIZAR CUPOS TOTALES ──────────────────────────────────────
  static Future<void> actualizarCupos(
      String destinoId, DateTime fecha, int cuposTotal) async {
    final fechaStr = fecha.toIso8601String().substring(0, 10);
    try {
      final res = await _client
          .from('disponibilidad')
          .select()
          .eq('destino_id', destinoId)
          .eq('fecha', fechaStr)
          .maybeSingle();

      if (res == null) {
        await _client.from('disponibilidad').insert({
          'destino_id': destinoId,
          'fecha': fechaStr,
          'cupos_total': cuposTotal,
          'cupos_reservados': 0,
          'bloqueado': false,
        });
      } else {
        await _client.from('disponibilidad').update({
          'cupos_total': cuposTotal,
        }).eq('destino_id', destinoId).eq('fecha', fechaStr);
      }
    } catch (_) {}
  }
}
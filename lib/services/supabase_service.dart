import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  static const String url = 'https://yzrcqhjqimnutlgnyjpn.supabase.co';
  static const String anonKey = 'okgglhwisfkxyttqoxxa';

  static SupabaseClient get client => Supabase.instance.client;

  static Future<void> initialize() async {
    await Supabase.initialize(url: url, anonKey: anonKey);
  }

  // ─── USUARIOS ────────────────────────────────────────────────────────────────
  static Future<void> guardarUsuario(Map<String, dynamic> datos) async {
    await client.from('usuarios').upsert(datos);
  }

  static Future<Map<String, dynamic>?> obtenerUsuario(String email) async {
    final res = await client
        .from('usuarios')
        .select()
        .eq('email', email)
        .maybeSingle();
    return res;
  }

  // ─── RESERVAS ────────────────────────────────────────────────────────────────
  static Future<void> guardarReserva(Map<String, dynamic> datos) async {
    await client.from('reservas').insert(datos);
  }

  static Future<List<Map<String, dynamic>>> obtenerReservas() async {
    final res = await client
        .from('reservas')
        .select()
        .order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(res);
  }

  static Future<List<Map<String, dynamic>>> obtenerReservasUsuario(
      String email) async {
    final res = await client
        .from('reservas')
        .select()
        .eq('usuario_email', email)
        .order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(res);
  }

  static Future<void> actualizarEstadoReserva(
      String id, String estado) async {
    await client
        .from('reservas')
        .update({'estado': estado})
        .eq('id', id);
  }

  // ─── FAVORITOS ───────────────────────────────────────────────────────────────
  static Future<void> agregarFavorito(
      String email, String destinoId) async {
    await client.from('favoritos').upsert({
      'usuario_email': email,
      'destino_id': destinoId,
    });
  }

  static Future<void> eliminarFavorito(
      String email, String destinoId) async {
    await client
        .from('favoritos')
        .delete()
        .eq('usuario_email', email)
        .eq('destino_id', destinoId);
  }

  static Future<List<String>> obtenerFavoritos(String email) async {
    final res = await client
        .from('favoritos')
        .select('destino_id')
        .eq('usuario_email', email);
    return List<Map<String, dynamic>>.from(res)
        .map((e) => e['destino_id'] as String)
        .toList();
  }
}
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  static const String url = 'https://yzrcqhjqimnutlgnyjpn.supabase.co';
  static const String anonKey =
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Inl6cmNxaGpxaW1udXRsZ255anBuIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzM5NzQxNTAsImV4cCI6MjA4OTU1MDE1MH0.kTUcsp0Saxod7ydB_Kubl767XJoBZBu2_sl4bHvOxP8';

  static SupabaseClient get client => Supabase.instance.client;

  static Future<void> initialize() async {
    await Supabase.initialize(url: url, anonKey: anonKey);
  }

  // ─── AUTH ────────────────────────────────────────────────────────────────────

  /// Registra un usuario nuevo en Supabase Auth + tabla usuarios (via trigger)
  static Future<AuthResponse> registrar({
    required String email,
    required String password,
    required String nombre,
  }) async {
    final response = await client.auth.signUp(
      email: email,
      password: password,
      data: {'nombre': nombre}, // el trigger lo usa para llenar la tabla
    );
    return response;
  }

  /// Login con email y contraseña reales
  static Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    final response = await client.auth.signInWithPassword(
      email: email,
      password: password,
    );
    return response;
  }

  /// Logout
  static Future<void> logout() async {
    await client.auth.signOut();
  }

  /// Enviar correo de recuperación de contraseña
  static Future<void> recuperarPassword(String email) async {
    await client.auth.resetPasswordForEmail(email);
  }

  /// Sesión activa actual (null si no hay sesión)
  static User? get usuarioAuth => client.auth.currentUser;

  /// Stream de cambios de sesión (login, logout, token refresh)
  static Stream<AuthState> get authStateStream =>
      client.auth.onAuthStateChange;

  // ─── USUARIOS (tabla pública) ─────────────────────────────────────────────

  /// Obtiene el perfil de la tabla usuarios por ID
  static Future<Map<String, dynamic>?> obtenerPerfil(String id) async {
    final res = await client
        .from('usuarios')
        .select()
        .eq('id', id)
        .maybeSingle();
    return res;
  }

  /// Obtiene el perfil por email (para admin)
  static Future<Map<String, dynamic>?> obtenerUsuario(String email) async {
    final res = await client
        .from('usuarios')
        .select()
        .eq('email', email)
        .maybeSingle();
    return res;
  }

  /// Actualiza el perfil del usuario
  static Future<void> actualizarPerfil({
    required String id,
    required Map<String, dynamic> datos,
  }) async {
    await client.from('usuarios').update(datos).eq('id', id);
  }

  /// Upsert completo (para compatibilidad con código existente)
  static Future<void> guardarUsuario(Map<String, dynamic> datos) async {
    await client.from('usuarios').upsert(datos);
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
    await client.from('reservas').update({'estado': estado}).eq('id', id);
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
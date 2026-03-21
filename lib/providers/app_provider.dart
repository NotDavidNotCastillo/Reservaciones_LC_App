import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/models.dart';
import '../data/sample_data.dart';
import '../services/supabase_service.dart';

class AppProvider extends ChangeNotifier {
  Usuario? _usuario;
  final List<Destino> _destinos = SampleData.destinos;
  final List<Reserva> _reservas = [];
  final List<Notificacion> _notificaciones = SampleData.notificaciones;
  final List<String> _favoritos = [];
  final List<Map<String, String>> _metodosPago = [];
  String _categoriaSeleccionada = 'Todos';
  String _idiomaSeleccionado = 'es';
  bool _cargando = false;
  RealtimeChannel? _canalReservas;
  RealtimeChannel? _canalNuevasReservas;
  String? _ultimoEstadoCambiado;
  String? _errorAuth; // ← error de login/registro para mostrar en UI

  Map<String, bool> _ajustesNotif = {
    'reservas': true, 'ofertas': true, 'pagos': true,
    'nuevos': true, 'resenas': true,
  };

  AppProvider() {
    _iniciarSesionDesdeAuth();
  }

  // ─── GETTERS ─────────────────────────────────────────────────────────────────
  Usuario? get usuarioActual => _usuario;
  List<Destino> get destinos => _destinos;
  List<Reserva> get reservas => _reservas;
  List<Notificacion> get notificaciones => _notificaciones;
  List<String> get favoritos => _favoritos;
  List<Map<String, String>> get metodosPago => _metodosPago;
  String get categoriaSeleccionada => _categoriaSeleccionada;
  String get idiomaSeleccionado => _idiomaSeleccionado;
  Map<String, bool> get ajustesNotificaciones => _ajustesNotif;
  bool get cargando => _cargando;
  bool get estaLogueado => _usuario != null;
  bool get esAdmin => _usuario?.esAdmin ?? false;
  String? get ultimoEstadoCambiado => _ultimoEstadoCambiado;
  String? get errorAuth => _errorAuth;
  int get notificacionesNoLeidas =>
      _notificaciones.where((n) => !n.leida).length;

  List<Destino> get destinosOferta =>
      _destinos.where((d) => d.oferta).toList();

  List<Destino> get destinosPopulares {
    final lista = [..._destinos];
    lista.sort((a, b) => b.rating.compareTo(a.rating));
    return lista.take(4).toList();
  }

  // ─── INIT: restaurar sesión desde Supabase Auth ───────────────────────────
  Future<void> _iniciarSesionDesdeAuth() async {
    // Supabase guarda el token localmente — si hay sesión activa, la restaura
    final authUser = SupabaseService.usuarioAuth;
    if (authUser != null) {
      await _cargarPerfilUsuario(authUser);
    }
    notifyListeners();
  }

  /// Carga el perfil desde la tabla usuarios usando el ID del auth
  Future<void> _cargarPerfilUsuario(User authUser) async {
    try {
      final datos = await SupabaseService.obtenerPerfil(authUser.id);
      if (datos != null) {
        _usuario = Usuario(
          id: datos['id'],
          nombre: datos['nombre'] ?? authUser.email!.split('@')[0],
          email: datos['email'] ?? authUser.email!,
          esAdmin: datos['es_admin'] ?? false,
          viajes: datos['viajes'] ?? 0,
          resenas: datos['resenas'] ?? 0,
          telefono: datos['telefono'] ?? '',
          ciudad: datos['ciudad'] ?? '',
        );
      } else {
        // Perfil no existe aún (el trigger puede tardar milisegundos)
        // Creamos uno básico localmente
        _usuario = Usuario(
          id: authUser.id,
          nombre: authUser.userMetadata?['nombre'] ??
              authUser.email!.split('@')[0],
          email: authUser.email!,
          esAdmin: false,
        );
      }
      await _cargarReservasSupabase();
      await _cargarFavoritosSupabase();
      _suscribirReservasRealtime();
      if (_usuario!.esAdmin) {
        _suscribirNuevasReservasAdmin();
      }
    } catch (e) {
      debugPrint('Error cargando perfil: $e');
    }
  }

  // ─── LOGIN con Supabase Auth ──────────────────────────────────────────────
  Future<bool> login(String email, String password) async {
    _cargando = true;
    _errorAuth = null;
    notifyListeners();

    try {
      // Admin especial (sin Auth) — mantenemos compatibilidad
      if (email == 'admin@reservaciones.hn' && password == 'admin123') {
        _usuario = Usuario(
          id: 'admin',
          nombre: 'Administrador',
          email: email,
          esAdmin: true,
        );
        await _cargarReservasSupabase();
        _suscribirNuevasReservasAdmin();
        _cargando = false;
        notifyListeners();
        return true;
      }

      final response = await SupabaseService.login(
        email: email,
        password: password,
      );

      if (response.user != null) {
        await _cargarPerfilUsuario(response.user!);
        _cargando = false;
        notifyListeners();
        return true;
      } else {
        _errorAuth = 'No se pudo iniciar sesión. Verifica tus datos.';
        _cargando = false;
        notifyListeners();
        return false;
      }
    } on AuthException catch (e) {
      _errorAuth = _traducirErrorAuth(e.message);
      _cargando = false;
      notifyListeners();
      return false;
    } catch (e) {
      _errorAuth = 'Error de conexión. Intenta de nuevo.';
      _cargando = false;
      notifyListeners();
      return false;
    }
  }

  // ─── REGISTRO con Supabase Auth ───────────────────────────────────────────
  Future<bool> registro(String nombre, String email, String password) async {
    _cargando = true;
    _errorAuth = null;
    notifyListeners();

    try {
      final response = await SupabaseService.registrar(
        email: email,
        password: password,
        nombre: nombre,
      );

      if (response.user != null) {
        // El trigger en Supabase crea el registro en la tabla usuarios
        // Esperamos un momento para que el trigger se ejecute
        await Future.delayed(const Duration(milliseconds: 500));
        await _cargarPerfilUsuario(response.user!);
        _cargando = false;
        notifyListeners();
        return true;
      } else {
        // Supabase puede pedir confirmación de email
        _errorAuth =
            'Revisa tu correo para confirmar tu cuenta, luego inicia sesión.';
        _cargando = false;
        notifyListeners();
        return false;
      }
    } on AuthException catch (e) {
      _errorAuth = _traducirErrorAuth(e.message);
      _cargando = false;
      notifyListeners();
      return false;
    } catch (e) {
      _errorAuth = 'Error al crear la cuenta. Intenta de nuevo.';
      _cargando = false;
      notifyListeners();
      return false;
    }
  }

  // ─── LOGOUT ───────────────────────────────────────────────────────────────
  Future<void> logout() async {
    _canalReservas?.unsubscribe();
    _canalReservas = null;
    _canalNuevasReservas?.unsubscribe();
    _canalNuevasReservas = null;
    _usuario = null;
    _reservas.clear();
    _favoritos.clear();
    _errorAuth = null;
    try {
      await SupabaseService.logout();
    } catch (_) {}
    notifyListeners();
  }

  // ─── RECUPERAR CONTRASEÑA ─────────────────────────────────────────────────
  Future<bool> recuperarPassword(String email) async {
    try {
      await SupabaseService.recuperarPassword(email);
      return true;
    } catch (_) {
      return false;
    }
  }

  void limpiarErrorAuth() {
    _errorAuth = null;
    notifyListeners();
  }

  // ─── ACTUALIZAR PERFIL ────────────────────────────────────────────────────
  Future<void> actualizarDatosUsuario({
    required String nombre,
    required String telefono,
    required String ciudad,
  }) async {
    if (_usuario == null) return;
    _usuario = Usuario(
      id: _usuario!.id,
      nombre: nombre,
      email: _usuario!.email,
      esAdmin: _usuario!.esAdmin,
      viajes: _usuario!.viajes,
      resenas: _usuario!.resenas,
      telefono: telefono,
      ciudad: ciudad,
    );
    await SupabaseService.actualizarPerfil(
      id: _usuario!.id,
      datos: {
        'nombre': nombre,
        'telefono': telefono,
        'ciudad': ciudad,
      },
    );
    notifyListeners();
  }

  // ─── CANALES REALTIME ─────────────────────────────────────────────────────

  void _suscribirReservasRealtime() {
    _canalReservas?.unsubscribe();
    if (_usuario == null) return;

    _canalReservas = Supabase.instance.client
        .channel('reservas_${_usuario!.id}')
        .onPostgresChanges(
          event: PostgresChangeEvent.update,
          schema: 'public',
          table: 'reservas',
          callback: (PostgresChangePayload payload) {
            final nuevoEstado = payload.newRecord['estado'] as String?;
            final reservaId = payload.newRecord['id'] as String?;
            final emailRow = payload.newRecord['usuario_email'] as String?;

            if (emailRow != _usuario?.email) return;
            if (nuevoEstado == null || reservaId == null) return;

            for (final r in _reservas) {
              if (r.id == reservaId) {
                r.estado = nuevoEstado;
                break;
              }
            }
            _ultimoEstadoCambiado = nuevoEstado;

            if (nuevoEstado == 'confirmada') {
              _notificaciones.insert(0, Notificacion(
                id: DateTime.now().toString(),
                titulo: '✅ Reserva confirmada',
                mensaje: 'Tu pago fue verificado y tu reserva está confirmada.',
                tipo: 'pago', fecha: DateTime.now(),
              ));
            } else if (nuevoEstado == 'cancelada') {
              _notificaciones.insert(0, Notificacion(
                id: DateTime.now().toString(),
                titulo: '❌ Pago rechazado',
                mensaje: 'Tu comprobante fue rechazado. Contáctanos para más info.',
                tipo: 'pago', fecha: DateTime.now(),
              ));
            }
            notifyListeners();
          },
        )
        .subscribe();
  }

  void _suscribirNuevasReservasAdmin() {
    _canalNuevasReservas?.unsubscribe();
    if (_usuario == null || !_usuario!.esAdmin) return;

    _canalNuevasReservas = Supabase.instance.client
        .channel('admin_nuevas_reservas')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'reservas',
          callback: (PostgresChangePayload payload) {
            final r = payload.newRecord;
            if (r.isEmpty) return;
            final yaExiste = _reservas.any((x) => x.id == r['id']);
            if (yaExiste) return;

            final destino = _destinos.firstWhere(
              (d) => d.id == r['destino_id'],
              orElse: () => Destino(
                id: r['destino_id'] ?? '',
                nombre: r['destino_nombre'] ?? 'Destino',
                ubicacion: '', precio: (r['total'] as num? ?? 0).toDouble(),
                rating: 5.0, resenas: 0, descripcion: '',
                imageUrl: r['destino_imagen'] ?? '', duracion: '',
                incluye: [], itinerario: [], categoria: '',
              ),
            );

            _reservas.insert(0, Reserva(
              id: r['id'],
              destino: destino,
              fechaLlegada: DateTime.parse(r['fecha_llegada']),
              fechaSalida: DateTime.parse(r['fecha_salida']),
              adultos: r['adultos'] ?? 1,
              ninos: r['ninos'] ?? 0,
              nombreContacto: r['nombre_contacto'] ?? '',
              telefono: r['telefono'] ?? '',
              email: r['email'] ?? '',
              metodoPago: r['metodo_pago'] ?? '',
              total: (r['total'] as num? ?? 0).toDouble(),
              estado: r['estado'] ?? 'pendiente',
            ));

            _notificaciones.insert(0, Notificacion(
              id: DateTime.now().toString(),
              titulo: '🆕 Nueva reserva recibida',
              mensaje:
                  '${r['nombre_contacto'] ?? 'Un usuario'} reservó ${destino.nombre}.',
              tipo: 'reserva', fecha: DateTime.now(),
            ));
            notifyListeners();
          },
        )
        .subscribe();
  }

  void limpiarUltimoEstado() {
    _ultimoEstadoCambiado = null;
  }

  // ─── RESERVAS ─────────────────────────────────────────────────────────────

  Future<void> _cargarReservasSupabase() async {
    try {
      List<Map<String, dynamic>> data;
      if (_usuario!.esAdmin) {
        data = await SupabaseService.obtenerReservas();
      } else {
        data = await SupabaseService.obtenerReservasUsuario(_usuario!.email);
      }
      _reservas.clear();
      for (final r in data) {
        final destino = _destinos.firstWhere(
          (d) => d.id == r['destino_id'],
          orElse: () => Destino(
            id: r['destino_id'], nombre: r['destino_nombre'],
            ubicacion: '', precio: (r['total'] as num).toDouble(),
            rating: 5.0, resenas: 0, descripcion: '',
            imageUrl: r['destino_imagen'], duracion: '',
            incluye: [], itinerario: [], categoria: '',
          ),
        );
        _reservas.add(Reserva(
          id: r['id'], destino: destino,
          fechaLlegada: DateTime.parse(r['fecha_llegada']),
          fechaSalida: DateTime.parse(r['fecha_salida']),
          adultos: r['adultos'], ninos: r['ninos'] ?? 0,
          nombreContacto: r['nombre_contacto'],
          telefono: r['telefono'], email: r['email'],
          metodoPago: r['metodo_pago'],
          total: (r['total'] as num).toDouble(),
          estado: r['estado'],
        ));
      }
      notifyListeners();
    } catch (e) {
      debugPrint('Error cargando reservas: $e');
    }
  }

  Future<void> _cargarFavoritosSupabase() async {
    try {
      final favs = await SupabaseService.obtenerFavoritos(_usuario!.email);
      _favoritos.clear();
      _favoritos.addAll(favs);
      notifyListeners();
    } catch (e) {
      debugPrint('Error cargando favoritos: $e');
    }
  }

  Future<void> agregarReserva(Reserva reserva) async {
    _reservas.insert(0, reserva);
    _notificaciones.insert(0, Notificacion(
      id: DateTime.now().toString(),
      titulo: 'Reserva confirmada!',
      mensaje: 'Tu viaje a ${reserva.destino.nombre} ha sido registrado.',
      tipo: 'reserva', fecha: DateTime.now(),
    ));
    if (_usuario != null) _usuario!.viajes++;

    try {
      await SupabaseService.guardarReserva({
        'id': reserva.id,
        'destino_id': reserva.destino.id,
        'destino_nombre': reserva.destino.nombre,
        'destino_imagen': reserva.destino.imageUrl,
        'usuario_email': _usuario?.email ?? '',
        'nombre_contacto': reserva.nombreContacto,
        'telefono': reserva.telefono,
        'email': reserva.email,
        'metodo_pago': reserva.metodoPago,
        'adultos': reserva.adultos,
        'ninos': reserva.ninos,
        'total': reserva.total,
        'estado': reserva.estado,
        'fecha_llegada': reserva.fechaLlegada.toIso8601String(),
        'fecha_salida': reserva.fechaSalida.toIso8601String(),
      });
    } catch (e) {
      debugPrint('Error guardando reserva: $e');
    }
    notifyListeners();
  }

  Future<void> cancelarReserva(String id) async {
    _reservas.firstWhere((r) => r.id == id).estado = 'cancelada';
    await SupabaseService.actualizarEstadoReserva(id, 'cancelada');
    notifyListeners();
  }

  Future<void> actualizarEstadoReserva(String id, String estado) async {
    _reservas.firstWhere((r) => r.id == id).estado = estado;
    await SupabaseService.actualizarEstadoReserva(id, estado);
    notifyListeners();
  }

  Future<void> recargarReservas() async {
    await _cargarReservasSupabase();
  }

  // ─── FAVORITOS ────────────────────────────────────────────────────────────

  Future<void> toggleFavorito(String id) async {
    if (_favoritos.contains(id)) {
      _favoritos.remove(id);
      if (_usuario != null) {
        await SupabaseService.eliminarFavorito(_usuario!.email, id);
      }
    } else {
      _favoritos.add(id);
      if (_usuario != null) {
        await SupabaseService.agregarFavorito(_usuario!.email, id);
      }
    }
    notifyListeners();
  }

  bool esFavorito(String id) => _favoritos.contains(id);

  // ─── MÉTODOS PAGO ─────────────────────────────────────────────────────────

  void agregarMetodoPago(Map<String, String> metodo) {
    _metodosPago.add(metodo);
    notifyListeners();
  }

  void eliminarMetodoPago(int index) {
    _metodosPago.removeAt(index);
    notifyListeners();
  }

  // ─── CONFIGURACIÓN ────────────────────────────────────────────────────────

  Future<void> setIdioma(String codigo) async {
    _idiomaSeleccionado = codigo;
    notifyListeners();
  }

  void setAjusteNotificacion(String key, bool valor) {
    _ajustesNotif[key] = valor;
    notifyListeners();
  }

  void setCategoriaSeleccionada(String cat) {
    _categoriaSeleccionada = cat;
    notifyListeners();
  }

  void marcarNotificacionLeida(String id) {
    _notificaciones.firstWhere((n) => n.id == id).leida = true;
    notifyListeners();
  }

  void agregarDestino(Destino destino) {
    _destinos.add(destino);
    notifyListeners();
  }

  void actualizarDestino(Destino destino) {
    final idx = _destinos.indexWhere((d) => d.id == destino.id);
    if (idx != -1) { _destinos[idx] = destino; notifyListeners(); }
  }

  List<Destino> buscarDestinos(String query) {
    if (query.isEmpty) return _destinos;
    return _destinos.where((d) =>
      d.nombre.toLowerCase().contains(query.toLowerCase()) ||
      d.ubicacion.toLowerCase().contains(query.toLowerCase()) ||
      d.categoria.toLowerCase().contains(query.toLowerCase())
    ).toList();
  }

  // ─── HELPER: traducir errores de Supabase Auth al español ─────────────────
  String _traducirErrorAuth(String mensaje) {
    final m = mensaje.toLowerCase();
    if (m.contains('invalid login credentials') || m.contains('invalid credentials')) {
      return 'Correo o contraseña incorrectos.';
    }
    if (m.contains('email not confirmed')) {
      return 'Confirma tu correo antes de iniciar sesión.';
    }
    if (m.contains('user already registered') || m.contains('already registered')) {
      return 'Este correo ya tiene una cuenta. Inicia sesión.';
    }
    if (m.contains('password should be at least')) {
      return 'La contraseña debe tener al menos 6 caracteres.';
    }
    if (m.contains('unable to validate email address')) {
      return 'El correo electrónico no es válido.';
    }
    if (m.contains('network') || m.contains('connection')) {
      return 'Error de conexión. Verifica tu internet.';
    }
    return mensaje;
  }
}
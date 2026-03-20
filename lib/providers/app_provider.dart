import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:convert';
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
  String? _ultimoEstadoCambiado;

  Map<String, bool> _ajustesNotif = {
    'reservas': true, 'ofertas': true, 'pagos': true,
    'nuevos': true, 'resenas': true,
  };

  AppProvider() { _cargarDatos(); }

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
  int get notificacionesNoLeidas =>
      _notificaciones.where((n) => !n.leida).length;

  List<Destino> get destinosOferta =>
      _destinos.where((d) => d.oferta).toList();

  List<Destino> get destinosPopulares {
    final lista = [..._destinos];
    lista.sort((a, b) => b.rating.compareTo(a.rating));
    return lista.take(4).toList();
  }

  Future<void> _cargarDatos() async {
    final prefs = await SharedPreferences.getInstance();
    final usuarioJson = prefs.getString('usuario');
    if (usuarioJson != null) {
      final map = jsonDecode(usuarioJson);
      _usuario = Usuario(
        id: map['id'], nombre: map['nombre'], email: map['email'],
        esAdmin: map['esAdmin'] ?? false,
        viajes: map['viajes'] ?? 0, resenas: map['resenas'] ?? 0,
        telefono: map['telefono'] ?? '', ciudad: map['ciudad'] ?? '',
      );
      if (_usuario != null) {
        await _cargarReservasSupabase();
        await _cargarFavoritosSupabase();
        _suscribirReservasRealtime();
      }
    }
    _idiomaSeleccionado = prefs.getString('idioma') ?? 'es';
    final metodosJson = prefs.getString('metodos_pago');
    if (metodosJson != null) {
      final lista = jsonDecode(metodosJson) as List;
      _metodosPago.addAll(lista.map((e) => Map<String, String>.from(e)));
    }
    notifyListeners();
  }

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
            final reservaId  = payload.newRecord['id'] as String?;
            final emailRow   = payload.newRecord['usuario_email'] as String?;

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

  void limpiarUltimoEstado() {
    _ultimoEstadoCambiado = null;
  }

  Future<void> _guardarUsuarioLocal() async {
    if (_usuario == null) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('usuario', jsonEncode({
      'id': _usuario!.id, 'nombre': _usuario!.nombre,
      'email': _usuario!.email, 'esAdmin': _usuario!.esAdmin,
      'viajes': _usuario!.viajes, 'resenas': _usuario!.resenas,
      'telefono': _usuario!.telefono, 'ciudad': _usuario!.ciudad,
    }));
  }

  Future<void> login(String email, String password) async {
    _cargando = true;
    notifyListeners();
    try {
      if (email == 'admin@reservaciones.hn' && password == 'admin123') {
        _usuario = Usuario(
            id: 'admin', nombre: 'Administrador',
            email: email, esAdmin: true);
      } else {
        final datos = await SupabaseService.obtenerUsuario(email);
        if (datos != null) {
          _usuario = Usuario(
            id: datos['id'], nombre: datos['nombre'],
            email: datos['email'],
            viajes: datos['viajes'] ?? 0,
            resenas: datos['resenas'] ?? 0,
            telefono: datos['telefono'] ?? '',
            ciudad: datos['ciudad'] ?? '',
          );
        } else {
          _usuario = Usuario(
              id: 'user_${email.hashCode}',
              nombre: email.split('@')[0],
              email: email);
          await SupabaseService.guardarUsuario({
            'id': _usuario!.id, 'nombre': _usuario!.nombre,
            'email': _usuario!.email, 'es_admin': false,
          });
        }
      }
      await _guardarUsuarioLocal();
      await _cargarReservasSupabase();
      await _cargarFavoritosSupabase();
      _suscribirReservasRealtime();
    } catch (e) {
      debugPrint('Error login: $e');
    }
    _cargando = false;
    notifyListeners();
  }

  Future<void> logout() async {
    _canalReservas?.unsubscribe();
    _canalReservas = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('usuario');
    _usuario = null;
    _reservas.clear();
    _favoritos.clear();
    notifyListeners();
  }

  Future<void> registro(String nombre, String email, String password) async {
    _usuario = Usuario(
        id: 'user_${email.hashCode}', nombre: nombre, email: email);
    await SupabaseService.guardarUsuario({
      'id': _usuario!.id, 'nombre': nombre,
      'email': email, 'es_admin': false,
    });
    await _guardarUsuarioLocal();
    notifyListeners();
  }

  Future<void> actualizarDatosUsuario({
    required String nombre,
    required String telefono,
    required String ciudad,
  }) async {
    if (_usuario == null) return;
    _usuario = Usuario(
      id: _usuario!.id, nombre: nombre, email: _usuario!.email,
      esAdmin: _usuario!.esAdmin, viajes: _usuario!.viajes,
      resenas: _usuario!.resenas, telefono: telefono, ciudad: ciudad,
    );
    await SupabaseService.guardarUsuario({
      'id': _usuario!.id, 'nombre': nombre,
      'email': _usuario!.email, 'telefono': telefono,
      'ciudad': ciudad, 'es_admin': _usuario!.esAdmin,
    });
    await _guardarUsuarioLocal();
    notifyListeners();
  }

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

  void agregarMetodoPago(Map<String, String> metodo) {
    _metodosPago.add(metodo);
    _guardarMetodosPagoLocal();
    notifyListeners();
  }

  void eliminarMetodoPago(int index) {
    _metodosPago.removeAt(index);
    _guardarMetodosPagoLocal();
    notifyListeners();
  }

  Future<void> _guardarMetodosPagoLocal() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('metodos_pago', jsonEncode(_metodosPago));
  }

  Future<void> setIdioma(String codigo) async {
    _idiomaSeleccionado = codigo;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('idioma', codigo);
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
}

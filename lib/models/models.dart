class Destino {
  final String id, nombre, ubicacion, descripcion, imageUrl, duracion, categoria;
  final double precio, rating;
  final int resenas, descuento;
  final bool oferta;
  final List<String> incluye, itinerario;

  Destino({
    required this.id,
    required this.nombre,
    required this.ubicacion,
    required this.precio,
    required this.rating,
    required this.resenas,
    required this.descripcion,
    required this.imageUrl,
    required this.duracion,
    required this.incluye,
    required this.itinerario,
    required this.categoria,
    this.oferta = false,
    this.descuento = 0,
  });
}

class Reserva {
  final String id, nombreContacto, telefono, email, metodoPago;
  final Destino destino;
  final DateTime fechaLlegada, fechaSalida;
  final int adultos, ninos;
  final double total;
  String estado;

  Reserva({
    required this.id,
    required this.destino,
    required this.fechaLlegada,
    required this.fechaSalida,
    required this.adultos,
    required this.ninos,
    required this.nombreContacto,
    required this.telefono,
    required this.email,
    required this.metodoPago,
    required this.total,
    this.estado = 'pendiente',
  });
}

class Usuario {
  final String id, nombre, email;
  final bool esAdmin;
  int viajes, resenas, favoritos;
  String telefono, ciudad;

  Usuario({
    required this.id,
    required this.nombre,
    required this.email,
    this.esAdmin = false,
    this.viajes = 0,
    this.resenas = 0,
    this.favoritos = 0,
    this.telefono = '',
    this.ciudad = '',
  });
}

class Notificacion {
  final String id, titulo, mensaje, tipo;
  final DateTime fecha;
  bool leida;

  Notificacion({
    required this.id,
    required this.titulo,
    required this.mensaje,
    required this.tipo,
    required this.fecha,
    this.leida = false,
  });
}
import '../models/models.dart';

class SampleData {
  static List<Destino> destinos = [
    Destino(
      id: '1', nombre: 'Cayos Cochinos', ubicacion: 'Islas de la Bahia',
      precio: 2850, rating: 4.9, resenas: 234,
      descripcion: 'Descubre el paraiso escondido de Honduras. Cayos Cochinos es un archipielago de islas virgenes con aguas cristalinas, arrecifes de coral y playas de arena blanca.',
      imageUrl: 'https://images.unsplash.com/photo-1559827291-72ee739d0d9a?w=800',
      duracion: '3 dias / 2 noches',
      incluye: ['Transporte en lancha', 'Snorkel y equipo', 'Guia certificado', 'Desayuno incluido', 'Seguro de viaje'],
      itinerario: ['Dia 1: Salida desde La Ceiba, llegada y snorkel', 'Dia 2: Tour en lancha por los cayos', 'Dia 3: Playa libre y regreso'],
      categoria: 'Tours',
    ),
    Destino(
      id: '2', nombre: 'Pico Bonito', ubicacion: 'La Ceiba, Atlantida',
      precio: 1950, rating: 4.7, resenas: 189,
      descripcion: 'El Parque Nacional Pico Bonito es uno de los mas impresionantes de Centroamerica. Con cascadas espectaculares y rios turquesa.',
      imageUrl: 'https://images.unsplash.com/photo-1448375240586-882707db888b?w=800',
      duracion: '2 dias / 1 noche',
      incluye: ['Transporte terrestre', 'Guia de montana', 'Equipo de senderismo', 'Almuerzo tipico', 'Entrada al parque'],
      itinerario: ['Dia 1: Llegada, senderismo cascada El Bejuco', 'Dia 2: Caminata al mirador y rappel'],
      categoria: 'Tours', oferta: true, descuento: 15,
    ),
    Destino(
      id: '3', nombre: 'Roatan', ubicacion: 'Islas de la Bahia',
      precio: 4500, rating: 4.8, resenas: 521,
      descripcion: 'Roatan es la joya del Caribe hondureno con el segundo arrecife de coral mas grande del mundo.',
      imageUrl: 'https://images.unsplash.com/photo-1544551763-46a013bb70d5?w=800',
      duracion: '5 dias / 4 noches',
      incluye: ['Vuelo o ferry', 'Hotel frente al mar', 'Buceo certificado', 'Desayuno y cena', 'Tour en bote'],
      itinerario: ['Dia 1: Llegada', 'Dia 2: Buceo', 'Dia 3: Kayak', 'Dia 4: West End', 'Dia 5: Regreso'],
      categoria: 'Paquetes', oferta: true, descuento: 20,
    ),
    Destino(
      id: '4', nombre: 'Rio Cangrejal', ubicacion: 'La Ceiba, Atlantida',
      precio: 1200, rating: 4.6, resenas: 143,
      descripcion: 'El rio Cangrejal ofrece rafting de clase III y IV, rodeado de selva tropical y montanas.',
      imageUrl: 'https://images.unsplash.com/photo-1506905925346-21bda4d32df4?w=800',
      duracion: '1 dia',
      incluye: ['Equipo de rafting', 'Guia experto', 'Almuerzo tipico', 'Transporte', 'Fotos'],
      itinerario: ['Manana: Briefing y calentamiento', 'Tarde: 4 horas de rafting', 'Cierre: Almuerzo y regreso'],
      categoria: 'Hoteles',
    ),
    Destino(
      id: '5', nombre: 'Copan Ruinas', ubicacion: 'Copan, Occidente',
      precio: 3200, rating: 4.9, resenas: 387,
      descripcion: 'Las ruinas mayas de Copan son Patrimonio de la Humanidad UNESCO.',
      imageUrl: 'https://images.unsplash.com/photo-1518638150340-f706e86654de?w=800',
      duracion: '3 dias / 2 noches',
      incluye: ['Transporte', 'Hotel boutique', 'Arqueologo guia', 'Entrada al sitio', 'Macaw Mountain'],
      itinerario: ['Dia 1: Pueblo colonial', 'Dia 2: Sitio arqueologico', 'Dia 3: Macaw Mountain'],
      categoria: 'Paquetes',
    ),
    Destino(
      id: '6', nombre: 'Lago de Yojoa', ubicacion: 'Cortes / Santa Barbara',
      precio: 890, rating: 4.4, resenas: 98,
      descripcion: 'El unico lago natural de Honduras, ideal para pesca, kayak y avistamiento de aves.',
      imageUrl: 'https://images.unsplash.com/photo-1501854140801-50d01698950b?w=800',
      duracion: '2 dias / 1 noche',
      incluye: ['Transporte', 'Cabana', 'Kayak', 'Guia de aves', 'Desayuno'],
      itinerario: ['Dia 1: Pesca y kayak', 'Dia 2: Aves y ruinas'],
      categoria: 'Ofertas', oferta: true, descuento: 10,
    ),
  ];

  static List<Notificacion> notificaciones = [
    Notificacion(id: '1', titulo: 'Reserva confirmada!', mensaje: 'Tu viaje a Cayos Cochinos del 15-18 Mar ha sido confirmado.', tipo: 'reserva', fecha: DateTime.now().subtract(const Duration(hours: 2))),
    Notificacion(id: '2', titulo: 'Oferta especial', mensaje: '20% de descuento en paquetes a Roatan. Solo por esta semana!', tipo: 'oferta', fecha: DateTime.now().subtract(const Duration(hours: 5))),
    Notificacion(id: '3', titulo: 'Recordatorio de pago', mensaje: 'Tu pago para el tour al Rio Cangrejal vence manana.', tipo: 'pago', fecha: DateTime.now().subtract(const Duration(days: 1))),
    Notificacion(id: '4', titulo: 'Nuevos destinos', mensaje: 'Hemos agregado 3 nuevos tours a la zona de Copan Ruinas.', tipo: 'nuevo', fecha: DateTime.now().subtract(const Duration(days: 2))),
    Notificacion(id: '5', titulo: 'Resena publicada', mensaje: 'Tu resena de Pico Bonito fue publicada exitosamente.', tipo: 'resena', fecha: DateTime.now().subtract(const Duration(days: 3))),
  ];
}

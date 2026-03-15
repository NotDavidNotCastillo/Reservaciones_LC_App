// lib/models/TourPackage.dart
class TourPackage {
  final String id;
  final String title;
  final String description;
  final double price;
  final String duration;
  final String imageUrl;
  final String location;
  
  TourPackage({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.duration,
    required this.imageUrl,
    required this.location,
  });
  
  // Datos de ejemplo
  static List<TourPackage> getSamplePackages() {
    return [
      TourPackage(
        id: '1',
        title: 'Cabañas y Restaurante Los Mazapanes',
        description: 'Los Mazapanes están ubicadas frente al mar. Todas las habitaciones tienen ventilador y baño privado. Cuenta con espacio para celebraciones varias. Ideal para pasarla entre amigos y/o familiares.',
        price: 35,
        duration: '1.5 horas',
        imageUrl: 'https://www.reservacioneslaceiba.com/wp-content/uploads/2020/10/IMG-20190918-WA0061-700x430.jpg',
        location: 'Río Coco',
      ),
      TourPackage(
        id: '2',
        title: 'Tour de Piña',
        description: 'Recorrido desarrollado en las plantaciones de piña más grandes del país; único e incomparable. Conocerás el proceso y preparación de las plantaciones de piña. Como parte del recorrido, experimentarás un delicioso mamado de piña, forma tradicional que los trabajadores de las plantaciones se hidratan. También tendrás la oportunidad de comprar artesanías hechas por manos de jóvenes artesanos locales.',
        price: 20,
        duration: '2 - 3 horas',
        imageUrl: 'https://www.reservacioneslaceiba.com/wp-content/uploads/2020/10/IMG_20200225_095120-653x430.jpg',
        location: 'El Porvenir',
      ),
      TourPackage(
        id: '3',
        title: 'Tour de Casabe',
        description: 'Te vas a embarcar en una experiencial cultural maravillosa, visitando la fábrica operada por mujeres de la comunidad de La Unión que producen casabe. El Casabe es una torta de yuca, alimento tradicional de los garífunas. Durante el tour aprenderás sobre el proceso tradicional, los instrumentos que usan, las propiedades y preparación de este patrimonio gastronómico del Caribe, así como de su proceso de saborización y comercialización. Termina degustando esta delicia con diferentes sabores.',
        price: 15,
        duration: '2 horas',
        imageUrl: 'https://www.reservacioneslaceiba.com/wp-content/uploads/2020/10/Fabrica-de-Casabe-Ereba-Chips-WWF-Guatemala-Mesoamerica-uai-1440x965-1-700x430.jpg',
        location: 'Andes',
      ),
      TourPackage(
        id: '4',
        title: 'Cabañas del Bosque',
        description: 'Este Hotel está ubicado en la cordillera Nombre de Dios, frente al Parque Nacional Pico Bonito, en la comunidad de Las Mangas. Posee 3 cabañas, de 2 habitaciones cada una, con capacidad de 4 personas por habitación.\nIdeal para descansar, disfrutar de la naturaleza, el río y las actividades que ofrecen los guías de Cangrejal Tours.',
        price: 40,
        duration: '1 día',
        imageUrl: 'https://www.reservacioneslaceiba.com/wp-content/uploads/2020/10/Caba%C3%B1as-de-Bosque-Foto-Isis-ICA-9.jpg',
        location: 'Centro Histórico',
      ),
    ];
  }
}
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
        title: 'Aventura en la Selva',
        description: 'Explora la biodiversidad de la selva con guías expertos. Incluye caminatas, avistamiento de aves y visita a cascadas.',
        price: 89.99,
        duration: '2 días',
        imageUrl: 'https://via.placeholder.com/300x200/2E7D32/FFFFFF?text=Selva',
        location: 'Amazonas',
      ),
      TourPackage(
        id: '2',
        title: 'Tour Playero',
        description: 'Relájate en las mejores playas del caribe. Incluye transporte, almuerzo y equipo de snorkel.',
        price: 129.99,
        duration: '3 días',
        imageUrl: 'https://via.placeholder.com/300x200/1565C0/FFFFFF?text=Playa',
        location: 'Caribe',
      ),
      TourPackage(
        id: '3',
        title: 'Aventura Montañosa',
        description: 'Senderismo, camping y vistas panorámicas en la montaña. Ideal para amantes de la naturaleza.',
        price: 199.99,
        duration: '4 días',
        imageUrl: 'https://via.placeholder.com/300x200/795548/FFFFFF?text=Montaña',
        location: 'Andes',
      ),
      TourPackage(
        id: '4',
        title: 'City Tour Histórico',
        description: 'Recorre los lugares más emblemáticos de la ciudad. Incluye museos y guía turístico.',
        price: 59.99,
        duration: '1 día',
        imageUrl: 'https://via.placeholder.com/300x200/FFB300/000000?text=Ciudad',
        location: 'Centro Histórico',
      ),
    ];
  }
}
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import '../themes/app_theme.dart';
import 'login_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _ctrl = PageController();
  int _page = 0;

  final _slides = [
    {
      'titulo': 'Descubre Honduras',
      'subtitulo': 'Explora los destinos más increíbles de nuestro hermoso país, desde playas paradisíacas hasta montañas majestuosas.',
      'icono': Icons.explore,
      'imagen': 'https://images.unsplash.com/photo-1559827291-72ee739d0d9a?w=800',
    },
    {
      'titulo': 'Reserva Fácil',
      'subtitulo': 'Encuentra el tour perfecto, selecciona tus fechas y reserva en minutos. Todo desde tu celular.',
      'icono': Icons.calendar_today,
      'imagen': 'https://images.unsplash.com/photo-1544551763-46a013bb70d5?w=800',
    },
    {
      'titulo': 'Vive la Aventura',
      'subtitulo': 'Cayos Cochinos, Roatán, Copán y más destinos únicos te esperan. ¡Tu próxima aventura comienza aquí!',
      'icono': Icons.beach_access,
      'imagen': 'https://images.unsplash.com/photo-1506905925346-21bda4d32df4?w=800',
    },
  ];

  void _goLogin() => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen()));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          PageView.builder(
            controller: _ctrl,
            onPageChanged: (i) => setState(() => _page = i),
            itemCount: _slides.length,
            itemBuilder: (_, i) {
              final s = _slides[i];
              return Stack(fit: StackFit.expand, children: [
                Image.network(s['imagen'] as String, fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(color: AppTheme.verdeBosque)),
                Container(decoration: BoxDecoration(
                  gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Colors.black.withValues(alpha: 0.75)]),
                )),
                Positioned(bottom: 180, left: 32, right: 32,
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(16)),
                      child: Icon(s['icono'] as IconData, color: Colors.white, size: 32),
                    ),
                    const SizedBox(height: 16),
                    Text(s['titulo'] as String, style: GoogleFonts.poppins(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 12),
                    Text(s['subtitulo'] as String, style: GoogleFonts.poppins(color: Colors.white70, fontSize: 15, height: 1.5)),
                  ]),
                ),
              ]);
            },
          ),
          Positioned(top: 52, right: 20,
            child: TextButton(onPressed: _goLogin,
              child: Text('Omitir', style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.w500))),
          ),
          Positioned(bottom: 50, left: 32, right: 32,
            child: Column(children: [
              SmoothPageIndicator(controller: _ctrl, count: _slides.length,
                effect: const WormEffect(dotColor: Colors.white38, activeDotColor: Colors.white, dotHeight: 8, dotWidth: 8)),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: AppTheme.verdeBosque,
                    padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(50))),
                  onPressed: () {
                    if (_page < _slides.length - 1) {
                      _ctrl.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
                    } else { _goLogin(); }
                  },
                  child: Text(_page < _slides.length - 1 ? 'Siguiente' : 'Comenzar',
                      style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 16)),
                ),
              ),
            ]),
          ),
        ],
      ),
    );
  }
}

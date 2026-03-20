import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../themes/app_theme.dart';
import '../providers/app_provider.dart';
import 'main_screen.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailCtrl = TextEditingController();
  final _passCtrl  = TextEditingController();
  bool _obscure = true, _loading = false;
  String? _error;

  void _login() async {
    if (_emailCtrl.text.isEmpty || _passCtrl.text.isEmpty) {
      setState(() => _error = 'Por favor completa todos los campos'); return;
    }
    setState(() { _loading = true; _error = null; });
    await Future.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;
    context.read<AppProvider>().login(_emailCtrl.text, _passCtrl.text);
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const MainScreen()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.fondoClaro,
      body: SingleChildScrollView(
        child: Column(children: [
          // Header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(24, 80, 24, 40),
            decoration: const BoxDecoration(
              color: AppTheme.verdeBosque,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(40)),
            ),
            child: Column(children: [
              Container(width: 80, height: 80,
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
                child: const Icon(Icons.landscape, size: 48, color: AppTheme.verdeBosque)),
              const SizedBox(height: 16),
              Text('Reservaciones', style: GoogleFonts.poppins(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w700)),
              Text('La Ceiba', style: GoogleFonts.pacifico(color: AppTheme.dorado, fontSize: 18)),
              const SizedBox(height: 4),
              Text('¡Conectando tus destinos!', style: GoogleFonts.poppins(color: Colors.white70, fontSize: 13)),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const SizedBox(height: 8),
              Text('Iniciar Sesión', style: GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.w700, color: AppTheme.oscuro)),
              const SizedBox(height: 24),
              if (_error != null)
                Container(
                  padding: const EdgeInsets.all(12), margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(color: Colors.red.shade50, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.red.shade200)),
                  child: Row(children: [
                    const Icon(Icons.error_outline, color: Colors.red, size: 18), const SizedBox(width: 8),
                    Expanded(child: Text(_error!, style: GoogleFonts.poppins(color: Colors.red, fontSize: 13))),
                  ]),
                ),
              Text('Correo electrónico', style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w500, color: AppTheme.oscuro)),
              const SizedBox(height: 8),
              TextField(controller: _emailCtrl, keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(hintText: 'tucorreo@email.com', prefixIcon: Icon(Icons.email_outlined, color: AppTheme.verdeBosque))),
              const SizedBox(height: 16),
              Text('Contraseña', style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w500, color: AppTheme.oscuro)),
              const SizedBox(height: 8),
              TextField(controller: _passCtrl, obscureText: _obscure,
                decoration: InputDecoration(
                  hintText: '••••••••',
                  prefixIcon: const Icon(Icons.lock_outline, color: AppTheme.verdeBosque),
                  suffixIcon: IconButton(
                    icon: Icon(_obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: AppTheme.grisTexto),
                    onPressed: () => setState(() => _obscure = !_obscure),
                  ),
                )),
              Align(alignment: Alignment.centerRight,
                child: TextButton(onPressed: () {},
                  child: Text('¿Olvidaste tu contraseña?', style: GoogleFonts.poppins(color: AppTheme.verdeBosque, fontSize: 13)))),
              const SizedBox(height: 8),
              SizedBox(width: double.infinity,
                child: ElevatedButton(
                  onPressed: _loading ? null : _login,
                  child: _loading
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : const Text('Iniciar Sesión'),
                )),
              const SizedBox(height: 16),
              SizedBox(width: double.infinity,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    side: const BorderSide(color: AppTheme.grisClaro),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(50)),
                  ),
                  onPressed: _login,
                  icon: const Icon(Icons.g_mobiledata, color: Colors.red, size: 28),
                  label: Text('Continuar con Google', style: GoogleFonts.poppins(color: AppTheme.oscuro, fontWeight: FontWeight.w500)),
                )),
              const SizedBox(height: 20),
              // Credenciales de prueba
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: AppTheme.verdeLigero, borderRadius: BorderRadius.circular(12)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('💡 Credenciales de prueba:', style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: AppTheme.verdeBosque)),
                  const SizedBox(height: 4),
                  Text('Usuario: cualquier correo + contraseña', style: GoogleFonts.poppins(fontSize: 11, color: AppTheme.grisTexto)),
                  Text('Admin: admin@reservaciones.hn / admin123', style: GoogleFonts.poppins(fontSize: 11, color: AppTheme.grisTexto)),
                ]),
              ),
              const SizedBox(height: 24),
              Center(child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                Text('¿No tienes cuenta? ', style: GoogleFonts.poppins(color: AppTheme.grisTexto, fontSize: 14)),
                GestureDetector(
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RegisterScreen())),
                  child: Text('Regístrate', style: GoogleFonts.poppins(color: AppTheme.verdeBosque, fontWeight: FontWeight.w600, fontSize: 14)),
                ),
              ])),
            ]),
          ),
        ]),
      ),
    );
  }
}

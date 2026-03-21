import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../themes/app_theme.dart';
import '../providers/app_provider.dart';
import 'main_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nombreCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _pass2Ctrl = TextEditingController();
  bool _ob1 = true, _ob2 = true;
  String? _errorLocal;

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _pass2Ctrl.dispose();
    super.dispose();
  }

  Future<void> _registrar() async {
    setState(() => _errorLocal = null);
    context.read<AppProvider>().limpiarErrorAuth();

    final nombre = _nombreCtrl.text.trim();
    final email = _emailCtrl.text.trim();
    final pass = _passCtrl.text;
    final pass2 = _pass2Ctrl.text;

    // Validaciones locales
    if (nombre.isEmpty || email.isEmpty || pass.isEmpty) {
      setState(() => _errorLocal = 'Por favor completa todos los campos');
      return;
    }
    if (pass != pass2) {
      setState(() => _errorLocal = 'Las contraseñas no coinciden');
      return;
    }
    if (pass.length < 6) {
      setState(() => _errorLocal = 'La contraseña debe tener al menos 6 caracteres');
      return;
    }
    if (!email.contains('@') || !email.contains('.')) {
      setState(() => _errorLocal = 'Ingresa un correo válido');
      return;
    }

    final exito = await context.read<AppProvider>().registro(nombre, email, pass);

    if (!mounted) return;

    if (exito) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const MainScreen()),
        (_) => false,
      );
    }
    // Si falla, el error ya está en provider.errorAuth
  }

  Widget _campo(
    String label,
    IconData icon,
    TextEditingController ctrl,
    String hint, {
    TextInputType tipo = TextInputType.text,
  }) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label,
          style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: AppTheme.oscuro)),
      const SizedBox(height: 8),
      TextField(
        controller: ctrl,
        keyboardType: tipo,
        onChanged: (_) {
          if (_errorLocal != null) setState(() => _errorLocal = null);
          context.read<AppProvider>().limpiarErrorAuth();
        },
        decoration: InputDecoration(
          hintText: hint,
          prefixIcon: Icon(icon, color: AppTheme.verdeBosque),
        ),
      ),
    ]);
  }

  Widget _campoPass(
    String label,
    TextEditingController ctrl,
    bool ob,
    VoidCallback toggle,
  ) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label,
          style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: AppTheme.oscuro)),
      const SizedBox(height: 8),
      TextField(
        controller: ctrl,
        obscureText: ob,
        onChanged: (_) {
          if (_errorLocal != null) setState(() => _errorLocal = null);
          context.read<AppProvider>().limpiarErrorAuth();
        },
        decoration: InputDecoration(
          hintText: '••••••••',
          prefixIcon:
              const Icon(Icons.lock_outline, color: AppTheme.verdeBosque),
          suffixIcon: IconButton(
            icon: Icon(
                ob
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                color: AppTheme.grisTexto),
            onPressed: toggle,
          ),
        ),
      ),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final errorMostrar = _errorLocal ?? provider.errorAuth;

    return Scaffold(
      backgroundColor: AppTheme.fondoClaro,
      appBar: AppBar(
        title: Text('Crear Cuenta',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // ── ENCABEZADO ─────────────────────────────────────────────────
          Center(
            child: Column(children: [
              Container(
                width: 70, height: 70,
                decoration: BoxDecoration(
                    color: AppTheme.verdeLigero,
                    borderRadius: BorderRadius.circular(20)),
                child: const Icon(Icons.person_add,
                    size: 40, color: AppTheme.verdeBosque),
              ),
              const SizedBox(height: 12),
              Text('Únete a nosotros',
                  style: GoogleFonts.poppins(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.oscuro)),
              Text('Crea tu cuenta gratis',
                  style: GoogleFonts.poppins(
                      color: AppTheme.grisTexto, fontSize: 14)),
            ]),
          ),
          const SizedBox(height: 28),

          // ── ERROR ───────────────────────────────────────────────────────
          if (errorMostrar != null)
            Container(
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.red.shade200),
              ),
              child: Row(children: [
                const Icon(Icons.error_outline, color: Colors.red, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(errorMostrar,
                      style: GoogleFonts.poppins(
                          color: Colors.red, fontSize: 13)),
                ),
              ]),
            ),

          // ── CAMPOS ─────────────────────────────────────────────────────
          _campo('Nombre completo', Icons.person_outline, _nombreCtrl,
              'Carlos Mejía'),
          const SizedBox(height: 14),
          _campo('Correo electrónico', Icons.email_outlined, _emailCtrl,
              'tucorreo@email.com',
              tipo: TextInputType.emailAddress),
          const SizedBox(height: 14),
          _campoPass('Contraseña', _passCtrl, _ob1,
              () => setState(() => _ob1 = !_ob1)),
          const SizedBox(height: 14),
          _campoPass('Confirmar contraseña', _pass2Ctrl, _ob2,
              () => setState(() => _ob2 = !_ob2)),

          const SizedBox(height: 8),
          Text('Mínimo 6 caracteres',
              style: GoogleFonts.poppins(
                  fontSize: 11, color: AppTheme.grisTexto)),

          const SizedBox(height: 28),

          // ── BOTÓN ──────────────────────────────────────────────────────
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: provider.cargando ? null : _registrar,
              child: provider.cargando
                  ? const SizedBox(
                      width: 20, height: 20,
                      child: CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 2))
                  : const Text('Crear Cuenta'),
            ),
          ),

          const SizedBox(height: 20),

          // ── IR A LOGIN ─────────────────────────────────────────────────
          Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('¿Ya tienes cuenta? ',
                    style: GoogleFonts.poppins(
                        color: AppTheme.grisTexto, fontSize: 14)),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Text('Inicia sesión',
                      style: GoogleFonts.poppins(
                          color: AppTheme.verdeBosque,
                          fontWeight: FontWeight.w600,
                          fontSize: 14)),
                ),
              ],
            ),
          ),
        ]),
      ),
    );
  }
}
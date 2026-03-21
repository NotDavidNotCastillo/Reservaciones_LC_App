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
  final _passCtrl = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    final email = _emailCtrl.text.trim();
    final pass = _passCtrl.text;

    if (email.isEmpty || pass.isEmpty) {
      context.read<AppProvider>().limpiarErrorAuth();
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Por favor completa todos los campos'),
        backgroundColor: AppTheme.rojo,
      ));
      return;
    }

    final exito = await context.read<AppProvider>().login(email, pass);

    if (!mounted) return;
    if (exito) {
      Navigator.pushReplacement(
        context, MaterialPageRoute(builder: (_) => const MainScreen()));
    }
    // Si falla, el error ya está en provider.errorAuth y se muestra abajo
  }

  void _mostrarRecuperarPassword() {
    final ctrl = TextEditingController(text: _emailCtrl.text.trim());
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Recuperar contraseña',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          Text('Te enviaremos un enlace para restablecer tu contraseña.',
              style: GoogleFonts.poppins(fontSize: 13, color: AppTheme.grisTexto)),
          const SizedBox(height: 16),
          TextField(
            controller: ctrl,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              labelText: 'Correo electrónico',
              prefixIcon: Icon(Icons.email_outlined, color: AppTheme.verdeBosque),
            ),
          ),
        ]),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancelar',
                style: GoogleFonts.poppins(color: AppTheme.grisTexto)),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              final exito = await context
                  .read<AppProvider>()
                  .recuperarPassword(ctrl.text.trim());
              if (!mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content: Text(exito
                    ? '📧 Revisa tu correo para restablecer tu contraseña'
                    : 'No se pudo enviar el correo. Verifica el email.'),
                backgroundColor: exito ? AppTheme.verdeBosque : AppTheme.rojo,
              ));
            },
            child: Text('Enviar', style: GoogleFonts.poppins()),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();

    return Scaffold(
      backgroundColor: AppTheme.fondoClaro,
      body: SingleChildScrollView(
        child: Column(children: [
          // ── HEADER ──────────────────────────────────────────────────────
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(24, 80, 24, 40),
            decoration: const BoxDecoration(
              color: AppTheme.verdeBosque,
              borderRadius:
                  BorderRadius.vertical(bottom: Radius.circular(40)),
            ),
            child: Column(children: [
              Container(
                width: 80, height: 80,
                decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20)),
                child: const Icon(Icons.landscape,
                    size: 48, color: AppTheme.verdeBosque),
              ),
              const SizedBox(height: 16),
              Text('Reservaciones',
                  style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w700)),
              Text('La Ceiba',
                  style: GoogleFonts.pacifico(
                      color: AppTheme.dorado, fontSize: 18)),
              const SizedBox(height: 4),
              Text('¡Conectando tus destinos!',
                  style: GoogleFonts.poppins(
                      color: Colors.white70, fontSize: 13)),
            ]),
          ),

          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 8),
                Text('Iniciar Sesión',
                    style: GoogleFonts.poppins(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.oscuro)),
                const SizedBox(height: 24),

                // ── ERROR de Auth ──────────────────────────────────────────
                if (provider.errorAuth != null)
                  Container(
                    padding: const EdgeInsets.all(12),
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.red.shade200),
                    ),
                    child: Row(children: [
                      const Icon(Icons.error_outline,
                          color: Colors.red, size: 18),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(provider.errorAuth!,
                            style: GoogleFonts.poppins(
                                color: Colors.red, fontSize: 13)),
                      ),
                    ]),
                  ),

                // ── CAMPOS ────────────────────────────────────────────────
                Text('Correo electrónico',
                    style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: AppTheme.oscuro)),
                const SizedBox(height: 8),
                TextField(
                  controller: _emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  onChanged: (_) => provider.limpiarErrorAuth(),
                  decoration: const InputDecoration(
                    hintText: 'tucorreo@email.com',
                    prefixIcon: Icon(Icons.email_outlined,
                        color: AppTheme.verdeBosque),
                  ),
                ),
                const SizedBox(height: 16),
                Text('Contraseña',
                    style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: AppTheme.oscuro)),
                const SizedBox(height: 8),
                TextField(
                  controller: _passCtrl,
                  obscureText: _obscure,
                  onChanged: (_) => provider.limpiarErrorAuth(),
                  decoration: InputDecoration(
                    hintText: '••••••••',
                    prefixIcon: const Icon(Icons.lock_outline,
                        color: AppTheme.verdeBosque),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscure
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        color: AppTheme.grisTexto,
                      ),
                      onPressed: () => setState(() => _obscure = !_obscure),
                    ),
                  ),
                ),

                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: _mostrarRecuperarPassword,
                    child: Text('¿Olvidaste tu contraseña?',
                        style: GoogleFonts.poppins(
                            color: AppTheme.verdeBosque, fontSize: 13)),
                  ),
                ),
                const SizedBox(height: 8),

                // ── BOTÓN LOGIN ───────────────────────────────────────────
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: provider.cargando ? null : _login,
                    child: provider.cargando
                        ? const SizedBox(
                            width: 20, height: 20,
                            child: CircularProgressIndicator(
                                color: Colors.white, strokeWidth: 2))
                        : const Text('Iniciar Sesión'),
                  ),
                ),

                const SizedBox(height: 20),

                // ── INFO admin ────────────────────────────────────────────
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                      color: AppTheme.verdeLigero,
                      borderRadius: BorderRadius.circular(12)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('💡 Acceso administrador:',
                          style: GoogleFonts.poppins(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.verdeBosque)),
                      const SizedBox(height: 4),
                      Text('admin@reservaciones.hn / admin123',
                          style: GoogleFonts.poppins(
                              fontSize: 11, color: AppTheme.grisTexto)),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // ── IR A REGISTRO ─────────────────────────────────────────
                Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('¿No tienes cuenta? ',
                          style: GoogleFonts.poppins(
                              color: AppTheme.grisTexto, fontSize: 14)),
                      GestureDetector(
                        onTap: () => Navigator.push(context,
                            MaterialPageRoute(
                                builder: (_) => const RegisterScreen())),
                        child: Text('Regístrate',
                            style: GoogleFonts.poppins(
                                color: AppTheme.verdeBosque,
                                fontWeight: FontWeight.w600,
                                fontSize: 14)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ]),
      ),
    );
  }
}
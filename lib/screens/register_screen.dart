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
  final _emailCtrl  = TextEditingController();
  final _passCtrl   = TextEditingController();
  final _pass2Ctrl  = TextEditingController();
  bool _ob1 = true, _ob2 = true, _loading = false;
  String? _error;

  void _registrar() async {
    if (_nombreCtrl.text.isEmpty || _emailCtrl.text.isEmpty || _passCtrl.text.isEmpty) {
      setState(() => _error = 'Por favor completa todos los campos'); return;
    }
    if (_passCtrl.text != _pass2Ctrl.text) {
      setState(() => _error = 'Las contraseñas no coinciden'); return;
    }
    setState(() { _loading = true; _error = null; });
    await Future.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;
    context.read<AppProvider>().registro(_nombreCtrl.text, _emailCtrl.text, _passCtrl.text);
    Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const MainScreen()), (_) => false);
  }

  Widget _campo(String label, IconData icon, TextEditingController ctrl, String hint,
      {TextInputType tipo = TextInputType.text}) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w500, color: AppTheme.oscuro)),
      const SizedBox(height: 8),
      TextField(controller: ctrl, keyboardType: tipo,
          decoration: InputDecoration(hintText: hint, prefixIcon: Icon(icon, color: AppTheme.verdeBosque))),
    ]);
  }

  Widget _campoPass(String label, TextEditingController ctrl, bool ob, VoidCallback toggle) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w500, color: AppTheme.oscuro)),
      const SizedBox(height: 8),
      TextField(controller: ctrl, obscureText: ob,
        decoration: InputDecoration(
          hintText: '••••••••',
          prefixIcon: const Icon(Icons.lock_outline, color: AppTheme.verdeBosque),
          suffixIcon: IconButton(
            icon: Icon(ob ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: AppTheme.grisTexto),
            onPressed: toggle),
        )),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.fondoClaro,
      appBar: AppBar(title: Text('Crear Cuenta', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)), centerTitle: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Center(child: Column(children: [
            Container(width: 70, height: 70,
              decoration: BoxDecoration(color: AppTheme.verdeLigero, borderRadius: BorderRadius.circular(20)),
              child: const Icon(Icons.person_add, size: 40, color: AppTheme.verdeBosque)),
            const SizedBox(height: 12),
            Text('Únete a nosotros', style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w700, color: AppTheme.oscuro)),
            Text('Crea tu cuenta gratis', style: GoogleFonts.poppins(color: AppTheme.grisTexto, fontSize: 14)),
          ])),
          const SizedBox(height: 28),
          if (_error != null)
            Container(
              padding: const EdgeInsets.all(12), margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(color: Colors.red.shade50, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.red.shade200)),
              child: Row(children: [
                const Icon(Icons.error_outline, color: Colors.red, size: 18), const SizedBox(width: 8),
                Expanded(child: Text(_error!, style: GoogleFonts.poppins(color: Colors.red, fontSize: 13))),
              ]),
            ),
          _campo('Nombre completo', Icons.person_outline, _nombreCtrl, 'Carlos Mejía'),
          const SizedBox(height: 14),
          _campo('Correo electrónico', Icons.email_outlined, _emailCtrl, 'tucorreo@email.com', tipo: TextInputType.emailAddress),
          const SizedBox(height: 14),
          _campoPass('Contraseña', _passCtrl, _ob1, () => setState(() => _ob1 = !_ob1)),
          const SizedBox(height: 14),
          _campoPass('Confirmar contraseña', _pass2Ctrl, _ob2, () => setState(() => _ob2 = !_ob2)),
          const SizedBox(height: 28),
          SizedBox(width: double.infinity,
            child: ElevatedButton(
              onPressed: _loading ? null : _registrar,
              child: _loading
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : const Text('Crear Cuenta'),
            )),
        ]),
      ),
    );
  }
}

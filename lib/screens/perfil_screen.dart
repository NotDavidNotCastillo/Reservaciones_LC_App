import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../themes/app_theme.dart';
import '../providers/app_provider.dart';
import 'admin_screen.dart';
import 'login_screen.dart';
import 'datos_personales_screen.dart';
import 'metodos_pago_screen.dart';
import 'favoritos_screen.dart';
import 'idioma_screen.dart';
import 'ajustes_notificaciones_screen.dart';
import 'ayuda_soporte_screen.dart';
import 'terminos_screen.dart';

class PerfilScreen extends StatelessWidget {
  const PerfilScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final u = provider.usuarioActual;
    // final u = provider.usuarioActual!;

    if (u == null ){
      return const Text('Usuario no encontrado'); 
    }

    return Scaffold(
      backgroundColor: AppTheme.fondoClaro,
      appBar: AppBar(
        title: Text('Mi Perfil',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          if (u.esAdmin)
            IconButton(
              icon: const Icon(Icons.admin_panel_settings,
                  color: AppTheme.verdeBosque),
              onPressed: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const AdminScreen()))),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(children: [
          // Header
          Container(
            color: Colors.white,
            padding: const EdgeInsets.all(24),
            child: Column(children: [
              GestureDetector(
                onTap: () => Navigator.push(context,
                    MaterialPageRoute(
                        builder: (_) => const DatosPersonalesScreen())),
                child: Stack(children: [
                  CircleAvatar(
                    radius: 48,
                    backgroundColor: AppTheme.verdeBosque,
                    child: Text(
                      u.nombre.isNotEmpty
                          ? u.nombre[0].toUpperCase()
                          : 'U',
                      style: GoogleFonts.poppins(
                          fontSize: 38,
                          color: Colors.white,
                          fontWeight: FontWeight.w700),
                    ),
                  ),
                  Positioned(
                    bottom: 0, right: 0,
                    child: Container(
                      width: 28, height: 28,
                      decoration: BoxDecoration(
                          color: AppTheme.dorado,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2)),
                      child: const Icon(Icons.edit,
                          size: 14, color: Colors.white),
                    ),
                  ),
                ]),
              ),
              const SizedBox(height: 12),
              Text(u.nombre,
                  style: GoogleFonts.poppins(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.oscuro)),
              Text(u.email,
                  style: GoogleFonts.poppins(
                      color: AppTheme.grisTexto, fontSize: 13)),
              if (u.ciudad.isNotEmpty)
                Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  const Icon(Icons.location_on,
                      size: 14, color: AppTheme.grisTexto),
                  Text(u.ciudad,
                      style: GoogleFonts.poppins(
                          color: AppTheme.grisTexto, fontSize: 12)),
                ]),
              if (u.esAdmin)
                Container(
                  margin: const EdgeInsets.only(top: 8),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                      color: AppTheme.dorado.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(20)),
                  child: Text('Administrador',
                      style: GoogleFonts.poppins(
                          color: AppTheme.dorado,
                          fontWeight: FontWeight.w600,
                          fontSize: 12)),
                ),
              const SizedBox(height: 20),
              if (!u.esAdmin)
                Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _stat('${u.viajes}', 'Viajes'),
                      Container(width: 1, height: 40, color: AppTheme.grisClaro),
                      _stat('${u.resenas}', 'Resenas'),
                      Container(width: 1, height: 40, color: AppTheme.grisClaro),
                      _stat('${provider.favoritos.length}', 'Favoritos'),
                    ]),
            ]),
          ),
          const SizedBox(height: 12),

          // Opciones
          Container(
            color: Colors.white,
            child: Column(children: [
              if (!u.esAdmin) ...[
                _opcion(context, Icons.person_outline, 'Mis datos personales',
                    () => Navigator.push(context, MaterialPageRoute(
                        builder: (_) => const DatosPersonalesScreen()))),
                _div(),
                _opcion(context, Icons.credit_card_outlined, 'Metodos de pago',
                    () => Navigator.push(context, MaterialPageRoute(
                        builder: (_) => const MetodosPagoScreen()))),
                _div(),
                _opcion(context, Icons.favorite_border, 'Mis favoritos',
                    () => Navigator.push(context, MaterialPageRoute(
                        builder: (_) => const FavoritosScreen()))),
                _div(),
              ],
              _opcion(context, Icons.language, 'Idioma',
                  () => Navigator.push(context, MaterialPageRoute(
                      builder: (_) => const IdiomaScreen())),
                  trailing: Text(
                      provider.idiomaSeleccionado.toUpperCase(),
                      style: GoogleFonts.poppins(
                          color: AppTheme.verdeBosque,
                          fontWeight: FontWeight.w600))),
              _div(),
              _opcion(context, Icons.notifications_outlined, 'Notificaciones',
                  () => Navigator.push(context, MaterialPageRoute(
                      builder: (_) => const AjustesNotificacionesScreen()))),
              _div(),
              _opcion(context, Icons.help_outline, 'Ayuda y soporte',
                  () => Navigator.push(context, MaterialPageRoute(
                      builder: (_) => const AyudaSoporteScreen()))),
              _div(),
              _opcion(context, Icons.description_outlined,
                  'Terminos y condiciones',
                  () => Navigator.push(context, MaterialPageRoute(
                      builder: (_) => const TerminosScreen()))),
              _div(),
              if (u.esAdmin) ...[
                _opcion(context, Icons.admin_panel_settings,
                    'Panel de Administracion',
                    () => Navigator.push(context, MaterialPageRoute(
                        builder: (_) => const AdminScreen())),
                    color: AppTheme.azulMarino),
                _div(),
              ],
              ListTile(
                leading: const Icon(Icons.logout, color: AppTheme.rojo),
                title: Text('Cerrar sesion',
                    style: GoogleFonts.poppins(
                        color: AppTheme.rojo, fontSize: 14)),
                onTap: () async {
                  await provider.logout();
                  if (context.mounted) {
                    Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const LoginScreen()),
                        (_) => false);
                  }
                },
              ),
            ]),
          ),
          const SizedBox(height: 20),
        ]),
      ),
    );
  }

  Widget _stat(String val, String label) => Column(children: [
    Text(val,
        style: GoogleFonts.poppins(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: AppTheme.oscuro)),
    Text(label,
        style: GoogleFonts.poppins(
            color: AppTheme.grisTexto, fontSize: 12)),
  ]);

  Widget _div() => const Divider(height: 1, indent: 56);

  Widget _opcion(BuildContext ctx, IconData icon, String label,
      VoidCallback onTap,
      {Widget? trailing, Color? color}) {
    return ListTile(
      leading: Icon(icon, color: color ?? AppTheme.verdeBosque),
      title: Text(label,
          style: GoogleFonts.poppins(
              fontSize: 14, color: color ?? AppTheme.oscuro)),
      trailing: trailing ??
          const Icon(Icons.chevron_right, color: AppTheme.grisTexto),
      onTap: onTap,
    );
  }
}
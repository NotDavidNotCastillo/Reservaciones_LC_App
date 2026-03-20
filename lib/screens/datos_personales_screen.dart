import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:typed_data';
import '../themes/app_theme.dart';
import '../providers/app_provider.dart';

class DatosPersonalesScreen extends StatefulWidget {
  const DatosPersonalesScreen({super.key});
  @override
  State<DatosPersonalesScreen> createState() =>
      _DatosPersonalesScreenState();
}

class _DatosPersonalesScreenState
    extends State<DatosPersonalesScreen> {
  late TextEditingController _nombreCtrl;
  late TextEditingController _emailCtrl;
  late TextEditingController _telefonoCtrl;
  late TextEditingController _ciudadCtrl;
  bool _editando = false;
  Uint8List? _imagenBytes;

  @override
  void initState() {
    super.initState();
    final u = context.read<AppProvider>().usuarioActual!;
    _nombreCtrl   = TextEditingController(text: u.nombre);
    _emailCtrl    = TextEditingController(text: u.email);
    _telefonoCtrl = TextEditingController(text: u.telefono);
    _ciudadCtrl   = TextEditingController(text: u.ciudad);
  }

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _emailCtrl.dispose();
    _telefonoCtrl.dispose();
    _ciudadCtrl.dispose();
    super.dispose();
  }

  // Seleccionar imagen desde la computadora
  Future<void> _seleccionarImagen() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 512,
      maxHeight: 512,
    );
    if (picked != null) {
      final bytes = await picked.readAsBytes();
      setState(() => _imagenBytes = bytes);
    }
  }

  void _guardar() {
    context.read<AppProvider>().actualizarDatosUsuario(
      nombre: _nombreCtrl.text,
      telefono: _telefonoCtrl.text,
      ciudad: _ciudadCtrl.text,
    );
    setState(() => _editando = false);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('Datos actualizados correctamente',
          style: GoogleFonts.poppins()),
      backgroundColor: AppTheme.verdeBosque,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final usuario = context.watch<AppProvider>().usuarioActual!;

    return Scaffold(
      backgroundColor: AppTheme.fondoClaro,
      appBar: AppBar(
        title: Text('Mis Datos Personales',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          TextButton(
            onPressed: () => setState(() => _editando = !_editando),
            child: Text(
              _editando ? 'Cancelar' : 'Editar',
              style: GoogleFonts.poppins(
                  color: AppTheme.verdeBosque,
                  fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(children: [
          // Foto de perfil
          Center(
            child: Stack(children: [
              // Imagen seleccionada o inicial con letra
              CircleAvatar(
                radius: 55,
                backgroundColor: AppTheme.verdeBosque,
                backgroundImage: _imagenBytes != null
                    ? MemoryImage(_imagenBytes!)
                    : null,
                child: _imagenBytes == null
                    ? Text(
                        usuario.nombre.isNotEmpty
                            ? usuario.nombre[0].toUpperCase()
                            : 'U',
                        style: GoogleFonts.poppins(
                            fontSize: 42,
                            color: Colors.white,
                            fontWeight: FontWeight.w700),
                      )
                    : null,
              ),
              // Botón cámara
              Positioned(
                bottom: 0,
                right: 0,
                child: GestureDetector(
                  onTap: _seleccionarImagen,
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                        color: AppTheme.dorado,
                        shape: BoxShape.circle,
                        border:
                            Border.all(color: Colors.white, width: 2)),
                    child: const Icon(Icons.camera_alt,
                        size: 18, color: Colors.white),
                  ),
                ),
              ),
            ]),
          ),
          const SizedBox(height: 8),
          Text(
            'Toca la camara para cambiar foto',
            style: GoogleFonts.poppins(
                fontSize: 12, color: AppTheme.grisTexto),
          ),
          const SizedBox(height: 28),

          // Campos
          _campo('Nombre completo', _nombreCtrl,
              Icons.person_outline, _editando),
          const SizedBox(height: 16),
          _campo('Correo electronico', _emailCtrl,
              Icons.email_outlined, false,
              nota: 'El correo no se puede cambiar'),
          const SizedBox(height: 16),
          _campo('Telefono', _telefonoCtrl,
              Icons.phone_outlined, _editando,
              tipo: TextInputType.phone),
          const SizedBox(height: 16),
          _campo('Ciudad', _ciudadCtrl,
              Icons.location_city_outlined, _editando),
          const SizedBox(height: 32),

          if (_editando)
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _guardar,
                icon: const Icon(Icons.save),
                label: Text('Guardar cambios',
                    style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w600)),
              ),
            ),
        ]),
      ),
    );
  }

  Widget _campo(
    String label,
    TextEditingController ctrl,
    IconData icon,
    bool habilitado, {
    TextInputType tipo = TextInputType.text,
    String? nota,
  }) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label,
          style: GoogleFonts.poppins(
              fontSize: 12,
              color: AppTheme.grisTexto,
              fontWeight: FontWeight.w500)),
      const SizedBox(height: 6),
      TextField(
        controller: ctrl,
        enabled: habilitado,
        keyboardType: tipo,
        style: GoogleFonts.poppins(fontSize: 15),
        decoration: InputDecoration(
          prefixIcon: Icon(icon,
              color: habilitado
                  ? AppTheme.verdeBosque
                  : AppTheme.grisTexto),
          filled: true,
          fillColor:
              habilitado ? Colors.white : AppTheme.fondoClaro,
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12)),
          enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide:
                  const BorderSide(color: AppTheme.verdeBosque)),
          disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide:
                  const BorderSide(color: AppTheme.grisClaro)),
        ),
      ),
      if (nota != null)
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(nota,
              style: GoogleFonts.poppins(
                  fontSize: 11, color: AppTheme.grisTexto)),
        ),
    ]);
  }
}
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../themes/app_theme.dart';
import '../providers/app_provider.dart';

class _Mensaje {
  final String texto;
  final bool esUsuario;
  final bool esIA;
  final DateTime hora;

  _Mensaje({
    required this.texto,
    required this.esUsuario,
    this.esIA = false,
    required this.hora,
  });
}

class AyudaSoporteScreen extends StatefulWidget {
  const AyudaSoporteScreen({super.key});

  @override
  State<AyudaSoporteScreen> createState() => _AyudaSoporteScreenState();
}

class _AyudaSoporteScreenState extends State<AyudaSoporteScreen> {
  final _msgCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  final List<_Mensaje> _mensajes = [];
  bool _cargandoIA = false;
  bool _chatConAdmin = false;
  bool _esperandoAdmin = false;
  RealtimeChannel? _canal;
  String? _emailUsuario;

  @override
  void initState() {
    super.initState();
    final provider = context.read<AppProvider>();
    _emailUsuario = provider.usuarioActual?.email ?? 'anonimo';

    _mensajes.add(_Mensaje(
      texto: '¡Hola! 👋 Soy el asistente virtual de Reservaciones La Ceiba. '
          'Puedo ayudarte con:\n\n'
          '• Información sobre destinos\n'
          '• Estado de tus reservas\n'
          '• Métodos de pago\n'
          '• Cancelaciones y cambios\n\n'
          '¿En qué puedo ayudarte hoy?',
      esUsuario: false,
      esIA: true,
      hora: DateTime.now(),
    ));
  }

  @override
  void dispose() {
    _msgCtrl.dispose();
    _scrollCtrl.dispose();
    _canal?.unsubscribe();
    super.dispose();
  }

  void _suscribirRealtime() {
    _canal = Supabase.instance.client
        .channel('soporte_$_emailUsuario')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'chats',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'usuario_email',
            value: _emailUsuario!,
          ),
          callback: (payload) {
            final nuevo = payload.newRecord;
            final esUsuario = nuevo['es_usuario'] as bool? ?? true;

            // Solo mostrar mensajes del admin (es_usuario = false)
            if (!esUsuario) {
              if (mounted) {
                setState(() {
                  _mensajes.add(_Mensaje(
                    texto: nuevo['mensaje'] ?? '',
                    esUsuario: false,
                    esIA: false,
                    hora: DateTime.tryParse(
                            nuevo['hora']?.toString() ?? '') ??
                        DateTime.now(),
                  ));
                });
                _scrollAbajo();
              }
            }
          },
        )
        .subscribe();
  }

  String _respuestaIA(String pregunta) {
    final p = pregunta.toLowerCase();

    if (p.contains('reserva') &&
        (p.contains('cancel') || p.contains('anular'))) {
      return '📋 Para cancelar una reserva:\n\n'
          '1. Ve a la sección "Mis Reservas"\n'
          '2. Selecciona la reserva que deseas cancelar\n'
          '3. Presiona el botón "Cancelar"\n\n'
          '¿Necesitas más información?';
    }
    if (p.contains('pago') || p.contains('pagar') || p.contains('precio')) {
      return '💳 Aceptamos los siguientes métodos de pago:\n\n'
          '• Tarjeta de crédito/débito\n'
          '• Transferencia bancaria\n'
          '• Efectivo (solo en oficina)\n\n'
          '¿Tienes alguna duda específica sobre pagos?';
    }
    if (p.contains('destino') || p.contains('tour') || p.contains('paquete')) {
      return '🗺️ Tenemos destinos increíbles:\n\n'
          '• Cayos Cochinos\n'
          '• Pico Bonito\n'
          '• Roatán\n'
          '• Río Cangrejal\n'
          '• Copán Ruinas\n'
          '• Lago de Yojoa\n\n'
          '¿Te interesa alguno en particular?';
    }
    if (p.contains('fecha') || p.contains('disponib')) {
      return '📅 Para verificar disponibilidad:\n\n'
          '1. Selecciona el destino\n'
          '2. Presiona "Reservar Ahora"\n'
          '3. En el calendario verás las fechas disponibles\n\n'
          '¿Necesitas ayuda con alguna fecha específica?';
    }
    if (p.contains('comprobante') || p.contains('factura')) {
      return '📄 Para descargar tu comprobante:\n\n'
          '1. Ve a "Mis Reservas"\n'
          '2. Busca la reserva confirmada\n'
          '3. Presiona "Ver Comprobante"\n\n'
          '¿Tienes algún problema al descargarlo?';
    }
    if (p.contains('cuenta') || p.contains('perfil')) {
      return '👤 Para actualizar tus datos:\n\n'
          '1. Ve a "Perfil"\n'
          '2. Toca "Mis datos personales"\n'
          '3. Actualiza y guarda\n\n'
          '¿Tienes algún problema con tu cuenta?';
    }
    if (p.contains('hola') || p.contains('buenas')) {
      return '¡Hola! 😊 ¿En qué puedo ayudarte hoy?';
    }
    if (p.contains('gracias') || p.contains('listo')) {
      return '¡Con mucho gusto! 😊 ¡Que disfrutes tu viaje! 🌴';
    }
    if (p.contains('admin') || p.contains('humano') || p.contains('agente')) {
      return '🧑‍💼 Presiona el botón "Hablar con un agente" abajo para conectarte con soporte humano.';
    }
    return '🤔 Puedo ayudarte con:\n\n'
        '• "reservas" - ayuda con reservaciones\n'
        '• "pago" - métodos de pago\n'
        '• "destinos" - nuestros tours\n'
        '• "comprobante" - descargar recibo\n\n'
        '¿O prefieres hablar con un agente humano?';
  }

  Future<void> _enviarMensaje() async {
    final texto = _msgCtrl.text.trim();
    if (texto.isEmpty) return;

    setState(() {
      _mensajes.add(_Mensaje(
        texto: texto,
        esUsuario: true,
        hora: DateTime.now(),
      ));
      _msgCtrl.clear();
    });
    _scrollAbajo();

    if (_chatConAdmin) {
      // Guardar en Supabase para que admin lo vea
      try {
        await Supabase.instance.client.from('chats').insert({
          'usuario_email': _emailUsuario,
          'mensaje': texto,
          'es_usuario': true,
          'hora': DateTime.now().toIso8601String(),
        });
      } catch (_) {}
      return;
    }

    // Respuesta IA
    setState(() => _cargandoIA = true);
    _scrollAbajo();
    await Future.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;

    setState(() {
      _cargandoIA = false;
      _mensajes.add(_Mensaje(
        texto: _respuestaIA(texto),
        esUsuario: false,
        esIA: true,
        hora: DateTime.now(),
      ));
    });
    _scrollAbajo();
  }

  Future<void> _escalarAAdmin() async {
    setState(() {
      _esperandoAdmin = true;
      _mensajes.add(_Mensaje(
        texto: '🔄 Conectando con un agente de soporte...',
        esUsuario: false,
        esIA: true,
        hora: DateTime.now(),
      ));
    });
    _scrollAbajo();

    try {
      // Guardar historial en Supabase
      await Supabase.instance.client.from('chats').insert({
        'usuario_email': _emailUsuario,
        'mensaje': '--- Nueva sesión de soporte de $_emailUsuario ---',
        'es_usuario': false,
        'hora': DateTime.now().toIso8601String(),
      });

      for (final msg in _mensajes) {
        if (!msg.esIA) continue; // solo guardar mensajes relevantes
        await Supabase.instance.client.from('chats').insert({
          'usuario_email': _emailUsuario,
          'mensaje': msg.texto,
          'es_usuario': msg.esUsuario,
          'hora': msg.hora.toIso8601String(),
        });
      }
    } catch (_) {}

    // Activar realtime para recibir respuestas del admin
    _suscribirRealtime();

    await Future.delayed(const Duration(seconds: 1));
    if (!mounted) return;

    setState(() {
      _esperandoAdmin = false;
      _chatConAdmin = true;
      _mensajes.add(_Mensaje(
        texto: '✅ ¡Conectado! Un agente revisará tu caso pronto. '
            'Sigue escribiendo tus dudas.',
        esUsuario: false,
        esIA: false,
        hora: DateTime.now(),
      ));
    });
    _scrollAbajo();
  }

  void _scrollAbajo() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.fondoClaro,
      appBar: AppBar(
        title: Row(children: [
          Container(
            width: 36, height: 36,
            decoration: const BoxDecoration(
                color: AppTheme.verdeBosque, shape: BoxShape.circle),
            child: const Icon(Icons.support_agent,
                color: Colors.white, size: 20),
          ),
          const SizedBox(width: 10),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Soporte',
                style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w700, fontSize: 15)),
            Text(
              _chatConAdmin ? 'Agente en línea' : 'Asistente IA',
              style: GoogleFonts.poppins(
                  fontSize: 11,
                  color: _chatConAdmin
                      ? Colors.green
                      : AppTheme.grisTexto),
            ),
          ]),
        ]),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: Column(children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          color: _chatConAdmin ? AppTheme.verdeBosque : AppTheme.azulMarino,
          child: Text(
            _chatConAdmin
                ? '🧑‍💼 Chat con agente humano activo'
                : '🤖 Chat con asistente IA',
            style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w500),
            textAlign: TextAlign.center,
          ),
        ),
        Expanded(
          child: ListView.builder(
            controller: _scrollCtrl,
            padding: const EdgeInsets.all(16),
            itemCount: _mensajes.length + (_cargandoIA ? 1 : 0),
            itemBuilder: (_, i) {
              if (i == _mensajes.length && _cargandoIA) {
                return _BurbujaCargando();
              }
              return _BurbujaMensaje(mensaje: _mensajes[i]);
            },
          ),
        ),
        if (!_chatConAdmin)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color: Colors.white,
            child: SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppTheme.azulMarino),
                  foregroundColor: AppTheme.azulMarino,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30)),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                ),
                onPressed: _esperandoAdmin ? null : _escalarAAdmin,
                icon: _esperandoAdmin
                    ? const SizedBox(
                        width: 16, height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.person, size: 18),
                label: Text(
                  _esperandoAdmin
                      ? 'Conectando...'
                      : 'Hablar con un agente humano',
                  style: GoogleFonts.poppins(
                      fontSize: 13, fontWeight: FontWeight.w500),
                ),
              ),
            ),
          ),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 10,
                  offset: const Offset(0, -2))
            ],
          ),
          child: Row(children: [
            Expanded(
              child: TextField(
                controller: _msgCtrl,
                maxLines: null,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  hintText: 'Escribe tu mensaje...',
                  hintStyle:
                      GoogleFonts.poppins(color: AppTheme.grisTexto),
                  filled: true,
                  fillColor: AppTheme.fondoClaro,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 10),
                ),
                onSubmitted: (_) => _enviarMensaje(),
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: _enviarMensaje,
              child: Container(
                width: 44, height: 44,
                decoration: const BoxDecoration(
                    color: AppTheme.verdeBosque, shape: BoxShape.circle),
                child: const Icon(Icons.send, color: Colors.white, size: 20),
              ),
            ),
          ]),
        ),
      ]),
    );
  }
}

class _BurbujaMensaje extends StatelessWidget {
  final _Mensaje mensaje;
  const _BurbujaMensaje({required this.mensaje});

  @override
  Widget build(BuildContext context) {
    final esUsuario = mensaje.esUsuario;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment:
            esUsuario ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!esUsuario) ...[
            Container(
              width: 32, height: 32,
              decoration: BoxDecoration(
                color: mensaje.esIA
                    ? AppTheme.azulMarino
                    : AppTheme.verdeBosque,
                shape: BoxShape.circle,
              ),
              child: Icon(
                mensaje.esIA ? Icons.smart_toy : Icons.support_agent,
                color: Colors.white, size: 18,
              ),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: esUsuario ? AppTheme.verdeBosque : Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(16),
                  topRight: const Radius.circular(16),
                  bottomLeft: Radius.circular(esUsuario ? 16 : 4),
                  bottomRight: Radius.circular(esUsuario ? 4 : 16),
                ),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 6,
                      offset: const Offset(0, 2))
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(mensaje.texto,
                      style: GoogleFonts.poppins(
                          fontSize: 14,
                          color: esUsuario ? Colors.white : AppTheme.oscuro,
                          height: 1.4)),
                  const SizedBox(height: 4),
                  Text(
                    '${mensaje.hora.hour.toString().padLeft(2, '0')}:${mensaje.hora.minute.toString().padLeft(2, '0')}',
                    style: GoogleFonts.poppins(
                        fontSize: 10,
                        color: esUsuario
                            ? Colors.white70
                            : AppTheme.grisTexto),
                  ),
                ],
              ),
            ),
          ),
          if (esUsuario) const SizedBox(width: 8),
        ],
      ),
    );
  }
}

class _BurbujaCargando extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(children: [
        Container(
          width: 32, height: 32,
          decoration: const BoxDecoration(
              color: AppTheme.azulMarino, shape: BoxShape.circle),
          child: const Icon(Icons.smart_toy, color: Colors.white, size: 18),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06), blurRadius: 6)
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(3, (i) => _PuntoCargando(delay: i * 200)),
          ),
        ),
      ]),
    );
  }
}

class _PuntoCargando extends StatefulWidget {
  final int delay;
  const _PuntoCargando({required this.delay});
  @override
  State<_PuntoCargando> createState() => _PuntoCargandoState();
}

class _PuntoCargandoState extends State<_PuntoCargando>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600));
    _anim = Tween(begin: 0.0, end: -6.0).animate(
        CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
    Future.delayed(Duration(milliseconds: widget.delay), () {
      if (mounted) _ctrl.repeat(reverse: true);
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (_, __) => Transform.translate(
        offset: Offset(0, _anim.value),
        child: Container(
          width: 8, height: 8,
          margin: const EdgeInsets.symmetric(horizontal: 3),
          decoration: const BoxDecoration(
              color: AppTheme.verdeBosque, shape: BoxShape.circle),
        ),
      ),
    );
  }
}
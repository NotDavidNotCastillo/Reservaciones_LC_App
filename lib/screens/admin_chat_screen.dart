import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../themes/app_theme.dart';

class AdminChatScreen extends StatefulWidget {
  const AdminChatScreen({super.key});

  @override
  State<AdminChatScreen> createState() => _AdminChatScreenState();
}

class _AdminChatScreenState extends State<AdminChatScreen> {
  Map<String, List<Map<String, dynamic>>> _conversaciones = {};
  bool _cargando = true;
  RealtimeChannel? _canal;

  @override
  void initState() {
    super.initState();
    _cargarConversaciones();
    _suscribirNuevosMensajes();
  }

  @override
  void dispose() {
    _canal?.unsubscribe();
    super.dispose();
  }

  void _suscribirNuevosMensajes() {
    _canal = Supabase.instance.client
        .channel('admin_chats')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'chats',
          callback: (payload) {
            final nuevo = payload.newRecord;
            final email = nuevo['usuario_email'] as String;
            if (mounted) {
              setState(() {
                _conversaciones.putIfAbsent(email, () => []);
                _conversaciones[email]!.add(Map<String, dynamic>.from(nuevo));
              });
            }
          },
        )
        .subscribe();
  }

  Future<void> _cargarConversaciones() async {
    try {
      final res = await Supabase.instance.client
          .from('chats')
          .select()
          .order('created_at', ascending: true);

      final Map<String, List<Map<String, dynamic>>> agrupados = {};
      for (final msg in List<Map<String, dynamic>>.from(res)) {
        final email = msg['usuario_email'] as String;
        agrupados.putIfAbsent(email, () => []);
        agrupados[email]!.add(msg);
      }

      setState(() {
        _conversaciones = agrupados;
        _cargando = false;
      });
    } catch (e) {
      setState(() => _cargando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final lista = _conversaciones.entries.toList();

    return Scaffold(
      backgroundColor: AppTheme.fondoClaro,
      appBar: AppBar(
        title: Text('Chats de Soporte',
            style: GoogleFonts.poppins(
                fontWeight: FontWeight.w700, color: Colors.white)),
        backgroundColor: AppTheme.azulMarino,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              setState(() => _cargando = true);
              _cargarConversaciones();
            },
          ),
        ],
      ),
      body: _cargando
          ? const Center(child: CircularProgressIndicator())
          : lista.isEmpty
              ? Center(
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.chat_bubble_outline,
                        size: 64, color: AppTheme.grisClaro),
                    const SizedBox(height: 16),
                    Text('No hay conversaciones aún',
                        style:
                            GoogleFonts.poppins(color: AppTheme.grisTexto)),
                  ]),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: lista.length,
                  itemBuilder: (_, i) {
                    final email = lista[i].key;
                    final msgs = lista[i].value;
                    final ultimo = msgs.isNotEmpty
                        ? msgs.last['mensaje'] as String
                        : '';
                    final noLeidos = msgs
                        .where((m) => m['es_usuario'] == true)
                        .length;

                    return GestureDetector(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => _ChatDetalleScreen(
                            email: email,
                            mensajesIniciales: msgs,
                          ),
                        ),
                      ),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.05),
                              blurRadius: 8,
                            )
                          ],
                        ),
                        child: Row(children: [
                          CircleAvatar(
                            radius: 24,
                            backgroundColor: AppTheme.verdeBosque,
                            child: Text(
                              email.substring(0, 1).toUpperCase(),
                              style: GoogleFonts.poppins(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 18),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(email,
                                    style: GoogleFonts.poppins(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 13)),
                                const SizedBox(height: 4),
                                Text(ultimo,
                                    style: GoogleFonts.poppins(
                                        fontSize: 12,
                                        color: AppTheme.grisTexto),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          if (noLeidos > 0)
                            Container(
                              padding: const EdgeInsets.all(6),
                              decoration: const BoxDecoration(
                                  color: AppTheme.verdeBosque,
                                  shape: BoxShape.circle),
                              child: Text('$noLeidos',
                                  style: GoogleFonts.poppins(
                                      color: Colors.white,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700)),
                            )
                          else
                            const Icon(Icons.chevron_right,
                                color: AppTheme.grisTexto),
                        ]),
                      ),
                    );
                  },
                ),
    );
  }
}

class _ChatDetalleScreen extends StatefulWidget {
  final String email;
  final List<Map<String, dynamic>> mensajesIniciales;

  const _ChatDetalleScreen(
      {required this.email, required this.mensajesIniciales});

  @override
  State<_ChatDetalleScreen> createState() => _ChatDetalleScreenState();
}

class _ChatDetalleScreenState extends State<_ChatDetalleScreen> {
  final _msgCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  late List<Map<String, dynamic>> _mensajes;
  RealtimeChannel? _canal;

  @override
  void initState() {
    super.initState();
    _mensajes = List.from(widget.mensajesIniciales);
    _scrollAbajo();
    _suscribirRealtime();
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
        .channel('admin_chat_${widget.email}')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'chats',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'usuario_email',
            value: widget.email,
          ),
          callback: (payload) {
            final nuevo = payload.newRecord;
            final esUsuario = nuevo['es_usuario'] as bool? ?? true;
            // Solo mostrar mensajes del usuario (no los del admin mismo)
            if (esUsuario && mounted) {
              setState(() {
                _mensajes.add(Map<String, dynamic>.from(nuevo));
              });
              _scrollAbajo();
            }
          },
        )
        .subscribe();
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

  Future<void> _responder() async {
    final texto = _msgCtrl.text.trim();
    if (texto.isEmpty) return;

    _msgCtrl.clear();

    // Mostrar en UI de admin inmediatamente
    setState(() {
      _mensajes.add({
        'mensaje': texto,
        'es_usuario': false,
        'hora': DateTime.now().toIso8601String(),
      });
    });
    _scrollAbajo();

    // Guardar en Supabase para que usuario lo vea en tiempo real
    try {
      await Supabase.instance.client.from('chats').insert({
        'usuario_email': widget.email,
        'mensaje': texto,
        'es_usuario': false,
        'hora': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('Error: $e'),
              backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.fondoClaro,
      appBar: AppBar(
        title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Respondiendo a',
                  style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                      color: Colors.white)),
              Text(widget.email,
                  style: GoogleFonts.poppins(
                      fontSize: 11, color: Colors.white70)),
            ]),
        backgroundColor: AppTheme.azulMarino,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Column(children: [
        Expanded(
          child: ListView.builder(
            controller: _scrollCtrl,
            padding: const EdgeInsets.all(16),
            itemCount: _mensajes.length,
            itemBuilder: (_, i) {
              final msg = _mensajes[i];
              final esUsuario = msg['es_usuario'] as bool? ?? true;
              final texto = msg['mensaje'] as String? ?? '';
              final hora = msg['hora'] != null
                  ? DateTime.tryParse(msg['hora'].toString())
                  : null;

              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  mainAxisAlignment: esUsuario
                      ? MainAxisAlignment.start
                      : MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    if (esUsuario) ...[
                      CircleAvatar(
                        radius: 16,
                        backgroundColor: AppTheme.verdeBosque,
                        child: Text(
                          widget.email.substring(0, 1).toUpperCase(),
                          style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w700),
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: esUsuario
                              ? Colors.white
                              : AppTheme.azulMarino,
                          borderRadius: BorderRadius.only(
                            topLeft: const Radius.circular(16),
                            topRight: const Radius.circular(16),
                            bottomLeft:
                                Radius.circular(esUsuario ? 4 : 16),
                            bottomRight:
                                Radius.circular(esUsuario ? 16 : 4),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color:
                                  Colors.black.withValues(alpha: 0.06),
                              blurRadius: 6,
                            )
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(texto,
                                style: GoogleFonts.poppins(
                                    fontSize: 14,
                                    color: esUsuario
                                        ? AppTheme.oscuro
                                        : Colors.white,
                                    height: 1.4)),
                            const SizedBox(height: 4),
                            Text(
                              hora != null
                                  ? '${hora.hour.toString().padLeft(2, '0')}:${hora.minute.toString().padLeft(2, '0')}'
                                  : '',
                              style: GoogleFonts.poppins(
                                  fontSize: 10,
                                  color: esUsuario
                                      ? AppTheme.grisTexto
                                      : Colors.white70),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (!esUsuario) ...[
                      const SizedBox(width: 8),
                      CircleAvatar(
                        radius: 16,
                        backgroundColor: AppTheme.azulMarino,
                        child: const Icon(Icons.support_agent,
                            color: Colors.white, size: 16),
                      ),
                    ],
                  ],
                ),
              );
            },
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
                offset: const Offset(0, -2),
              )
            ],
          ),
          child: Row(children: [
            Expanded(
              child: TextField(
                controller: _msgCtrl,
                maxLines: null,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  hintText: 'Responder al usuario...',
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
                onSubmitted: (_) => _responder(),
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: _responder,
              child: Container(
                width: 44, height: 44,
                decoration: const BoxDecoration(
                    color: AppTheme.azulMarino, shape: BoxShape.circle),
                child: const Icon(Icons.send, color: Colors.white, size: 20),
              ),
            ),
          ]),
        ),
      ]),
    );
  }
}
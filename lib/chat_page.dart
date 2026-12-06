import 'package:flutter/material.dart';

import 'agente.dart';

class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final _mensajes = <MensajeChat>[];
  final _controlador = TextEditingController();
  final _scroll = ScrollController();
  late final Agente _agente;
  bool _ocupado = false;

  @override
  void initState() {
    super.initState();
    _agente = Agente(alEvento: _agregar);
  }

  @override
  void dispose() {
    _controlador.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _agregar(MensajeChat m) {
    if (!mounted) return;
    setState(() => _mensajes.add(m));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _enviar() async {
    final texto = _controlador.text.trim();
    if (texto.isEmpty || _ocupado) return;
    _controlador.clear();
    _agregar(MensajeChat(TipoMensaje.usuario, texto));
    setState(() => _ocupado = true);
    try {
      final respuesta = await _agente.enviar(texto);
      _agregar(MensajeChat(TipoMensaje.agente, respuesta));
    } finally {
      if (mounted) setState(() => _ocupado = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Calculadora de cuentas')),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scroll,
              padding: const EdgeInsets.all(12),
              itemCount: _mensajes.length,
              itemBuilder: (_, i) => _Burbuja(_mensajes[i]),
            ),
          ),
          if (_ocupado) const LinearProgressIndicator(),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controlador,
                      onSubmitted: (_) => _enviar(),
                      decoration: const InputDecoration(
                        hintText: 'Ej.: divide 85 entre 4 con 10% de propina',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    onPressed: _ocupado ? null : _enviar,
                    icon: const Icon(Icons.send),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Burbuja extends StatelessWidget {
  const _Burbuja(this.m);
  final MensajeChat m;

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    final (color, etiqueta, alinear) = switch (m.tipo) {
      TipoMensaje.usuario =>
        (esquema.primaryContainer, 'Tú', Alignment.centerRight),
      TipoMensaje.agente =>
        (esquema.surfaceContainerHighest, 'Agente', Alignment.centerLeft),
      TipoMensaje.llamadaHerramienta =>
        (Colors.amber.shade100, '🔧 Llamada a herramienta', Alignment.centerLeft),
      TipoMensaje.resultadoHerramienta =>
        (Colors.green.shade100, '✅ Resultado', Alignment.centerLeft),
      TipoMensaje.error =>
        (Colors.red.shade100, '⚠️ Error / observación', Alignment.centerLeft),
    };

    return Align(
      alignment: alinear,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.all(10),
        constraints: const BoxConstraints(maxWidth: 520),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(etiqueta,
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
            const SizedBox(height: 2),
            SelectableText(m.texto),
          ],
        ),
      ),
    );
  }
}

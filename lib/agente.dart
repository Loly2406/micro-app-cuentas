import 'dart:convert';

import 'package:firebase_ai/firebase_ai.dart';

import 'cuentas_tool.dart';

const instruccionesSistema = '''
Eres un asistente para dividir cuentas de restaurante. Respondes siempre en español, de forma breve y amable.
- No saludes en cada respuesta: saluda solo si el usuario te saluda.
- Escribe en texto plano: no uses asteriscos, negritas ni formato Markdown.
- Si el usuario pide dividir o repartir una cuenta, usa la herramienta dividir_cuenta.
- Si falta el total, el número de personas o el porcentaje de propina, pregunta el dato que falta; no lo inventes.
- No valides ni corrijas los valores tú mismo: llama a la herramienta con los valores tal como los dio el usuario; la herramienta valida.
- Nunca hagas los cálculos tú mismo: usa siempre el resultado de la herramienta.
- Para saludos y preguntas generales responde directamente, sin usar herramientas.
- Cuando recibas el resultado de la herramienta, redacta la respuesta usando SOLO ese resultado.
- Si la herramienta devuelve un error, explícaselo al usuario y pídele el dato corregido.
''';

enum TipoMensaje { usuario, agente, llamadaHerramienta, resultadoHerramienta, error }

class MensajeChat {
  MensajeChat(this.tipo, this.texto);
  final TipoMensaje tipo;
  final String texto;
}

class Agente {
  Agente({required this.alEvento});

  /// Límite de pasos del bucle (evita ciclos infinitos y costo sin control).
  static const maxIteraciones = 5;

  final void Function(MensajeChat) alEvento;

  /// Herramientas que existen en la app. Cualquier otro nombre es inexistente.
  final Map<String, Map<String, Object?> Function(Map<String, Object?>)>
      _herramientas = {
    'dividir_cuenta': ejecutarDividirCuenta,
  };

  // La credencial de Gemini vive en Firebase AI Logic, no en este código.
  late final GenerativeModel _modelo = FirebaseAI.googleAI().generativeModel(
    model: 'gemini-3.5-flash-lite',
    systemInstruction: Content.system(instruccionesSistema),
    tools: [
      Tool.functionDeclarations([dividirCuentaDeclaracion]),
    ],
  );

  final List<Content> _historial = [];

  /// c) BUCLE AGÉNTICO con máximo de iteraciones.
  Future<String> enviar(String texto) async {
    _historial.add(Content.text(texto));

    for (var i = 0; i < maxIteraciones; i++) {
      final GenerateContentResponse respuesta;
      try {
        respuesta = await _modelo.generateContent(_historial);
      } catch (e) {
        return 'No pude comunicarme con el modelo: $e';
      }

      final llamadas = respuesta.functionCalls.toList();

      // Sin llamadas: es la respuesta final.
      if (llamadas.isEmpty) {
        return respuesta.text ?? 'No obtuve respuesta del modelo.';
      }

      // El turno del modelo (con sus llamadas) debe quedar en el historial.
      if (respuesta.candidates.isNotEmpty) {
        _historial.add(respuesta.candidates.first.content);
      }

      final resultados = <FunctionResponse>[];
      for (final llamada in llamadas) {
        final observacion = _ejecutar(llamada);
        resultados.add(FunctionResponse(llamada.name, observacion));
      }

      // El resultado vuelve al modelo con Content.functionResponses.
      _historial.add(Content.functionResponses(resultados));
    }

    return 'Alcancé el límite de $maxIteraciones pasos sin terminar. '
        'Intenta reformular tu pedido.';
  }

  /// Ejecuta UNA llamada. Todo error se convierte en observación para el modelo.
  ///
  /// No hay confirmación humana: dividir_cuenta solo CALCULA. No guarda,
  /// borra ni envía nada, así que no tiene efectos que haya que aprobar.
  Map<String, Object?> _ejecutar(FunctionCall llamada) {
    alEvento(MensajeChat(
      TipoMensaje.llamadaHerramienta,
      '${llamada.name}(${jsonEncode(llamada.args)})',
    ));

    Map<String, Object?> observacion;
    final herramienta = _herramientas[llamada.name];

    if (herramienta == null) {
      observacion = {'error': 'La herramienta "${llamada.name}" no existe.'};
    } else {
      try {
        observacion = {'resultado': herramienta(llamada.args)};
      } on ErrorHerramienta catch (e) {
        observacion = {'error': e.mensaje};
      } catch (e) {
        observacion = {'error': 'Error inesperado en la herramienta: $e'};
      }
    }

    alEvento(MensajeChat(
      observacion.containsKey('error')
          ? TipoMensaje.error
          : TipoMensaje.resultadoHerramienta,
      jsonEncode(observacion),
    ));
    return observacion;
  }
}

import 'package:firebase_ai/firebase_ai.dart';

/// a) DECLARACIÓN DE LA HERRAMIENTA (lo que ve el modelo).
/// - Nombre con forma verbo_objeto.
/// - La descripción dice CUÁNDO usarla y cuándo NO: el modelo la lee para decidir.
/// - Parámetros con tipo (number, integer).
final dividirCuentaDeclaracion = FunctionDeclaration(
  'dividir_cuenta',
  'Calcula cuánto debe pagar cada persona al dividir una cuenta, incluyendo '
      'la propina. Úsala solo cuando el usuario pida dividir o repartir una '
      'cuenta y ya haya indicado el total, el número de personas y el '
      'porcentaje de propina. No la uses para saludos ni preguntas generales. '
      'Si falta alguno de los tres datos, pregúntaselo antes de llamarla.',
  parameters: {
    'total': Schema.number(
      description: 'Total de la cuenta en dólares, sin propina. Mayor que cero.',
    ),
    'personas': Schema.integer(
      description: 'Cantidad de personas que dividen la cuenta. Al menos 1.',
    ),
    'porcentaje_propina': Schema.number(
      description: 'Porcentaje de propina entre 0 y 100 (por ejemplo, 10).',
    ),
  },
);

class ErrorHerramienta implements Exception {
  ErrorHerramienta(this.mensaje);
  final String mensaje;

  @override
  String toString() => mensaje;
}

/// b) VALIDACIÓN: el modelo puede enviar argumentos incorrectos o absurdos,
/// por eso la app los valida ANTES de calcular.
Map<String, Object?> ejecutarDividirCuenta(Map<String, Object?> args) {
  final total = args['total'];
  if (total is! num) {
    throw ErrorHerramienta('total debe ser un número.');
  }
  if (!total.isFinite || total <= 0) {
    throw ErrorHerramienta('total debe ser mayor que cero (recibido: $total).');
  }
  if (total > 1000000) {
    throw ErrorHerramienta('total demasiado grande (máximo 1,000,000).');
  }

  final personas = args['personas'];
  if (personas is! num || personas != personas.truncate()) {
    throw ErrorHerramienta('personas debe ser un número entero.');
  }
  if (personas < 1) {
    throw ErrorHerramienta(
      'personas debe ser al menos 1 (recibido: ${personas.toInt()}).',
    );
  }
  if (personas > 100) {
    throw ErrorHerramienta('personas no puede ser mayor que 100.');
  }

  final propinaPct = args['porcentaje_propina'];
  if (propinaPct is! num) {
    throw ErrorHerramienta('porcentaje_propina debe ser un número.');
  }
  if (!propinaPct.isFinite || propinaPct < 0 || propinaPct > 100) {
    throw ErrorHerramienta(
      'porcentaje_propina debe estar entre 0 y 100 (recibido: $propinaPct).',
    );
  }

  // EJECUCIÓN: la hace la APP, no el modelo.
  final propina = total * propinaPct / 100;
  final totalConPropina = total + propina;
  final porPersona = totalConPropina / personas;

  return {
    'total': _redondear(total.toDouble()),
    'personas': personas.toInt(),
    'porcentaje_propina': propinaPct,
    'propina': _redondear(propina),
    'total_con_propina': _redondear(totalConPropina),
    'por_persona': _redondear(porPersona),
  };
}

double _redondear(double valor) => (valor * 100).round() / 100;

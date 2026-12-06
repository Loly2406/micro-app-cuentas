# Calculadora de cuentas con agente de IA

Micro app en Flutter con una sola pantalla de chat. Un asistente basado en Gemini
(Firebase AI Logic, paquete `firebase_ai`) decide cuándo ejecutar la herramienta
`dividir_cuenta` de la app y usa su resultado para responder.

## Descripción
- El usuario escribe en lenguaje natural ("divide 85 entre 4 con 10% de propina").
- El agente decide si necesita la herramienta; si no (saludo, pregunta general), responde directo.
- Si falta un dato (total, personas o propina), el agente lo pregunta.
- Si un valor es inválido (por ejemplo, 0 personas), la app lo rechaza y el agente explica el error.
- El chat muestra la trazabilidad: llamada (nombre y argumentos) → resultado → respuesta final.
- La herramienta **solo calcula**: no guarda, borra ni envía datos, por eso no requiere confirmación humana.

## Instrucciones del sistema
```
PEGA AQUÍ el texto exacto de `instruccionesSistema` de lib/agente.dart
```

## Declaración de la herramienta
- Nombre: `dividir_cuenta`
- Descripción: indica cuándo usarla (dividir una cuenta con total, personas y propina ya indicados) y cuándo no (saludos, preguntas generales, datos faltantes).
- Parámetros:
  - `total` (number, mayor que 0)
  - `personas` (integer, de 1 a 100)
  - `porcentaje_propina` (number, de 0 a 100)
- Código: `lib/cuentas_tool.dart` (`dividirCuentaDeclaracion` y `ejecutarDividirCuenta`).

## Seguridad
- No hay claves de Gemini en el código ni en archivos de entorno: la credencial vive en Firebase AI Logic.
- Los archivos de configuración de Firebase generados por FlutterFire están en `.gitignore`.
- La herramienta la ejecuta el código de la app (no el modelo), que valida los argumentos antes de calcular.

## Cómo ejecutar
1. Instalar Flutter y crear un proyecto en la consola de Firebase.
2. Activar **Firebase AI Logic** con el proveedor *Gemini Developer API*.
3. En la raíz del proyecto: `dart pub global activate flutterfire_cli` y luego `flutterfire configure` (genera `lib/firebase_options.dart`, que no se sube al repositorio).
4. `flutter pub get`
5. `flutter run`

## Declaración de uso de IA
> Completa esta sección con tu propia experiencia. Debe ser honesta.

- **Qué generó o sugirió la IA:** (ej.: estructura inicial del bucle agéntico, la interfaz del chat, borrador del README)
- **Qué acepté tal cual:** ...
- **Qué corregí y por qué:** (ej.: validación de argumentos, límite de iteraciones, manejo de herramienta inexistente...)
- **Qué descarté:** ...

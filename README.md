# Calculadora de cuentas con agente de IA

Micro app en Flutter con una sola pantalla de chat. Un asistente basado en Gemini (Firebase AI Logic, paquete `firebase_ai`) decide cuándo ejecutar la herramienta `dividir_cuenta` de la app y usa su resultado para responder.

## Descripción
- El usuario escribe en lenguaje natural ("divide 85 entre 4 con 10% de propina").
- El agente decide si necesita la herramienta; si no (saludo, pregunta general), responde directo.
- Si falta un dato (total, personas o propina), el agente lo pregunta.
- Si un valor es inválido (por ejemplo, 0 personas), la app lo rechaza y el agente explica el error.
- El chat muestra la trazabilidad: llamada (nombre y argumentos), resultado y respuesta final.
- La herramienta solo calcula: no guarda, borra ni envía datos, por eso no requiere confirmación humana.

## Modelo
Gemini `gemini-3.5-flash-lite`, mediante Firebase AI Logic.

## Instrucciones del sistema
```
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
```

## Declaración de la herramienta
- Nombre: `dividir_cuenta`
- Descripción: indica cuándo usarla (dividir una cuenta con total, personas y propina ya indicados) y cuándo no (saludos, preguntas generales, datos faltantes).
- Parámetros: `total` (number, mayor que 0), `personas` (integer, de 1 a 100), `porcentaje_propina` (number, de 0 a 100).
- Código: `lib/cuentas_tool.dart` (`dividirCuentaDeclaracion` y `ejecutarDividirCuenta`).

## Seguridad
- No hay claves de Gemini en el código ni en archivos de entorno: la credencial vive en Firebase AI Logic.
- Los archivos de configuración de Firebase generados por FlutterFire están en `.gitignore`.
- La herramienta la ejecuta el código de la app (no el modelo), que valida los argumentos antes de calcular.
- El bucle del agente tiene un máximo de 5 iteraciones; los errores y las herramientas inexistentes se devuelven al modelo como observación.

## Cómo ejecutar
1. Instalar Flutter y crear un proyecto en la consola de Firebase.
2. Activar Firebase AI Logic con el proveedor Gemini Developer API.
3. `flutter pub get`
4. `dart pub global activate flutterfire_cli` y `flutterfire configure --platforms=web` (genera `lib/firebase_options.dart`, que no se sube al repositorio).
5. Registrar un token de depuración de App Check en la consola de Firebase para desarrollo local.
6. `flutter run -d web-server --web-port 8080`

## Declaración de uso de IA
- **Qué generó o sugirió la IA:** la declaración de la herramienta.
- **Qué acepté tal cual:** la declaración de la herramienta.
- **Qué corregí y por qué:** el error de compilación de la variable `final` en el `try/catch`; los nombres de los parámetros de App Check, que cambiaron en la versión del paquete que instalé; las instrucciones del sistema (sin Markdown, sin saludar siempre y sin que el modelo valide los datos, para que la validación la haga la app); el modelo, por la cuota diaria gratuita; y el `.gitignore`, para no subir archivos de configuración.
- **Qué descarté:** poner una clave de Gemini en el código o en archivos de entorno.

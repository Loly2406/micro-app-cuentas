import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

// Archivo generado por `flutterfire configure` (NO se sube al repositorio).
import 'firebase_options.dart';
import 'chat_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // App Check (obligatorio en Firebase AI Logic). Proveedor de DEPURACIÓN solo
  // para desarrollo local: el token de depuración nunca se sube al repositorio.
  await FirebaseAppCheck.instance.activate(
    androidProvider: AndroidProvider.debug,
    appleProvider: AppleProvider.debug,
  );
  runApp(const MicroAppCuentas());
}

class MicroAppCuentas extends StatelessWidget {
  const MicroAppCuentas({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Calculadora de cuentas con agente',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.teal, useMaterial3: true),
      home: const ChatPage(),
    );
  }
}

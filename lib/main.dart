import 'package:chefly_app/auth_gate.dart';
import 'package:chefly_app/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  print("--- APP START ---");
  print("MAIN: Inicializando Firebase...");
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    print("MAIN: ¡Firebase inicializado EXITOSAMENTE!");
  } catch (e) {
    print("MAIN: *** ERROR FATAL AL INICIALIZAR FIREBASE: $e ***");
  }
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    print("MAIN: Construyendo MyApp (MaterialApp)");
    return MaterialApp(
      title: 'Chefly',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const AuthGate(),
    );
  }
}
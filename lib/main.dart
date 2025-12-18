import 'package:chefly_app/auth_gate.dart';
import 'package:chefly_app/providers/filter_provider.dart';
import 'package:chefly_app/services/auth_service.dart';
import 'package:chefly_app/theme/app_theme.dart';
import 'package:chefly_app/theme/theme_provider.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_auth/firebase_auth.dart'; // Necesario para verificar el usuario actual
import 'package:provider/provider.dart';
import 'firebase_options.dart';
import 'package:chefly_app/screens/video_splash_screen.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('es_MX', null);
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await FirebaseAppCheck.instance.activate(
    androidProvider: AndroidProvider.playIntegrity,
  );

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => FilterProvider()),
         // Asegúrate de incluir este si lo usas
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return MaterialApp(
          navigatorKey: navigatorKey,
          title: 'Chefly',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: themeProvider.themeMode,
          // --- AQUÍ ESTÁ LA LÓGICA INTELIGENTE ---
          // Si hay un usuario actual (currentUser != null), saltamos el video y vamos al AuthGate.
          // Si no hay usuario, mostramos el VideoSplashScreen.
          home: FirebaseAuth.instance.currentUser != null
              ? const AuthGate()
              : const VideoSplashScreen(),
        );
      },
    );
  }
}
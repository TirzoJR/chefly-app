import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:chefly_app/screens/auth/login_screen.dart';
import 'package:chefly_app/screens/HomeScreen.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    print("AUTH_GATE: Construyendo AuthGate.");
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        print("AUTH_GATE: StreamBuilder recibió un evento. Estado de conexión: ${snapshot.connectionState}");

        if (snapshot.connectionState == ConnectionState.waiting) {
          print("AUTH_GATE: Esperando el primer estado de Firebase...");
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }

        if (snapshot.hasData) {
          print("AUTH_GATE: Snapshot tiene datos (Usuario logueado: ${snapshot.data?.uid}). Mostrando HomeScreen.");
          return const HomeScreen();
        } else {
          print("AUTH_GATE: Snapshot NO tiene datos (Usuario no logueado). Mostrando LoginScreen.");
          return const LoginScreen();
        }
      },
    );
  }
}
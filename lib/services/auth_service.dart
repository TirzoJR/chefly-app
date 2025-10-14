import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:chefly_app/models/user_model.dart';
import 'package:chefly_app/widgets/role_selection_dialog.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  // --- REGISTRO CON CORREO Y CONTRASEÑA ---
  Future<UserCredential?> registerWithEmailAndPassword(
      String email, String password, String name, String role) async {
    try {
      // 1. Crea el usuario en Firebase Authentication
      UserCredential userCredential =
      await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      User? user = userCredential.user;

      // 2. Si se crea bien, crea su documento en Firestore
      if (user != null) {
        final newUser = UserModel(
          uid: user.uid,
          email: user.email ?? '',
          displayName: name, // Usamos el nombre del formulario
          photoURL: '', // Sin foto al registrarse con correo
          role: role,
        );
        // Guarda el perfil del usuario en la base de datos
        await _firestore
            .collection('users')
            .doc(user.uid)
            .set(newUser.toMap());
      }
      return userCredential;
    } catch (e) {
      print("Error en el registro: $e");
      // Si hay un error, devuelve null para que la UI sepa que falló
      return null;
    }
  }

  // --- INICIO DE SESIÓN CON CORREO Y CONTRASEÑA ---
  Future<UserCredential?> signInWithEmailAndPassword(
      String email, String password) async {
    try {
      return await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } catch (e) {
      print("Error al iniciar sesión: $e");
      return null;
    }
  }

  // --- INICIO DE SESIÓN CON GOOGLE ---
  Future<void> signInWithGoogle(BuildContext context) async {
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) return;

      final GoogleSignInAuthentication googleAuth =
      await googleUser.authentication;
      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );
      final UserCredential userCredential =
      await _auth.signInWithCredential(credential);
      final User? user = userCredential.user;

      if (user != null) {
        // Revisa si el usuario ya tiene un perfil en nuestra base de datos
        final DocumentSnapshot userDoc =
        await _firestore.collection('users').doc(user.uid).get();

        // Si no existe, es un usuario nuevo, así que le preguntamos su rol
        if (!userDoc.exists) {
          final String? role = await showDialog<String>(
            context: context,
            barrierDismissible: false,
            builder: (BuildContext context) => const RoleSelectionDialog(),
          );
          if (role != null) {
            final newUser = UserModel(
              uid: user.uid,
              email: user.email ?? '',
              displayName: user.displayName ?? '',
              photoURL: user.photoURL ?? '',
              role: role,
            );
            await _firestore
                .collection('users')
                .doc(user.uid)
                .set(newUser.toMap());
          }
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al iniciar sesión: ${e.toString()}')),
        );
      }
    }
  }

  // --- CERRAR SESIÓN ---
  Future<void> signOut() async {
    await _googleSignIn.signOut();
    await _auth.signOut();
  }
}
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:chefly_app/models/user_model.dart';
import 'package:chefly_app/widgets/role_selection_dialog.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';

// Clave global para acceder al contexto del navegador de la app de forma segura.
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  // Lista privada de correos de administradores.
  final List<String> _adminEmails = [
    'tirzoadmi@gmail.com',
    'jane@example.com', // Reemplaza con los correos reales
    'mari@example.com',
    'nara@example.com',
  ];

  /// Determina el rol inicial de un usuario basado en su correo electrónico.
  String _getInitialRole(String email) {
    if (_adminEmails.contains(email.toLowerCase())) {
      return 'admin';
    }
    return 'consumer'; // Por defecto, todos son consumidores.
  }

  /// Registra un nuevo usuario con correo y contraseña.
  Future<UserCredential> registerWithEmailAndPassword(
      String email, String password, String name) async {
    try {
      UserCredential userCredential = await _auth
          .createUserWithEmailAndPassword(email: email, password: password);
      User? user = userCredential.user;
      if (user != null) {
        final newUser = UserModel(
          uid: user.uid,
          email: user.email ?? '',
          displayName: name,
          photoURL: '',
          role: _getInitialRole(user.email!),
        );
        await _firestore.collection('users').doc(user.uid).set(newUser.toMap());
      }
      return userCredential;
    } on FirebaseAuthException catch (e) {
      throw e;
    } catch (e) {
      throw Exception('Ocurrió un error desconocido durante el registro.');
    }
  }

  /// Inicia sesión con Google.
  Future<void> signInWithGoogle() async {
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
        final DocumentSnapshot userDoc =
        await _firestore.collection('users').doc(user.uid).get();
        if (!userDoc.exists) {
          final String? role = await showDialog<String>(
            context: navigatorKey.currentContext!,
            barrierDismissible: false,
            builder: (BuildContext context) => const RoleSelectionDialog(),
          );
          if (role != null) {
            // Se comprueba si el correo de Google es de un admin, ignorando la selección del diálogo
            final finalRole = _getInitialRole(user.email!);
            final newUser = UserModel(
              uid: user.uid,
              email: user.email ?? '',
              displayName: user.displayName ?? '',
              photoURL: user.photoURL ?? '',
              role: finalRole,
            );
            await _firestore.collection('users').doc(user.uid).set(newUser.toMap());
          }
        }
      }
    } catch (e) {
      if (navigatorKey.currentContext != null) {
        ScaffoldMessenger.of(navigatorKey.currentContext!).showSnackBar(
          SnackBar(content: Text('Error al iniciar sesión: ${e.toString()}')),
        );
      }
    }
  }

  /// Inicia sesión con correo y contraseña.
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

  /// Envía un correo para restablecer la contraseña.
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      throw e;
    }
  }

  /// Cierra la sesión del usuario.
  Future<void> signOut() async {
    await _googleSignIn.signOut();
    await _auth.signOut();
  }

  /// Obtiene un stream con el perfil del usuario actual desde Firestore.
  Stream<UserModel?> get currentUserProfile {
    return _auth.authStateChanges().asyncMap((user) {
      if (user != null) {
        return _firestore
            .collection('users')
            .doc(user.uid)
            .get()
            .then((doc) {
          if (doc.exists) {
            return UserModel.fromFirestore(doc);
          }
          return null;
        });
      }
      return null;
    });
  }
}
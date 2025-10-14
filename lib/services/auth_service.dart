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
    print("--- Verificando Rol para: $email ---");
    final lowerCaseEmail = email.toLowerCase();
    if (_adminEmails.contains(lowerCaseEmail)) {
      print("--- Coincidencia encontrada. Asignando ROL: admin ---");
      return 'admin';
    }
    print("--- No hay coincidencia. Asignando ROL: consumer ---");
    return 'consumer';
  }

  /// Registra un nuevo usuario con correo y contraseña.
  Future<UserCredential> registerWithEmailAndPassword(
      String email, String password, String name) async {
    try {
      print("AUTH_SERVICE: Iniciando registro en Firebase Auth...");
      UserCredential userCredential = await _auth
          .createUserWithEmailAndPassword(email: email, password: password);
      User? user = userCredential.user;
      print("AUTH_SERVICE: Usuario creado en Auth con UID: ${user?.uid}");

      if (user != null) {
        final role = _getInitialRole(user.email!);
        final newUser = UserModel(
          uid: user.uid,
          email: user.email ?? '',
          displayName: name,
          photoURL: '',
          role: role,
        );
        print("AUTH_SERVICE: Creando documento en Firestore con ROL: $role");
        await _firestore.collection('users').doc(user.uid).set(newUser.toMap());
        print("AUTH_SERVICE: Documento en Firestore CREADO.");
      }
      return userCredential;
    } on FirebaseAuthException catch (e) {
      print("AUTH_SERVICE: *** ERROR de FirebaseAuth: ${e.code} ***");
      throw e;
    } catch (e) {
      print("AUTH_SERVICE: *** ERROR desconocido: $e ***");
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
          // Usamos el contexto del navigatorKey para mostrar el diálogo de forma segura.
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
              role: finalRole, // Se asigna el rol correcto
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
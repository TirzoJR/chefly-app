import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:chefly_app/models/recipe_model.dart';
import 'package:chefly_app/models/user_model.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  // ... (El resto de las variables no cambia)
  final FirebaseStorage _storage = FirebaseStorage.instance;

  // --- GESTIÓN DE RECETAS (Sin Cambios) ---
  Stream<List<RecipeModel>> getRecipes() { /* ... */ return _db.collection('recipes').orderBy('updatedAt', descending: true).snapshots().map((snapshot) => snapshot.docs.map((doc) => RecipeModel.fromFirestore(doc)).toList()); }
  Future<void> addRecipe(RecipeModel recipe, XFile imageFile) async { /* ... */ }
  Future<void> updateRecipe(RecipeModel recipe, XFile? newImageFile) async { /* ... */ }
  Future<void> deleteRecipe(String recipeId) { /* ... */ return _db.collection('recipes').doc(recipeId).delete(); }


  // --- GESTIÓN DE ROLES (ACTUALIZADO) ---

  /// Guarda una solicitud detallada para ser colaborador.
  Future<void> requestCollaboratorRole(String uid, String knowledge, String reason, String experience) {
    return _db.collection('users').doc(uid).update({
      'roleRequest': {
        'status': 'pending',
        'knowledge': knowledge,
        'reason': reason,
        'experience': experience,
        'requestedAt': FieldValue.serverTimestamp(),
      },
    });
  }

  /// Obtiene un stream con todos los usuarios que tienen una solicitud pendiente.
  Stream<List<UserModel>> getPendingCollaboratorRequests() {
    return _db
        .collection('users')
        .where('roleRequest.status', isEqualTo: 'pending')
        .snapshots()
        .map((snapshot) =>
        snapshot.docs.map((doc) => UserModel.fromFirestore(doc)).toList());
  }

  /// Cambia el rol de un usuario a 'collaborator' y elimina la solicitud.
  Future<void> approveCollaborator(String uid) {
    return _db.collection('users').doc(uid).update({
      'role': 'collaborator',
      'roleRequest': FieldValue.delete(), // Elimina el campo de solicitud
    });
  }

  /// Rechaza la solicitud de un usuario, eliminando el campo de solicitud.
  Future<void> rejectCollaborator(String uid) {
    return _db.collection('users').doc(uid).update({
      'roleRequest': FieldValue.delete(), // Elimina el campo de solicitud
    });
  }
}
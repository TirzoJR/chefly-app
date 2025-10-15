import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:chefly_app/models/recipe_model.dart';
import 'package:chefly_app/models/user_model.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  // --- GESTIÓN DE RECETAS ---

  Stream<List<RecipeModel>> getRecipes() {
    return _db
        .collection('recipes')
        .orderBy('updatedAt', descending: true)
        .snapshots()
        .map((snapshot) =>
        snapshot.docs.map((doc) => RecipeModel.fromFirestore(doc)).toList());
  }

  Future<String> _uploadImage(XFile imageFile, String recipeId) async {
    try {
      final ref = _storage.ref().child('recipe_images/$recipeId.jpg');
      await ref.putFile(File(imageFile.path));
      return await ref.getDownloadURL();
    } catch (e) {
      print("Error al subir imagen: $e");
      return '';
    }
  }

  Future<void> addRecipe(RecipeModel recipe, XFile imageFile) async {
    DocumentReference docRef = _db.collection('recipes').doc();
    String imageUrl = await _uploadImage(imageFile, docRef.id);

    final finalRecipe = RecipeModel(
      id: docRef.id,
      title: recipe.title,
      description: recipe.description,
      imageUrl: imageUrl,
      category: recipe.category,
      difficulty: recipe.difficulty,
      prepTime: recipe.prepTime,
      servings: recipe.servings,
      ingredients: recipe.ingredients,
      steps: recipe.steps,
      authorId: recipe.authorId,
      authorName: recipe.authorName,
    );

    return docRef.set(finalRecipe.toMap());
  }

  Future<void> updateRecipe(RecipeModel recipe, XFile? newImageFile) async {
    String imageUrl = recipe.imageUrl;
    if (newImageFile != null) {
      imageUrl = await _uploadImage(newImageFile, recipe.id);
    }

    final updatedRecipe = RecipeModel(
      id: recipe.id,
      title: recipe.title,
      description: recipe.description,
      imageUrl: imageUrl,
      category: recipe.category,
      difficulty: recipe.difficulty,
      prepTime: recipe.prepTime,
      servings: recipe.servings,
      ingredients: recipe.ingredients,
      steps: recipe.steps,
      authorId: recipe.authorId,
      authorName: recipe.authorName,
      createdAt: recipe.createdAt,
    );

    return _db.collection('recipes').doc(recipe.id).update(updatedRecipe.toMap());
  }

  Future<void> deleteRecipe(String recipeId) {
    return _db.collection('recipes').doc(recipeId).delete();
  }

  // --- GESTIÓN DE ROLES DE USUARIO ---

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

  Stream<List<UserModel>> getPendingCollaboratorRequests() {
    return _db
        .collection('users')
        .where('roleRequest.status', isEqualTo: 'pending')
        .snapshots()
        .map((snapshot) =>
        snapshot.docs.map((doc) => UserModel.fromFirestore(doc)).toList());
  }

  Future<void> approveCollaborator(String uid) {
    return _db.collection('users').doc(uid).update({
      'role': 'collaborator',
      'roleRequest': FieldValue.delete(),
    });
  }

  Future<void> rejectCollaborator(String uid) {
    return _db.collection('users').doc(uid).update({
      'roleRequest': FieldValue.delete(),
    });
  }


  /// Obtiene un stream de recetas publicadas por un autor específico.
  Stream<List<RecipeModel>> getRecipesByAuthor(String authorId) {
    return _db
        .collection('recipes')
        .where('authorId', isEqualTo: authorId)
        .snapshots()
        .map((snapshot) =>
        snapshot.docs.map((doc) => RecipeModel.fromFirestore(doc)).toList());
  }

  /// Obtiene una lista de recetas a partir de una lista de IDs.
  Future<List<RecipeModel>> getRecipesByIds(List<String> ids) async {
    if (ids.isEmpty) return [];
    final querySnapshot = await _db
        .collection('recipes')
        .where(FieldPath.documentId, whereIn: ids)
        .get();
    return querySnapshot.docs.map((doc) => RecipeModel.fromFirestore(doc)).toList();
  }


  // --- CALIFICACIONES Y COMENTARIOS ---



  Future<void> addComment(String recipeId, String commentText, double rating) {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) return Future.value();

    return _db.collection('recipes').doc(recipeId).collection('comments').add({
      'text': commentText,
      'authorName': currentUser.displayName ?? 'Anónimo',
      'authorId': currentUser.uid,
      'rating': rating, // Guardamos la calificación del comentario
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  /// Actualiza la calificación de una receta usando una transacción segura.
  Future<void> updateRating(String recipeId, double newRating) {
    final recipeRef = _db.collection('recipes').doc(recipeId);

    return _db.runTransaction((transaction) async {
      final snapshot = await transaction.get(recipeRef);
      if (!snapshot.exists) throw Exception("La receta no existe!");

      final currentAvg = (snapshot.data()!['avgRating'] ?? 0.0).toDouble();
      final currentCount = snapshot.data()!['ratingCount'] ?? 0;
      final newAvg = ((currentAvg * currentCount) + newRating) / (currentCount + 1);

      transaction.update(recipeRef, {
        'avgRating': newAvg,
        'ratingCount': currentCount + 1,
      });
    });
  }
}
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:chefly_app/models/recipe_model.dart';

class FirestoreService {
  // Referencia a la colección de recetas en Firestore
  final CollectionReference _recipesCollection =
  FirebaseFirestore.instance.collection('recipes');

  // Obtiene un stream de todas las recetas para que la UI se actualice en tiempo real
  Stream<List<RecipeModel>> getRecipes() {
    return _recipesCollection
        .orderBy('createdAt', descending: true) // Ordena por fecha de creación
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return RecipeModel.fromFirestore(doc);
      }).toList();
    });
  }

  // Añade una nueva receta a la base de datos
  Future<void> addRecipe(RecipeModel recipe) {
    return _recipesCollection.add(recipe.toMap());
  }

// (Funciones para el futuro)
// Future<void> updateRecipe(RecipeModel recipe) {
//   return _recipesCollection.doc(recipe.id).update(recipe.toMap());
// }
//
// Future<void> deleteRecipe(String recipeId) {
//   return _recipesCollection.doc(recipeId).delete();
// }
}
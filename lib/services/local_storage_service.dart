import 'dart:convert';
import 'package:chefly_app/models/recipe_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocalStorageService {
  static const _favoritesKey = 'favorite_recipes';
  static const _offlineKey = 'offline_recipes';

  // --- GESTIÓN DE FAVORITOS ---

  Future<List<String>> getFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_favoritesKey) ?? [];
  }

  Future<void> addFavorite(String recipeId) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> favorites = await getFavorites();
    if (!favorites.contains(recipeId)) {
      favorites.add(recipeId);
      await prefs.setStringList(_favoritesKey, favorites);
    }
  }

  Future<void> removeFavorite(String recipeId) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> favorites = await getFavorites();
    favorites.remove(recipeId);
    await prefs.setStringList(_favoritesKey, favorites);
  }

  // --- GESTIÓN DE RECETAS OFFLINE ---

  Future<void> saveRecipeForOffline(RecipeModel recipe) async {
    final prefs = await SharedPreferences.getInstance();
    // Guardamos la receta como un string en formato JSON
    String recipeJson = jsonEncode(recipe.toMapWithDates()); // Necesitamos un método especial en el modelo
    await prefs.setString('${_offlineKey}_${recipe.id}', recipeJson);
  }

  Future<List<RecipeModel>> getOfflineRecipes() async {
    final prefs = await SharedPreferences.getInstance();
    final keys = prefs.getKeys();
    List<RecipeModel> offlineRecipes = [];
    for (String key in keys) {
      if (key.startsWith('${_offlineKey}_')) {
        String? recipeJson = prefs.getString(key);
        if (recipeJson != null) {
          // Convertimos el string JSON de vuelta a un objeto RecipeModel
          offlineRecipes.add(RecipeModel.fromMap(jsonDecode(recipeJson)));
        }
      }
    }
    return offlineRecipes;
  }
}
import 'dart:convert';
import 'package:chefly_app/models/recipe_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocalStorageService {
  static const _favoritesKey = 'favorite_recipes';
  static const _offlineKey = 'offline_recipes';
  static const _shoppingListKey = 'shopping_list';

  // --- GESTIÓN DE FAVORITOS ---

  /// Obtiene la lista de IDs de las recetas marcadas como favoritas.
  Future<List<String>> getFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_favoritesKey) ?? [];
  }

  /// Añade el ID de una receta a la lista de favoritos.
  Future<void> addFavorite(String recipeId) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> favorites = await getFavorites();
    if (!favorites.contains(recipeId)) {
      favorites.add(recipeId);
      await prefs.setStringList(_favoritesKey, favorites);
    }
  }

  /// Elimina el ID de una receta de la lista de favoritos.
  Future<void> removeFavorite(String recipeId) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> favorites = await getFavorites();
    favorites.remove(recipeId);
    await prefs.setStringList(_favoritesKey, favorites);
  }

  // --- GESTIÓN DE RECETAS OFFLINE ---

  /// Guarda una receta completa en el almacenamiento local para verla sin conexión.
  Future<void> saveRecipeForOffline(RecipeModel recipe) async {
    final prefs = await SharedPreferences.getInstance();
    // Guardamos la receta como un string en formato JSON.
    // Usamos el método toMapWithDates() que creamos en el modelo.
    String recipeJson = jsonEncode(recipe.toMapWithDates());
    await prefs.setString('${_offlineKey}_${recipe.id}', recipeJson);
  }

  /// Obtiene una lista de todas las recetas guardadas para ver sin conexión.
  Future<List<RecipeModel>> getOfflineRecipes() async {
    final prefs = await SharedPreferences.getInstance();
    final keys = prefs.getKeys();
    List<RecipeModel> offlineRecipes = [];
    for (String key in keys) {
      if (key.startsWith('${_offlineKey}_')) {
        String? recipeJson = prefs.getString(key);
        if (recipeJson != null) {
          // Convertimos el string JSON de vuelta a un objeto RecipeModel.
          offlineRecipes.add(RecipeModel.fromMap(jsonDecode(recipeJson)));
        }
      }
    }
    return offlineRecipes;
  }

  // --- GESTIÓN DE LA LISTA DE COMPRAS ---

  Future<List<String>> getShoppingList() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_shoppingListKey) ?? [];
  }

  Future<void> addToShoppingList(List<String> ingredients) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> currentList = await getShoppingList();
    // Añadimos solo los ingredientes que no estén ya en la lista
    for (var ingredient in ingredients) {
      if (!currentList.contains(ingredient)) {
        currentList.add(ingredient);
      }
    }
    await prefs.setStringList(_shoppingListKey, currentList);
  }

  Future<void> removeFromShoppingList(String ingredient) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> currentList = await getShoppingList();
    currentList.remove(ingredient);
    await prefs.setStringList(_shoppingListKey, currentList);
  }

  Future<void> clearShoppingList() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_shoppingListKey);
  }
}
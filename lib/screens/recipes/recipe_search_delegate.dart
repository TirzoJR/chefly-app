import 'package:chefly_app/models/recipe_model.dart';
import 'package:chefly_app/models/user_model.dart';
import 'package:chefly_app/widgets/recipe_card.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class RecipeSearchDelegate extends SearchDelegate {
  final UserModel currentUser;

  RecipeSearchDelegate({
    required this.currentUser,
    String hintText = "Buscar por título o ingrediente...",
  }) : super(searchFieldLabel: hintText);

  @override
  List<Widget>? buildActions(BuildContext context) {
    // Acción para limpiar el texto de búsqueda
    return [
      if (query.isNotEmpty)
        IconButton(icon: const Icon(Icons.clear), onPressed: () => query = '')
    ];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    // Botón para regresar a la pantalla anterior
    return IconButton(
        icon: const Icon(Icons.arrow_back),
        onPressed: () => close(context, null));
  }

  @override
  Widget buildResults(BuildContext context) {
    if (query.trim().isEmpty) {
      return const Center(child: Text('Escribe algo para buscar.'));
    }

    // Usamos un StreamBuilder para obtener todas las recetas
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('recipes').snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

        // Filtramos los resultados en el lado del cliente (en el teléfono)
        final results = snapshot.data!.docs
            .map((doc) => RecipeModel.fromFirestore(doc))
            .where((recipe) {
          final queryLower = query.toLowerCase();
          // Revisa si el título contiene el texto de búsqueda
          final titleMatch = recipe.title.toLowerCase().contains(queryLower);
          // Revisa si alguno de los ingredientes contiene el texto de búsqueda
          final ingredientMatch = recipe.ingredients.any((ing) => ing.toLowerCase().contains(queryLower));
          return titleMatch || ingredientMatch;
        }).toList();

        if (results.isEmpty) {
          return Center(child: Text('No se encontraron recetas para "$query"'));
        }

        return ListView.builder(
          itemCount: results.length,
          itemBuilder: (context, index) {
            return RecipeCard(recipe: results[index], currentUser: currentUser);
          },
        );
      },
    );
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    // Mientras el usuario escribe, le mostramos los resultados en tiempo real
    return buildResults(context);
  }
}
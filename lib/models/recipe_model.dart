import 'package:cloud_firestore/cloud_firestore.dart';

class RecipeModel {
  final String id;
  final String title;
  final String description;
  final String imageUrl;
  final String category;
  final String difficulty;
  final int prepTime; // en minutos
  final int servings;
  final List<String> ingredients;
  final List<String> steps;
  final String authorId;
  final String authorName;

  RecipeModel({
    required this.id,
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.category,
    required this.difficulty,
    required this.prepTime,
    required this.servings,
    required this.ingredients,
    required this.steps,
    required this.authorId,
    required this.authorName,
  });

  // Convierte un objeto RecipeModel a un formato que Firestore entiende (Map)
  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'imageUrl': imageUrl,
      'category': category,
      'difficulty': difficulty,
      'prepTime': prepTime,
      'servings': servings,
      'ingredients': ingredients,
      'steps': steps,
      'authorId': authorId,
      'authorName': authorName,
      'createdAt': FieldValue.serverTimestamp(), // Añade fecha de creación
    };
  }

  // Crea un objeto RecipeModel desde un documento de Firestore (Map)
  factory RecipeModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return RecipeModel(
      id: doc.id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      imageUrl: data['imageUrl'] ?? '',
      category: data['category'] ?? '',
      difficulty: data['difficulty'] ?? '',
      prepTime: data['prepTime'] ?? 0,
      servings: data['servings'] ?? 0,
      ingredients: List<String>.from(data['ingredients'] ?? []),
      steps: List<String>.from(data['steps'] ?? []),
      authorId: data['authorId'] ?? '',
      authorName: data['authorName'] ?? 'Anónimo',
    );
  }
}
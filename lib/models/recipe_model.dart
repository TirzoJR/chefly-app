import 'package:cloud_firestore/cloud_firestore.dart';

class RecipeModel {
  final String id;
  final String title;
  final String description;
  final String imageUrl;
  final String category;
  final String difficulty;
  final int prepTime;
  final int servings;
  final List<String> ingredients;
  final List<String> steps;
  final String authorId;
  final String authorName;
  final double avgRating; // <-- NUEVO: Calificación promedio
  final int ratingCount; // <-- NUEVO: Cantidad de votos
  final Timestamp? createdAt;
  final Timestamp? updatedAt;


  RecipeModel({
    required this.id,
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.category,
    required this.difficulty,
    required this.prepTime,
    this.avgRating = 0.0,
    this.ratingCount = 0,
    required this.servings,
    required this.ingredients,
    required this.steps,
    required this.authorId,
    required this.authorName,
    this.createdAt,
    this.updatedAt,
  });

  /// Método para convertir a un mapa que se guardará en Firestore.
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
      'createdAt': createdAt ?? FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  /// Método para convertir a un mapa que se guardará en el almacenamiento local (offline).
  Map<String, dynamic> toMapWithDates() {
    return {
      'id': id,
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
      'createdAt': createdAt?.millisecondsSinceEpoch,
      'updatedAt': updatedAt?.millisecondsSinceEpoch,
    };
  }

  /// Fábrica para crear un objeto desde un documento de Firestore.
  factory RecipeModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return RecipeModel(
      id: doc.id,
      avgRating: (data['avgRating'] ?? 0.0).toDouble(),
      ratingCount: data['ratingCount'] ?? 0,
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
      createdAt: data['createdAt'],
      updatedAt: data['updatedAt'],
    );
  }

  /// Fábrica para crear un objeto desde un mapa del almacenamiento local (offline).
  factory RecipeModel.fromMap(Map<String, dynamic> map) {
    return RecipeModel(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      imageUrl: map['imageUrl'] ?? '',
      category: map['category'] ?? '',
      difficulty: map['difficulty'] ?? '',
      prepTime: map['prepTime'] ?? 0,
      servings: map['servings'] ?? 0,
      ingredients: List<String>.from(map['ingredients'] ?? []),
      steps: List<String>.from(map['steps'] ?? []),
      authorId: map['authorId'] ?? '',
      authorName: map['authorName'] ?? 'Anónimo',
      createdAt: map['createdAt'] != null
          ? Timestamp.fromMillisecondsSinceEpoch(map['createdAt'])
          : null,
      updatedAt: map['updatedAt'] != null
          ? Timestamp.fromMillisecondsSinceEpoch(map['updatedAt'])
          : null,
    );
  }
}
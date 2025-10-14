import 'package:chefly_app/models/recipe_model.dart';
import 'package:chefly_app/theme/app_theme.dart';
import 'package:flutter/material.dart';

class RecipeCard extends StatelessWidget {
  final RecipeModel recipe;

  const RecipeCard({super.key, required this.recipe});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      elevation: 4,
      shadowColor: Colors.black.withOpacity(0.1),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Imagen (placeholder por ahora)
          Container(
            height: 180,
            decoration: BoxDecoration(
              color: AppColors.gray300,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
              image: recipe.imageUrl.isNotEmpty
                  ? DecorationImage(
                image: NetworkImage(recipe.imageUrl),
                fit: BoxFit.cover,
              )
                  : null,
            ),
            child: recipe.imageUrl.isEmpty
                ? const Center(child: Icon(Icons.camera_alt, color: AppColors.gray500, size: 50))
                : null,
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  recipe.title,
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  recipe.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: AppColors.gray500),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildInfoChip(Icons.timer_outlined, '${recipe.prepTime} min'),
                    _buildInfoChip(Icons.people_outline, '${recipe.servings} porciones'),
                    _buildDifficultyChip(recipe.difficulty),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Widget auxiliar para los chips de información
  Widget _buildInfoChip(IconData icon, String label) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.gray500),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(color: AppColors.gray500)),
      ],
    );
  }

  // Widget auxiliar para el chip de dificultad con color
  Widget _buildDifficultyChip(String difficulty) {
    Color backgroundColor;
    Color textColor;
    switch (difficulty) {
      case 'Fácil':
        backgroundColor = const Color(0xFFDCFCE7); // green-100
        textColor = const Color(0xFF166534); // green-800
        break;
      case 'Media':
        backgroundColor = const Color(0xFFFEF9C3); // yellow-100
        textColor = const Color(0xFF854D0E); // yellow-800
        break;
      case 'Difícil':
        backgroundColor = const Color(0xFFFEE2E2); // red-100
        textColor = const Color(0xFF991B1B); // red-800
        break;
      default:
        backgroundColor = AppColors.gray300;
        textColor = AppColors.foregroundLight;
    }

    return Chip(
      label: Text(difficulty, style: TextStyle(color: textColor, fontWeight: FontWeight.bold)),
      backgroundColor: backgroundColor,
      padding: const EdgeInsets.symmetric(horizontal: 8),
    );
  }
}
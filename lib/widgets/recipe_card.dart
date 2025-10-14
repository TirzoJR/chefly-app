import 'package:chefly_app/models/recipe_model.dart';
import 'package:chefly_app/models/user_model.dart';
import 'package:chefly_app/screens/recipes/edit_recipe_screen.dart';
import 'package:chefly_app/screens/recipes/recipe_detail_screen.dart';
import 'package:chefly_app/services/firestore_service.dart';
import 'package:chefly_app/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class RecipeCard extends StatelessWidget {
  final RecipeModel recipe;
  final UserModel currentUser;

  const RecipeCard({super.key, required this.recipe, required this.currentUser});

  @override
  Widget build(BuildContext context) {
    final firestoreService = FirestoreService();
    // Formateador de fecha para mostrarla de forma amigable
    final DateFormat formatter = DateFormat('d \'de\' MMMM \'de\' yyyy', 'es_MX');
    final String displayDate = recipe.updatedAt != null
        ? formatter.format(recipe.updatedAt!.toDate())
        : (recipe.createdAt != null
        ? formatter.format(recipe.createdAt!.toDate())
        : 'Fecha no disponible');

    // Determina si el usuario actual puede modificar (editar/borrar) esta receta
    final bool canModify = currentUser.role == 'admin' || currentUser.uid == recipe.authorId;

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => RecipeDetailScreen(recipe: recipe),
          ),
        );
      },
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        elevation: 3,
        shadowColor: Colors.black.withOpacity(0.1),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Hero(
              tag: recipe.id,
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
                child: Container(
                  height: 180,
                  width: double.infinity,
                  color: AppColors.gray300,
                  child: Image.network(
                    recipe.imageUrl,
                    fit: BoxFit.cover,
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return const Center(child: CircularProgressIndicator());
                    },
                    errorBuilder: (context, error, stackTrace) {
                      return const Icon(Icons.camera_alt_outlined,
                          color: AppColors.gray500, size: 50);
                    },
                  ),
                ),
              ),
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
                    'Por ${recipe.authorName} - $displayDate',
                    style: const TextStyle(color: AppColors.gray500, fontStyle: FontStyle.italic, fontSize: 12),
                  ),
                  const SizedBox(height: 12),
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
                      _buildInfoChip(
                          Icons.people_outline, '${recipe.servings} porciones'),
                      _buildDifficultyChip(recipe.difficulty),
                    ],
                  ),
                  if (canModify)
                    const Divider(height: 24, thickness: 0.5),
                  if (canModify)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton.icon(
                          icon: const Icon(Icons.edit_outlined, size: 20),
                          label: const Text('Editar'),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => EditRecipeScreen(recipe: recipe),
                              ),
                            );
                          },
                        ),
                        const SizedBox(width: 8),
                        TextButton.icon(
                          icon: const Icon(Icons.delete_forever, color: AppColors.destructive, size: 20),
                          label: const Text('Eliminar', style: TextStyle(color: AppColors.destructive)),
                          onPressed: () {
                            showDialog(
                              context: context,
                              builder: (ctx) => AlertDialog(
                                title: const Text('Confirmar Eliminación'),
                                content: Text('¿Seguro que quieres eliminar "${recipe.title}"? Esta acción no se puede deshacer.'),
                                actions: [
                                  TextButton(child: const Text('Cancelar'), onPressed: () => Navigator.of(ctx).pop()),
                                  TextButton(
                                    child: const Text('Eliminar', style: TextStyle(color: AppColors.destructive)),
                                    onPressed: () {
                                      firestoreService.deleteRecipe(recipe.id);
                                      Navigator.of(ctx).pop();
                                    },
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String label) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.gray500),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(color: AppColors.gray500)),
      ],
    );
  }

  Widget _buildDifficultyChip(String difficulty) {
    Color backgroundColor;
    Color textColor;
    switch (difficulty.toLowerCase()) {
      case 'fácil':
        backgroundColor = const Color(0xFFDCFCE7); // green-100
        textColor = const Color(0xFF166534); // green-800
        break;
      case 'media':
        backgroundColor = const Color(0xFFFEF9C3); // yellow-100
        textColor = const Color(0xFF854D0E); // yellow-800
        break;
      case 'difícil':
        backgroundColor = const Color(0xFFFEE2E2); // red-100
        textColor = const Color(0xFF991B1B); // red-800
        break;
      default:
        backgroundColor = AppColors.gray300;
        textColor = AppColors.foregroundLight;
    }

    return Chip(
      label: Text(difficulty,
          style: TextStyle(
              color: textColor, fontWeight: FontWeight.bold, fontSize: 12)),
      backgroundColor: backgroundColor,
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 0),
      visualDensity: VisualDensity.compact,
      labelPadding: const EdgeInsets.symmetric(horizontal: 4.0),
    );
  }
}
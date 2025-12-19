import 'package:chefly_app/models/recipe_model.dart';
import 'package:chefly_app/models/user_model.dart';
import 'package:chefly_app/screens/recipes/add_recipe_screen.dart';
import 'package:chefly_app/screens/recipes/recipe_detail_screen.dart';
import 'package:chefly_app/services/firestore_service.dart';
import 'package:chefly_app/services/local_storage_service.dart';
import 'package:chefly_app/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class RecipeCard extends StatefulWidget {
  final RecipeModel recipe;
  final UserModel currentUser;

  const RecipeCard({
    super.key,
    required this.recipe,
    required this.currentUser,
  });

  @override
  State<RecipeCard> createState() => _RecipeCardState();
}

class _RecipeCardState extends State<RecipeCard> {
  final LocalStorageService _localStorageService = LocalStorageService();
  bool _isFavorite = false;

  @override
  void initState() {
    super.initState();
    _checkIfFavorite();
  }

  @override
  void didUpdateWidget(covariant RecipeCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.recipe.id != widget.recipe.id) {
      _checkIfFavorite();
    }
  }

  void _checkIfFavorite() async {
    final favorites = await _localStorageService.getFavorites();
    if (mounted) {
      setState(() {
        _isFavorite = favorites.contains(widget.recipe.id);
      });
    }
  }

  void _toggleFavorite() async {
    setState(() {
      _isFavorite = !_isFavorite;
    });
    if (_isFavorite) {
      await _localStorageService.addFavorite(widget.recipe.id);
    } else {
      await _localStorageService.removeFavorite(widget.recipe.id);
    }
  }

  @override
  Widget build(BuildContext context) {

    final DateFormat formatter = DateFormat('d MMM yyyy', 'es_MX');

    final bool canModify = widget.currentUser.role == 'admin' ||
        widget.currentUser.uid == widget.recipe.authorId;

    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 0),
      child: InkWell(
        borderRadius: BorderRadius.circular(12.0),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => RecipeDetailScreen(recipe: widget.recipe),
            ),
          ).then((_) => _checkIfFavorite());
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // IMAGEN Y FAVORITO
            Stack(
              children: [
                Hero(
                  tag: widget.recipe.id,
                  child: ClipRRect(
                    borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(12.0)),
                    child: Image.network(
                      widget.recipe.imageUrl,
                      height: 200,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        height: 200,
                        color: AppColors.gray300,
                        child: const Icon(Icons.camera_alt_outlined,
                            color: AppColors.gray500, size: 50),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 12,
                  right: 12,
                  child: GestureDetector(
                    onTap: _toggleFavorite,
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.5),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        _isFavorite ? Icons.favorite : Icons.favorite_border,
                        color: _isFavorite ? Colors.pinkAccent : Colors.white,
                        size: 24,
                      ),
                    ),
                  ),
                ),
              ],
            ),

            // CONTENIDO DE TEXTO
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Título
                  Text(
                    widget.recipe.title,
                    style: Theme.of(context)
                        .textTheme
                        .headlineSmall
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),


                  Row(
                    children: [

                      Expanded(
                        child: Text(
                          'Por ${widget.recipe.authorName}',
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(color: AppColors.gray500),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(Icons.star_rounded,
                          color: Colors.amber, size: 18),
                      const SizedBox(width: 4),
                      Text(
                        '${widget.recipe.avgRating.toStringAsFixed(1)} (${widget.recipe.ratingCount})',
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(color: AppColors.gray500),
                      ),
                    ],
                  ),

                  const Divider(height: 24),


                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _buildInfoIcon(context, Icons.timer_outlined,
                            '${widget.recipe.prepTime} min'),
                        const SizedBox(width: 16),
                        _buildInfoIcon(context, Icons.people_outline,
                            '${widget.recipe.servings} porc.'),


                        const SizedBox(width: 16),

                        _buildDifficultyChip(widget.recipe.difficulty),
                        const SizedBox(width: 8),
                        Chip(
                          label: Text(widget.recipe.category),
                          visualDensity: VisualDensity.compact,
                        ),
                      ],
                    ),
                  ),

                  if (canModify) _buildAdminActions(context),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoIcon(BuildContext context, IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.gray500),
        const SizedBox(width: 4),
        Text(text, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }

  Widget _buildDifficultyChip(String difficulty) {
    Color backgroundColor;
    Color textColor;
    switch (difficulty.toLowerCase()) {
      case 'fácil':
        backgroundColor = const Color(0xFFDCFCE7);
        textColor = const Color(0xFF166534);
        break;
      case 'media':
        backgroundColor = const Color(0xFFFEF9C3);
        textColor = const Color(0xFF854D0E);
        break;
      case 'difícil':
        backgroundColor = const Color(0xFFFEE2E2);
        textColor = const Color(0xFF991B1B);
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
      padding: const EdgeInsets.symmetric(horizontal: 4),
      visualDensity: VisualDensity.compact,
    );
  }

  Widget _buildAdminActions(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          TextButton.icon(
            icon: const Icon(Icons.edit, size: 20),
            label: const Text('Editar'),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => AddRecipeScreen(recipe: widget.recipe),
                ),
              );
            },
          ),
          const SizedBox(width: 8),
          TextButton.icon(
            icon: const Icon(Icons.delete_outline, color: Colors.red, size: 20),
            label: const Text('Eliminar', style: TextStyle(color: Colors.red)),
            onPressed: () => _confirmDelete(context),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirmar Eliminación'),
        content: Text(
            '¿Estás seguro de que quieres eliminar la receta "${widget.recipe.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(ctx).pop();
              await FirestoreService().deleteRecipe(widget.recipe.id);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                      content:
                      Text('Receta "${widget.recipe.title}" eliminada.')),
                );
              }
            },
            child: const Text('Eliminar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
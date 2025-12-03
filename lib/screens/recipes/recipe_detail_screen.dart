import 'package:cached_network_image/cached_network_image.dart'; // <-- IMPORTANTE
import 'package:chefly_app/models/recipe_model.dart';
import 'package:chefly_app/services/local_storage_service.dart';
import 'package:chefly_app/theme/app_theme.dart';
import 'package:chefly_app/widgets/ratings_and_comments.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class RecipeDetailScreen extends StatefulWidget {
  final RecipeModel recipe;
  const RecipeDetailScreen({super.key, required this.recipe});

  @override
  State<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends State<RecipeDetailScreen> {
  final LocalStorageService _localStorageService = LocalStorageService();
  bool _isFavorite = false;

  @override
  void initState() {
    super.initState();
    _checkIfFavorite();
  }

  void _checkIfFavorite() async {
    final favorites = await _localStorageService.getFavorites();
    if (mounted) {
      setState(() {
        _isFavorite = favorites.contains(widget.recipe.id);
      });
    }
  }

  void _toggleFavorite() {
    setState(() {
      _isFavorite = !_isFavorite;
    });
    if (_isFavorite) {
      _localStorageService.addFavorite(widget.recipe.id);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Añadida a favoritos ❤️')));
    } else {
      _localStorageService.removeFavorite(widget.recipe.id);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Eliminada de favoritos')));
    }
  }

  void _downloadRecipe() {
    _localStorageService.saveRecipeForOffline(widget.recipe);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Receta guardada para ver offline.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final DateFormat formatter = DateFormat('d \'de\' MMMM \'de\' yyyy', 'es_MX');
    final String displayDate = widget.recipe.updatedAt != null
        ? formatter.format(widget.recipe.updatedAt!.toDate())
        : (widget.recipe.createdAt != null
        ? formatter.format(widget.recipe.createdAt!.toDate())
        : 'Fecha no disponible');

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.background,
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          FloatingActionButton(
            heroTag: 'download_btn',
            onPressed: _downloadRecipe,
            child: const Icon(Icons.download_outlined, color: Colors.white),
            tooltip: 'Guardar para ver Offline',
          ),
          const SizedBox(height: 16),
          FloatingActionButton.extended(
            heroTag: 'shopping_list_btn',
            onPressed: () {
              _localStorageService.addToShoppingList(widget.recipe.ingredients);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Ingredientes añadidos a tu lista de compras.')),
              );
            },
            label: const Text('Añadir a la Cesta'),
            icon: const Icon(Icons.shopping_cart_checkout_outlined),
          ),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            stretch: true,
            expandedHeight: 300.0,
            pinned: true,
            elevation: 2,
            flexibleSpace: FlexibleSpaceBar(
              background: Hero(
                tag: widget.recipe.id,
                // --- MEJORA DE RENDIMIENTO AQUÍ ---
                child: CachedNetworkImage(
                  imageUrl: widget.recipe.imageUrl,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Container(
                    color: AppColors.gray300,
                    child: const Center(child: CircularProgressIndicator()),
                  ),
                  errorWidget: (context, url, error) => Container(
                    color: AppColors.gray300,
                    child: const Icon(Icons.broken_image_outlined, size: 100, color: AppColors.gray500),
                  ),
                ),
              ),
            ),
            actions: [
              IconButton(
                icon: Icon(
                  _isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: _isFavorite ? Colors.pinkAccent : Colors.white,
                  shadows: const [Shadow(color: Colors.black54, blurRadius: 4)],
                ),
                iconSize: 30,
                onPressed: _toggleFavorite,
                tooltip: 'Marcar como Favorita',
              ),
              const SizedBox(width: 8),
            ],
          ),
          SliverList(
            delegate: SliverChildListDelegate([
              Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.recipe.title, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text(widget.recipe.description, style: Theme.of(context).textTheme.titleMedium?.copyWith(color: AppColors.gray500)),
                    const SizedBox(height: 16),

                    Wrap(
                      spacing: 8.0,
                      runSpacing: 4.0,
                      children: [
                        _buildDifficultyChip(widget.recipe.difficulty),
                        Chip(label: Text(widget.recipe.category)),
                      ],
                    ),
                    const SizedBox(height: 16),

                    Row(
                      children: [
                        const Icon(Icons.person_outline, size: 16, color: AppColors.gray500),
                        const SizedBox(width: 4),
                        Text(widget.recipe.authorName, style: const TextStyle(color: AppColors.gray500)),
                        const Text('  •  ', style: TextStyle(color: AppColors.gray500)),
                        const Icon(Icons.calendar_today_outlined, size: 14, color: AppColors.gray500),
                        const SizedBox(width: 4),
                        Text(displayDate, style: const TextStyle(color: AppColors.gray500)),
                      ],
                    ),
                    const Divider(height: 32),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildInfoColumn(context, Icons.timer_outlined, '${widget.recipe.prepTime} min', 'Tiempo'),
                        _buildInfoColumn(context, Icons.people_outline, widget.recipe.servings.toString(), 'Porciones'),
                        _buildInfoColumn(context, Icons.star_outline, '${widget.recipe.avgRating.toStringAsFixed(1)} (${widget.recipe.ratingCount})', 'Calificación'),
                      ],
                    ),
                    const Divider(height: 32),

                    Text('Ingredientes', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    ...widget.recipe.ingredients.map((ingredient) => ListTile(
                      dense: true,
                      leading: const Text('•', style: TextStyle(fontSize: 20, color: AppColors.orange500)),
                      title: Text(ingredient, style: const TextStyle(fontSize: 16)),
                    )).toList(),
                    const Divider(height: 32),

                    Text('Preparación', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: widget.recipe.steps.length,
                      itemBuilder: (context, index) {
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor: AppColors.orange500,
                            child: Text('${index + 1}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                          ),
                          title: Text(widget.recipe.steps[index]),
                        );
                      },
                    ),
                    const Divider(height: 32),

                    RatingsAndComments(recipeId: widget.recipe.id),
                    const SizedBox(height: 100),
                  ],
                ),
              ),
            ]),
          ),
        ],
      ),
    );
  }

  // ... (widgets auxiliares: _buildInfoColumn, _buildDifficultyChip sin cambios)
  Widget _buildInfoColumn(BuildContext context, IconData icon, String value, String label) {
    return Column(
      children: [
        Icon(icon, color: AppColors.orange500, size: 28),
        const SizedBox(height: 4),
        Text(value, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 2),
        Text(label, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.gray500)),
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
      label: Text(difficulty, style: TextStyle(color: textColor, fontWeight: FontWeight.bold)),
      backgroundColor: backgroundColor,
    );
  }
}
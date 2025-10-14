import 'package:chefly_app/models/recipe_model.dart';
import 'package:chefly_app/services/local_storage_service.dart';
import 'package:chefly_app/theme/app_theme.dart';
import 'package:flutter/material.dart';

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
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.background,
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FloatingActionButton(
            heroTag: 'favorite_btn',
            onPressed: _toggleFavorite,
            backgroundColor: Colors.pinkAccent,
            child: Icon(_isFavorite ? Icons.favorite : Icons.favorite_border, color: Colors.white),
          ),
          const SizedBox(height: 16),
          FloatingActionButton(
            heroTag: 'download_btn',
            onPressed: _downloadRecipe,
            child: const Icon(Icons.download, color: Colors.white),
          ),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            stretch: true,
            expandedHeight: 250.0,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                widget.recipe.title,
                style: const TextStyle(shadows: [Shadow(color: Colors.black54, blurRadius: 8, offset: Offset(0, 2))]),
              ),
              background: Hero(
                tag: widget.recipe.id,
                child: Container(
                  decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.transparent, Colors.black.withOpacity(0.6)],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        stops: const [0.5, 1.0],
                      )
                  ),
                  child: Image.network(
                    widget.recipe.imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: AppColors.gray300,
                        child: const Icon(Icons.broken_image_outlined, size: 100, color: AppColors.gray500),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
          SliverList(
            delegate: SliverChildListDelegate([
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8.0,
                      runSpacing: 8.0,
                      children: [
                        _buildInfoChip(Icons.category_outlined, widget.recipe.category),
                        _buildInfoChip(Icons.timer_outlined, '${widget.recipe.prepTime} min'),
                        _buildInfoChip(Icons.people_outline, '${widget.recipe.servings} porciones'),
                        _buildDifficultyChip(widget.recipe.difficulty),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(widget.recipe.description, style: TextStyle(fontSize: 16, color: Theme.of(context).textTheme.bodySmall?.color)),
                    const Divider(height: 32),
                    const Text('Ingredientes', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    ...widget.recipe.ingredients.map((ingredient) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4.0),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('• ', style: TextStyle(fontSize: 16, color: AppColors.orange500, fontWeight: FontWeight.bold)),
                          Expanded(child: Text(ingredient, style: const TextStyle(fontSize: 16))),
                        ],
                      ),
                    )).toList(),
                    const Divider(height: 32),
                    const Text('Pasos de Preparación', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: widget.recipe.steps.length,
                      itemBuilder: (context, index) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8.0),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CircleAvatar(
                                child: Text('${index + 1}'),
                                backgroundColor: AppColors.orange500,
                                foregroundColor: Colors.white,
                              ),
                              const SizedBox(width: 12),
                              Expanded(child: Text(widget.recipe.steps[index], style: const TextStyle(fontSize: 16))),
                            ],
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 100), // Espacio extra para que no choque con los FAB
                  ],
                ),
              ),
            ]),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String label) {
    return Chip(
      avatar: Icon(icon, size: 18, color: AppColors.gray500),
      label: Text(label),
      backgroundColor: AppColors.inputBackground,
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
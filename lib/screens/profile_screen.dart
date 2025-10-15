import 'package:chefly_app/models/recipe_model.dart';
import 'package:chefly_app/models/user_model.dart';
import 'package:chefly_app/services/firestore_service.dart';
import 'package:chefly_app/services/local_storage_service.dart';
import 'package:chefly_app/widgets/recipe_card.dart';
import 'package:flutter/material.dart';

class ProfileScreen extends StatelessWidget {
  final UserModel user;
  const ProfileScreen({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    final FirestoreService firestoreService = FirestoreService();
    final LocalStorageService localStorageService = LocalStorageService();
    final bool isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: DefaultTabController(
        length: 2,
        child: NestedScrollView(
          headerSliverBuilder: (context, innerBoxIsScrolled) {
            return [
              SliverAppBar(
                title: const Text('Mi Perfil'),
                pinned: true,
                floating: true,
                snap: true,
                foregroundColor: isDarkMode ? Colors.white : Colors.black,
                backgroundColor: Theme.of(context).colorScheme.surface,
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 50,
                        backgroundImage: user.photoURL.isNotEmpty ? NetworkImage(user.photoURL) : null,
                        child: user.photoURL.isEmpty ? const Icon(Icons.person, size: 50) : null,
                      ),
                      const SizedBox(height: 16),
                      Text(user.displayName, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
                      Text(user.email, style: Theme.of(context).textTheme.bodyMedium),
                      const SizedBox(height: 8),
                      Chip(label: Text('Rol: ${user.role}')),
                    ],
                  ),
                ),
              ),
              SliverPersistentHeader(
                delegate: _SliverAppBarDelegate(
                  TabBar(
                    // Forzamos el color del texto de las pestañas
                    labelColor: Theme.of(context).colorScheme.primary,
                    unselectedLabelColor: Theme.of(context).textTheme.bodySmall?.color,
                    indicatorColor: Theme.of(context).colorScheme.primary,
                    tabs: const [
                      Tab(text: 'Mis Publicaciones'),
                      Tab(text: 'Mis Favoritos'),
                    ],
                  ),
                ),
                pinned: true,
              ),
            ];
          },
          body: TabBarView(
            children: [
              if (user.role == 'collaborator' || user.role == 'admin')
                StreamBuilder<List<RecipeModel>>(
                  stream: firestoreService.getRecipesByAuthor(user.uid),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                    if (snapshot.data!.isEmpty) return const Center(child: Text('Aún no has publicado ninguna receta.'));
                    final recipes = snapshot.data!;
                    return ListView.builder(
                      itemCount: recipes.length,
                      itemBuilder: (context, index) => RecipeCard(recipe: recipes[index], currentUser: user),
                    );
                  },
                )
              else
                const Center(child: Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Text('¡Conviértete en colaborador para publicar tus propias recetas!', textAlign: TextAlign.center),
                )),

              FutureBuilder<List<String>>(
                future: localStorageService.getFavorites(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                  final favoriteIds = snapshot.data!;
                  if (favoriteIds.isEmpty) return const Center(child: Text('Aún no tienes recetas favoritas.'));

                  return FutureBuilder<List<RecipeModel>>(
                    future: firestoreService.getRecipesByIds(favoriteIds),
                    builder: (context, recipeSnapshot) {
                      if (!recipeSnapshot.hasData) return const Center(child: CircularProgressIndicator());
                      final favoriteRecipes = recipeSnapshot.data!;
                      return ListView.builder(
                        itemCount: favoriteRecipes.length,
                        itemBuilder: (context, index) => RecipeCard(recipe: favoriteRecipes[index], currentUser: user),
                      );
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SliverAppBarDelegate extends SliverPersistentHeaderDelegate {
  _SliverAppBarDelegate(this._tabBar);
  final TabBar _tabBar;
  @override
  double get minExtent => _tabBar.preferredSize.height;
  @override
  double get maxExtent => _tabBar.preferredSize.height;
  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: Theme.of(context).colorScheme.surface,
      child: _tabBar,
    );
  }
  @override
  bool shouldRebuild(_SliverAppBarDelegate oldDelegate) {
    return false;
  }
}
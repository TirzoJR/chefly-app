import 'package:chefly_app/models/recipe_model.dart';
import 'package:chefly_app/models/user_model.dart';
import 'package:chefly_app/providers/filter_provider.dart';
import 'package:chefly_app/screens/profile_screen.dart';
import 'package:chefly_app/screens/recipes/add_recipe_screen.dart';
import 'package:chefly_app/screens/shopping_list_screen.dart';
import 'package:chefly_app/services/auth_service.dart';
import 'package:chefly_app/services/firestore_service.dart';
import 'package:chefly_app/theme/app_theme.dart';
import 'package:chefly_app/theme/theme_provider.dart';
import 'package:chefly_app/widgets/filter_bottom_sheet.dart';
import 'package:chefly_app/widgets/recipe_card.dart';
import 'package:chefly_app/widgets/request_collaborator_dialog.dart';
import 'package:chefly_app/widgets/search_and_filter_bar.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final FirestoreService _firestoreService = FirestoreService();
  final AuthService _authService = AuthService();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<UserModel?>(
      stream: _authService.currentUserProfile,
      builder: (context, userSnapshot) {
        if (!userSnapshot.hasData) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        final currentUser = userSnapshot.data!;

        return Scaffold(
          body: Column(
            children: [
              _buildCustomAppBar(context, currentUser),
              Expanded(child: _buildBodyWithData(context, currentUser)),
            ],
          ),
          floatingActionButton: (currentUser.role == 'collaborator' || currentUser.role == 'admin')
              ? FloatingActionButton.extended(
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AddRecipeScreen())),
            label: const Text('Agregar Receta'),
            icon: const Icon(Icons.add),
          )
              : null,
        );
      },
    );
  }

  Widget _buildCustomAppBar(BuildContext context, UserModel user) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    return Container(
      padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top),
      decoration: const BoxDecoration(
        gradient: LinearGradient(colors: [AppColors.appBarStartColor, AppColors.appBarEndColor]),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: Row(
              children: [
                Text(user.role == 'admin' ? 'Panel Admin' : 'Chefly',
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
                const Spacer(),
                IconButton(icon: const Icon(Icons.shopping_cart_outlined, color: Colors.white), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (c) => const ShoppingListScreen()))),
                IconButton(icon: Icon(themeProvider.themeMode == ThemeMode.dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined, color: Colors.white), onPressed: () => themeProvider.toggleTheme()),
                IconButton(icon: const Icon(Icons.person_outline, color: Colors.white), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (c) => ProfileScreen(user: user)))),
                IconButton(icon: const Icon(Icons.exit_to_app, color: Colors.white), onPressed: () => _authService.signOut()),
              ],
            ),
          ),
          if (user.role == 'admin')
            TabBar(
              controller: _tabController,
              indicatorColor: Colors.white,
              labelColor: Colors.white,
              tabs: const [Tab(text: 'Recetas'), Tab(text: 'Solicitudes')],
            ),
        ],
      ),
    );
  }

  Widget _buildBodyWithData(BuildContext context, UserModel currentUser) {
    return StreamBuilder<List<RecipeModel>>(
      stream: _firestoreService.getRecipes(),
      builder: (context, recipeSnapshot) {
        if (recipeSnapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (recipeSnapshot.hasError) {
          return Center(child: Text('Error: ${recipeSnapshot.error}'));
        }

        final allRecipes = recipeSnapshot.data ?? [];

        return Consumer<FilterProvider>(
          builder: (context, filterProvider, child) {

            final filters = filterProvider.activeFilters;

            // --- LÓGICA DE FILTRADO (AHORA NO PROVOCA RECONSTRUCCIÓN DEL STREAM) ---
            var filteredRecipes = allRecipes.where((r) {
              final searchMatch = _searchQuery.isEmpty || r.title.toLowerCase().contains(_searchQuery);
              final difficultyMatch = filters.difficulty == null || r.difficulty == filters.difficulty;
              final categoryMatch = filters.category == null || r.category == filters.category;
              final authorMatch = filters.authorId == null || r.authorId == filters.authorId;
              final timeMatch = filters.maxPrepTime == null || r.prepTime <= filters.maxPrepTime!;
              final servingsMatch = filters.servings == null || r.servings == filters.servings;
              final ratingMatch = r.avgRating >= filters.minRating;
              return searchMatch && difficultyMatch && categoryMatch && authorMatch && timeMatch && servingsMatch && ratingMatch;
            }).toList();

            // --- LÓGICA DE ORDENAMIENTO ---
            if (filters.sortBy == 'Mejor calificados') {
              filteredRecipes.sort((a, b) => b.avgRating.compareTo(a.avgRating));
            } else {
              filteredRecipes.sort((a, b) => b.createdAt!.compareTo(a.createdAt!));
            }

            // El cuerpo cambia según el rol, pero siempre usa la lista ya filtrada
            if (currentUser.role == 'admin') {
              return TabBarView(
                controller: _tabController,
                children: [
                  _buildRecipesView(context, currentUser, filteredRecipes),
                  _buildRequestsView(context),
                ],
              );
            }
            return _buildRecipesView(context, currentUser, filteredRecipes);
          },
        );
      },
    );
  }

  Widget _buildRecipesView(BuildContext context, UserModel currentUser, List<RecipeModel> recipes) {
    return Column(
      children: [
        SearchAndFilterBar(
          onSearchChanged: (query) => setState(() => _searchQuery = query),
        ),
        if (currentUser.role == 'consumer' && currentUser.roleRequest?['status'] != 'pending')
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: OutlinedButton.icon(
              icon: const Icon(Icons.person_add_alt_1_outlined),
              label: const Text('Solicitar ser Colaborador'),
              onPressed: () => _showRequestDialog(context, currentUser.uid),
            ),
          ),
        if (currentUser.role == 'consumer' && currentUser.roleRequest?['status'] == 'pending')
          const Card(
              child: ListTile(
                  leading: Icon(Icons.hourglass_top_rounded, color: AppColors.orange500),
                  title: Text('Solicitud Enviada'),
                  subtitle: Text('Tu petición está en revisión.'))),
        Expanded(
          child: recipes.isEmpty
              ? const Center(child: Text('No se encontraron recetas.'))
              : ListView.builder(
            padding: const EdgeInsets.only(bottom: 80),
            itemCount: recipes.length,
            itemBuilder: (context, index) {
              return RecipeCard(recipe: recipes[index], currentUser: currentUser);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildRequestsView(BuildContext context) {
    return StreamBuilder<List<UserModel>>(
      stream: _firestoreService.getPendingCollaboratorRequests(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
        if (!snapshot.hasData || snapshot.data!.isEmpty) return const Center(child: Text('No hay solicitudes pendientes.'));

        final requests = snapshot.data!;
        return ListView.builder(
          itemCount: requests.length,
          itemBuilder: (context, index) {
            final user = requests[index];
            final details = user.roleRequest!;
            return Card(
              margin: const EdgeInsets.all(8.0),
              child: ExpansionTile(
                leading: CircleAvatar(
                  backgroundImage: user.photoURL.isNotEmpty ? NetworkImage(user.photoURL) : null,
                  child: user.photoURL.isEmpty ? const Icon(Icons.person) : null,
                ),
                title: Text(user.displayName),
                subtitle: Text(user.email),
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Conocimientos: ${details['knowledge'] ?? 'N/A'}'),
                        const SizedBox(height: 8),
                        Text('Razón: ${details['reason'] ?? 'N/A'}'),
                        const SizedBox(height: 8),
                        Text('Experiencia: ${details['experience'] ?? 'N/A'}'),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.close, color: Colors.red),
                              onPressed: () async {
                                await _firestoreService.rejectCollaborator(user.uid);
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text('Solicitud de ${user.displayName} rechazada.')),
                                  );
                                }
                              },
                            ),
                            IconButton(
                              icon: const Icon(Icons.check, color: Colors.green),
                              onPressed: () async {
                                await _firestoreService.approveCollaborator(user.uid);
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text('Colaborador ${user.displayName} aprobado.')),
                                  );
                                }
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showRequestDialog(BuildContext context, String uid) async {
    final success = await showDialog<bool>(
      context: context,
      builder: (_) => RequestCollaboratorDialog(userId: uid),
    );
    if (success == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('¡Solicitud enviada! Un administrador la revisará.'),
      ));
    }
  }
}
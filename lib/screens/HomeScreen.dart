import 'package:chefly_app/models/recipe_model.dart';
import 'package:chefly_app/models/user_model.dart';
import 'package:chefly_app/screens/offline_recipes_screen.dart';
import 'package:chefly_app/screens/recipes/add_recipe_screen.dart';
import 'package:chefly_app/screens/recipes/recipe_search_delegate.dart';
import 'package:chefly_app/services/auth_service.dart';
import 'package:chefly_app/services/firestore_service.dart';
import 'package:chefly_app/theme/app_theme.dart';
import 'package:chefly_app/theme/theme_provider.dart';
import 'package:chefly_app/widgets/recipe_card.dart';
import 'package:chefly_app/widgets/request_collaborator_dialog.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final FirestoreService _firestoreService = FirestoreService();
  final AuthService _authService = AuthService();

  // --- NUEVO: ESTADO PARA LOS FILTROS ---
  String _searchQuery = '';
  String _selectedCategory = 'Todas';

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
          appBar: _buildDynamicAppBar(context, currentUser),
          body: _buildBodyContent(context, currentUser),
        );
      },
    );
  }

  PreferredSizeWidget _buildDynamicAppBar(BuildContext context, UserModel user) {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);

    List<Widget> commonActions = [
      IconButton(
        icon: Icon(themeProvider.themeMode == ThemeMode.dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
        tooltip: 'Cambiar Tema',
        onPressed: () => themeProvider.toggleTheme(),
      ),
      IconButton(
        icon: const Icon(Icons.exit_to_app),
        tooltip: 'Cerrar Sesión',
        onPressed: () => _authService.signOut(),
      ),
    ];

    if (user.role == 'admin') {
      return PreferredSize(
        preferredSize: const Size.fromHeight(120.0),
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(colors: [AppColors.appBarStartColor, AppColors.appBarEndColor]),
          ),
          child: AppBar(
            automaticallyImplyLeading: false,
            title: Text('Panel Admin: ${user.displayName}'),
            actions: commonActions,
            bottom: TabBar(
              controller: _tabController,
              indicatorColor: Colors.white,
              labelColor: Colors.white,
              tabs: const [
                Tab(text: 'Recetas'),
                Tab(text: 'Solicitudes'),
              ],
            ),
          ),
        ),
      );
    }

    return AppBar(
      automaticallyImplyLeading: false,
      title: Text('Hola, ${user.displayName}'),
      actions: commonActions,
      flexibleSpace: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(colors: [AppColors.appBarStartColor, AppColors.appBarEndColor]),
        ),
      ),
    );
  }

  Widget _buildBodyContent(BuildContext context, UserModel currentUser) {
    if (currentUser.role == 'admin') {
      return TabBarView(
        controller: _tabController,
        children: [
          _buildRecipesView(context, currentUser),
          _buildRequestsView(context),
        ],
      );
    }
    return _buildRecipesView(context, currentUser);
  }

  Widget _buildRecipesView(BuildContext context, UserModel currentUser) {
    return Column(
      children: [
        // --- BARRA DE BÚSQUEDA ---
        Padding(
          padding: const EdgeInsets.fromLTRB(16.0, 16.0, 16.0, 8.0),
          child: TextField(
            onChanged: (value) => setState(() => _searchQuery = value.toLowerCase()),
            decoration: InputDecoration(
              hintText: 'Buscar recetas...',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10.0),
                borderSide: BorderSide.none,
              ),
              filled: true,
            ),
          ),
        ),

        Expanded(
          child: StreamBuilder<List<RecipeModel>>(
            stream: _firestoreService.getRecipes(),
            builder: (context, recipeSnapshot) {
              if (!recipeSnapshot.hasData) return const Center(child: CircularProgressIndicator());

              final allRecipes = recipeSnapshot.data!;

              // --- LÓGICA PARA CATEGORÍAS DINÁMICAS ---
              final categories = {'Todas', ...allRecipes.map((r) => r.category)}.toList();

              // --- LÓGICA DE FILTRADO ---
              final filteredRecipes = allRecipes.where((recipe) {
                final categoryMatch = _selectedCategory == 'Todas' || recipe.category.toLowerCase() == _selectedCategory.toLowerCase();
                final searchMatch = _searchQuery.isEmpty || recipe.title.toLowerCase().contains(_searchQuery);
                return categoryMatch && searchMatch;
              }).toList();

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // --- CHIPS DE CATEGORÍA ---
                  SizedBox(
                    height: 50,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: categories.length,
                      itemBuilder: (context, index) {
                        final category = categories[index];
                        return Padding(
                          padding: const EdgeInsets.only(right: 8.0),
                          child: ChoiceChip(
                            label: Text(category),
                            selected: _selectedCategory == category,
                            onSelected: (selected) {
                              if (selected) setState(() => _selectedCategory = category);
                            },
                            selectedColor: AppColors.orange500,
                            labelStyle: TextStyle(
                              color: _selectedCategory == category ? Colors.white : Theme.of(context).textTheme.bodyLarge?.color,
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  Expanded(
                    child: filteredRecipes.isEmpty
                        ? const Center(child: Text('No se encontraron recetas.'))
                        : ListView.builder(
                      itemCount: filteredRecipes.length,
                      itemBuilder: (context, index) {
                        return RecipeCard(recipe: filteredRecipes[index], currentUser: currentUser);
                      },
                    ),
                  ),
                ],
              );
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
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        if (snapshot.data!.isEmpty) return const Center(child: Text('No hay solicitudes pendientes.'));

        final requests = snapshot.data!;
        return ListView.builder(
          itemCount: requests.length,
          itemBuilder: (context, index) {
            final user = requests[index];
            final details = user.roleRequest!;
            return Card(
              child: ExpansionTile(
                title: Text(user.displayName),
                subtitle: Text(user.email),
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Conocimientos: ${details['knowledge']}'),
                        const SizedBox(height: 8),
                        Text('Razón: ${details['reason']}'),
                        const SizedBox(height: 8),
                        Text('Experiencia: ${details['experience']}'),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton(child: const Text('Rechazar', style: TextStyle(color: Colors.red)), onPressed: () => _firestoreService.rejectCollaborator(user.uid)),
                            const SizedBox(width: 8),
                            ElevatedButton(
                                style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                                child: const Text('Aprobar'),
                                onPressed: () => _firestoreService.approveCollaborator(user.uid)),
                          ],
                        )
                      ],
                    ),
                  )
                ],
              ),
            );
          },
        );
      },
    );
  }
}
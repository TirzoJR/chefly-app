import 'package:chefly_app/models/recipe_model.dart';
import 'package:chefly_app/models/user_model.dart';
import 'package:chefly_app/screens/admin/admin_panel_screen.dart';
import 'package:chefly_app/screens/offline_recipes_screen.dart';
import 'package:chefly_app/screens/profile_screen.dart';
import 'package:chefly_app/screens/recipes/add_recipe_screen.dart';
import 'package:chefly_app/screens/shopping_list_screen.dart'; // Importa la pantalla de la lista de compras
import 'package:chefly_app/services/auth_service.dart';
import 'package:chefly_app/services/firestore_service.dart';
import 'package:chefly_app/theme/app_theme.dart';
import 'package:chefly_app/theme/theme_provider.dart';
import 'package:chefly_app/widgets/recipe_card.dart';
import 'package:chefly_app/widgets/request_collaborator_dialog.dart';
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
          backgroundColor: Colors.transparent,
          appBar: _buildDynamicAppBar(context, currentUser),
          body: Container(
            width: double.infinity,
            height: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Theme.of(context).brightness == Brightness.light ? AppColors.orange50 : AppColors.backgroundDark,
                  Theme.of(context).brightness == Brightness.light ? AppColors.red50 : AppColors.backgroundDark.withOpacity(0.9),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: _buildBodyContent(context, currentUser),
          ),
          floatingActionButton: (currentUser.role == 'collaborator' || currentUser.role == 'admin')
              ? FloatingActionButton.extended(
            onPressed: () {
              if (currentUser.role == 'admin' && _tabController.index == 1) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Ve a la pestaña "Recetas" para añadir una nueva.')),
                );
              } else {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const AddRecipeScreen()));
              }
            },
            label: const Text('Agregar Receta'),
            icon: const Icon(Icons.add),
            tooltip: 'Agregar Nueva Receta',
          )
              : null,
        );
      },
    );
  }

  PreferredSizeWidget _buildDynamicAppBar(BuildContext context, UserModel user) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return PreferredSize(
      preferredSize: Size.fromHeight(user.role == 'admin' ? 120.0 : 60.0),
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(colors: [AppColors.appBarStartColor, AppColors.appBarEndColor]),
        ),
        child: AppBar(
          automaticallyImplyLeading: false,
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: Text(
            user.role == 'admin' ? 'Panel Admin' : 'Chefly',
            style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
          ),
          // --- CORRECCIÓN AQUÍ: AÑADIMOS EL BOTÓN DEL CARRITO ---
          actions: [
            IconButton(
              icon: const Icon(Icons.shopping_cart_outlined),
              tooltip: 'Lista de Compras',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ShoppingListScreen()),
                );
              },
            ),
            IconButton(
              icon: Icon(themeProvider.themeMode == ThemeMode.dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
              tooltip: 'Cambiar Tema',
              onPressed: () => themeProvider.toggleTheme(),
            ),
            IconButton(
              icon: const Icon(Icons.person_outline),
              tooltip: 'Mi Perfil',
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => ProfileScreen(user: user))),
            ),
            IconButton(
              icon: const Icon(Icons.exit_to_app),
              tooltip: 'Cerrar Sesión',
              onPressed: () => _authService.signOut(),
            ),
          ],
          bottom: user.role == 'admin'
              ? TabBar(
            controller: _tabController,
            indicatorColor: Colors.white,
            indicatorWeight: 3.0,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white.withOpacity(0.7),
            tabs: const [
              Tab(text: 'Recetas'),
              Tab(text: 'Solicitudes'),
            ],
          )
              : null,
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
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16.0, 16.0, 16.0, 8.0),
          child: TextField(
            onChanged: (value) => setState(() => _searchQuery = value.toLowerCase()),
            decoration: InputDecoration(
              hintText: 'Buscar por título o ingrediente...',
              prefixIcon: const Icon(Icons.search),
              filled: true,
            ),
          ),
        ),
        StreamBuilder<List<RecipeModel>>(
          stream: _firestoreService.getRecipes(),
          builder: (context, recipeSnapshot) {
            if (!recipeSnapshot.hasData) return const Expanded(child: Center(child: CircularProgressIndicator()));

            final allRecipes = recipeSnapshot.data!;
            final categories = {'Todas', ...allRecipes.map((r) => r.category)}.toList();
            final filteredRecipes = allRecipes.where((recipe) {
              final categoryMatch = _selectedCategory == 'Todas' || recipe.category.toLowerCase() == _selectedCategory.toLowerCase();
              final searchMatch = _searchQuery.isEmpty ||
                  recipe.title.toLowerCase().contains(_searchQuery) ||
                  recipe.ingredients.any((ing) => ing.toLowerCase().contains(_searchQuery));
              return categoryMatch && searchMatch;
            }).toList();

            return Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    height: 50,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: categories.length,
                      itemBuilder: (context, index) {
                        final category = categories[index];
                        final isSelected = _selectedCategory == category;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8.0),
                          child: ChoiceChip(
                            label: Text(category),
                            selected: isSelected,
                            onSelected: (selected) {
                              if (selected) setState(() => _selectedCategory = category);
                            },
                            selectedColor: AppColors.orange500,
                            labelStyle: TextStyle(
                              color: isSelected ? Colors.white : (isDarkMode ? AppColors.foregroundDark : AppColors.foregroundLight),
                            ),
                            backgroundColor: isDarkMode ? AppColors.surfaceDark : AppColors.inputBackgroundLight,
                            side: isSelected ? BorderSide.none : const BorderSide(color: AppColors.gray300),
                          ),
                        );
                      },
                    ),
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
                    child: filteredRecipes.isEmpty
                        ? const Center(child: Text('No se encontraron recetas.'))
                        : ListView.builder(
                      padding: const EdgeInsets.only(top: 8.0),
                      itemCount: filteredRecipes.length,
                      itemBuilder: (context, index) {
                        return RecipeCard(recipe: filteredRecipes[index], currentUser: currentUser);
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ],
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

  Widget _buildRequestsView(BuildContext context) {
    return StreamBuilder<List<UserModel>>(
      stream: _firestoreService.getPendingCollaboratorRequests(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        final requests = snapshot.data!;
        if (requests.isEmpty) return const Center(child: Text('No hay solicitudes pendientes.'));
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
}
import 'package:chefly_app/models/recipe_model.dart';
import 'package:chefly_app/models/user_model.dart';
import 'package:chefly_app/screens/admin/admin_panel_screen.dart';
import 'package:chefly_app/screens/offline_recipes_screen.dart';
import 'package:chefly_app/screens/recipes/add_recipe_screen.dart';
import 'package:chefly_app/services/auth_service.dart';
import 'package:chefly_app/services/firestore_service.dart';
import 'package:chefly_app/theme/app_theme.dart';
import 'package:chefly_app/theme/theme_provider.dart';
import 'package:chefly_app/widgets/recipe_card.dart';
import 'package:chefly_app/widgets/request_collaborator_dialog.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AuthService authService = AuthService();
    final FirestoreService firestoreService = FirestoreService();

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.background,
      appBar: AppBar(
        title: const Text('Chefly'),
        backgroundColor: Theme.of(context).colorScheme.surface,
        elevation: 1,
        actions: [
          IconButton(
            icon: const Icon(Icons.download_for_offline_outlined),
            tooltip: 'Recetas Guardadas',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const OfflineRecipesScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Cerrar Sesión',
            onPressed: () => authService.signOut(),
          ),
        ],
      ),
      body: StreamBuilder<UserModel?>(
        stream: authService.currentUserProfile,
        builder: (context, userSnapshot) {
          if (userSnapshot.connectionState == ConnectionState.waiting || !userSnapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final currentUser = userSnapshot.data!;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildRoleSpecificHeader(context, currentUser, firestoreService),
              Expanded(
                child: StreamBuilder<List<RecipeModel>>(
                  stream: firestoreService.getRecipes(),
                  builder: (context, recipeSnapshot) {
                    if (recipeSnapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (recipeSnapshot.hasError) {
                      return Center(child: Text('Error al cargar recetas: ${recipeSnapshot.error}'));
                    }
                    if (!recipeSnapshot.hasData || recipeSnapshot.data!.isEmpty) {
                      return const Center(
                        child: Text('Aún no hay recetas. ¡Sé el primero en publicar!'),
                      );
                    }
                    final recipes = recipeSnapshot.data!;
                    return ListView.builder(
                      padding: const EdgeInsets.only(bottom: 24),
                      itemCount: recipes.length,
                      itemBuilder: (context, index) {
                        final recipe = recipes[index];
                        return RecipeCard(recipe: recipe, currentUser: currentUser);
                      },
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  // --- WIDGET DEL ENCABEZADO CON LA LÓGICA DE ROLES CORREGIDA ---
  Widget _buildRoleSpecificHeader(
      BuildContext context, UserModel user, FirestoreService fs) {

    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);

    Widget themeToggleButton = IconButton(
      icon: Icon(
        Theme.of(context).brightness == Brightness.dark
            ? Icons.light_mode_outlined
            : Icons.dark_mode_outlined,
        color: AppColors.gray500,
      ),
      tooltip: 'Cambiar tema',
      onPressed: () {
        themeProvider.toggleTheme();
      },
    );

    // --- LÓGICA PARA ADMINISTRADORES ---
    if (user.role == 'admin') {
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ElevatedButton.icon(
              icon: const Icon(Icons.post_add_rounded, color: Colors.white),
              label: const Text('Publicar una Nueva Receta'),
              style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.orange500, foregroundColor: Colors.white),
              onPressed: () {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const AddRecipeScreen()));
              },
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.admin_panel_settings_outlined),
                    label: const Text('Panel de Administrador'),
                    onPressed: () {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminPanelScreen()));
                    },
                  ),
                ),
                const SizedBox(width: 8),
                themeToggleButton,
              ],
            ),
          ],
        ),
      );
    }

    // --- LÓGICA PARA COLABORADORES ---
    if (user.role == 'collaborator') {
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 8, 0),
        child: Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                icon: const Icon(Icons.post_add_rounded, color: Colors.white),
                label: const Text('Publicar una Nueva Receta'),
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.orange500, foregroundColor: Colors.white),
                onPressed: () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const AddRecipeScreen()));
                },
              ),
            ),
            const SizedBox(width: 8),
            themeToggleButton,
          ],
        ),
      );
    }

    // --- LÓGICA PARA CONSUMIDORES ---
    if (user.roleRequest?['status'] == 'pending') {
      return Card(
        margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        child: ListTile(
          leading: const Icon(Icons.hourglass_top_rounded, color: AppColors.orange500),
          title: const Text('Solicitud Enviada'),
          subtitle: const Text('Tu petición para ser colaborador está en revisión.'),
          trailing: themeToggleButton,
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 8, 0),
      child: Row(
        children: [
          Expanded(
            child: ElevatedButton.icon(
              icon: const Icon(Icons.upgrade_outlined),
              label: const Text('Quiero ser Colaborador'),
              onPressed: () async {
                final success = await showDialog<bool>(
                  context: context,
                  builder: (_) => RequestCollaboratorDialog(userId: user.uid),
                );
                if (success == true && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text('¡Solicitud enviada! Un administrador la revisará.')),
                  );
                }
              },
            ),
          ),
          const SizedBox(width: 8),
          themeToggleButton,
        ],
      ),
    );
  }
}
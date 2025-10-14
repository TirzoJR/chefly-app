import 'package:chefly_app/models/recipe_model.dart';
import 'package:chefly_app/screens/recipes/add_recipe_screen.dart';
import 'package:chefly_app/services/auth_service.dart';
import 'package:chefly_app/services/firestore_service.dart';
import 'package:chefly_app/theme/app_theme.dart';
import 'package:chefly_app/widgets/recipe_card.dart'; // <-- Importa la nueva tarjeta
import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AuthService authService = AuthService();
    final FirestoreService firestoreService = FirestoreService();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Chefly'),
        backgroundColor: Theme.of(context).colorScheme.surface,
        elevation: 1,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Cerrar Sesión',
            onPressed: () {
              authService.signOut();
            },
          ),
        ],
      ),
      body: StreamBuilder<List<RecipeModel>>(
        stream: firestoreService.getRecipes(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return const Center(
                child: Text('Ocurrió un error al cargar las recetas.'));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.restaurant_menu,
                      size: 80, color: AppColors.gray300),
                  SizedBox(height: 16),
                  Text(
                    'No hay recetas todavía',
                    style: TextStyle(fontSize: 18, color: AppColors.gray500),
                  ),
                  SizedBox(height: 8),
                  Text(
                    '¡Sé el primero en agregar una!',
                    style: TextStyle(color: AppColors.gray500),
                  ),
                ],
              ),
            );
          }

          final recipes = snapshot.data!;

          // Usa un ListView para mostrar una lista de RecipeCard
          return ListView.builder(
            itemCount: recipes.length,
            itemBuilder: (context, index) {
              final recipe = recipes[index];
              return RecipeCard(recipe: recipe); // <-- Usa la nueva tarjeta
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddRecipeScreen()),
          );
        },
        backgroundColor: AppColors.orange500,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
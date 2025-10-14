import 'package:chefly_app/models/recipe_model.dart';
import 'package:chefly_app/services/local_storage_service.dart';
import 'package:chefly_app/widgets/recipe_card.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:chefly_app/models/user_model.dart';

class OfflineRecipesScreen extends StatefulWidget {
  const OfflineRecipesScreen({super.key});
  @override
  State<OfflineRecipesScreen> createState() => _OfflineRecipesScreenState();
}

class _OfflineRecipesScreenState extends State<OfflineRecipesScreen> {
  final LocalStorageService _localStorageService = LocalStorageService();
  late Future<List<RecipeModel>> _offlineRecipesFuture;

  @override
  void initState() {
    super.initState();
    _offlineRecipesFuture = _localStorageService.getOfflineRecipes();
  }

  @override
  Widget build(BuildContext context) {
    // Necesitamos un UserModel falso para el RecipeCard, ya que no podemos saber el rol offline
    final offlineUser = UserModel(uid: FirebaseAuth.instance.currentUser!.uid, email: '', displayName: '', photoURL: '', role: 'consumer');

    return Scaffold(
      appBar: AppBar(title: const Text('Recetas Guardadas')),
      body: FutureBuilder<List<RecipeModel>>(
        future: _offlineRecipesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No tienes recetas guardadas para ver offline.'));
          }
          final recipes = snapshot.data!;
          return ListView.builder(
            itemCount: recipes.length,
            itemBuilder: (context, index) {
              return RecipeCard(recipe: recipes[index], currentUser: offlineUser);
            },
          );
        },
      ),
    );
  }
}
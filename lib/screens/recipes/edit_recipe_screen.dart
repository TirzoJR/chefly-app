import 'dart:io';
import 'package:chefly_app/models/recipe_model.dart';
import 'package:chefly_app/services/firestore_service.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class EditRecipeScreen extends StatefulWidget {
  final RecipeModel recipe;
  const EditRecipeScreen({super.key, required this.recipe});

  @override
  State<EditRecipeScreen> createState() => _EditRecipeScreenState();
}

class _EditRecipeScreenState extends State<EditRecipeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firestoreService = FirestoreService();

  XFile? _newImageFile;
  final ImagePicker _picker = ImagePicker();

  late TextEditingController _titleController;
  // ... (declara todos los demás controladores)
  late List<TextEditingController> _ingredientControllers;
  late List<TextEditingController> _stepControllers;

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Inicializa los controladores con los datos de la receta existente
    _titleController = TextEditingController(text: widget.recipe.title);
    // ... (inicializa todos los demás controladores)
    _ingredientControllers = widget.recipe.ingredients.map((i) => TextEditingController(text: i)).toList();
    _stepControllers = widget.recipe.steps.map((s) => TextEditingController(text: s)).toList();
  }

  // ... (dispose, _pickImage, y _buildDynamicFields son iguales a add_recipe_screen)

  Future<void> _updateRecipe() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      final updatedRecipe = RecipeModel(
        id: widget.recipe.id,
        title: _titleController.text.trim(),
        // ... (recoge todos los datos de los controladores)
        imageUrl: widget.recipe.imageUrl, // Pasamos la URL antigua
        authorId: widget.recipe.authorId,
        authorName: widget.recipe.authorName,
        createdAt: widget.recipe.createdAt,
        // ...
        description: '',
        category: '',
        difficulty: '',
        prepTime: 0,
        servings: 0,
        ingredients: [],
        steps: [],
      );

      try {
        await _firestoreService.updateRecipe(updatedRecipe, _newImageFile);
        if (mounted) {
          Navigator.of(context).pop(); // Regresa a la pantalla de detalle
        }
      } catch (e) {
        // ... (manejo de errores)
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Editar Receta")),
      // El cuerpo del Scaffold es un formulario muy similar al de "Agregar Receta",
      // pero el botón de guardar llama a _updateRecipe.
    );
  }
}
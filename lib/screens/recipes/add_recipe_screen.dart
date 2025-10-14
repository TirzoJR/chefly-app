import 'package:chefly_app/models/recipe_model.dart';
import 'package:chefly_app/services/firestore_service.dart';
import 'package:chefly_app/theme/app_theme.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class AddRecipeScreen extends StatefulWidget {
  const AddRecipeScreen({super.key});

  @override
  State<AddRecipeScreen> createState() => _AddRecipeScreenState();
}

class _AddRecipeScreenState extends State<AddRecipeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firestoreService = FirestoreService();

  // Controladores para los campos
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _categoryController = TextEditingController();
  final _prepTimeController = TextEditingController();
  final _servingsController = TextEditingController();
  String _difficulty = 'Fácil';

  // Listas dinámicas para ingredientes y pasos
  final List<TextEditingController> _ingredientControllers = [TextEditingController()];
  final List<TextEditingController> _stepControllers = [TextEditingController()];

  bool _isLoading = false;

  @override
  void dispose() {
    // Es importante limpiar los controladores para liberar memoria
    _titleController.dispose();
    _descriptionController.dispose();
    _categoryController.dispose();
    _prepTimeController.dispose();
    _servingsController.dispose();
    for (var controller in _ingredientControllers) {
      controller.dispose();
    }
    for (var controller in _stepControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  // --- Lógica para guardar la receta ---
  Future<void> _saveRecipe() async {
    // Primero, valida que todos los campos del formulario estén correctos
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      final User? currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Error: Debes iniciar sesión para publicar.')),
        );
        setState(() => _isLoading = false);
        return;
      }

      // Crea un nuevo objeto RecipeModel con los datos del formulario
      final newRecipe = RecipeModel(
        id: '', // Firestore generará el ID automáticamente
        title: _titleController.text,
        description: _descriptionController.text,
        category: _categoryController.text,
        difficulty: _difficulty,
        prepTime: int.tryParse(_prepTimeController.text) ?? 0,
        servings: int.tryParse(_servingsController.text) ?? 0,
        ingredients: _ingredientControllers.map((c) => c.text).where((s) => s.isNotEmpty).toList(),
        steps: _stepControllers.map((c) => c.text).where((s) => s.isNotEmpty).toList(),
        authorId: currentUser.uid,
        authorName: currentUser.displayName ?? 'Anónimo',
        imageUrl: '', // Por ahora, la imagen estará vacía. La añadiremos después.
      );

      try {
        // Llama al servicio para guardar la receta en Firestore
        await _firestoreService.addRecipe(newRecipe);
        if (mounted) {
          Navigator.of(context).pop(); // Regresa a la pantalla anterior si todo sale bien
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al guardar la receta: $e')),
        );
      } finally {
        if (mounted) {
          setState(() => _isLoading = false);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Agregar Nueva Receta'),
        actions: [
          // Botón para guardar en la barra de navegación
          Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: _isLoading ? const Center(child: CircularProgressIndicator(color: Colors.white)) : IconButton(
              icon: const Icon(Icons.save),
              onPressed: _saveRecipe,
            ),
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- Campos Principales ---
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Título de la receta'),
                validator: (value) => value!.isEmpty ? 'El título es obligatorio' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(labelText: 'Descripción breve'),
                maxLines: 3,
                validator: (value) => value!.isEmpty ? 'La descripción es obligatoria' : null,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _categoryController,
                      decoration: const InputDecoration(labelText: 'Categoría (Ej: Mexicana)'),
                      validator: (value) => value!.isEmpty ? 'La categoría es obligatoria' : null,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _difficulty,
                      decoration: const InputDecoration(labelText: 'Dificultad'),
                      items: ['Fácil', 'Media', 'Difícil']
                          .map((label) => DropdownMenuItem(
                        value: label,
                        child: Text(label),
                      ))
                          .toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _difficulty = value);
                        }
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _prepTimeController,
                      decoration: const InputDecoration(labelText: 'Tiempo (minutos)'),
                      keyboardType: TextInputType.number,
                      validator: (value) => value!.isEmpty ? 'Campo obligatorio' : null,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: _servingsController,
                      decoration: const InputDecoration(labelText: 'Porciones'),
                      keyboardType: TextInputType.number,
                      validator: (value) => value!.isEmpty ? 'Campo obligatorio' : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              // --- Ingredientes Dinámicos ---
              const Text('Ingredientes', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ..._buildDynamicFields(_ingredientControllers, 'Ingrediente'),
              TextButton.icon(
                icon: const Icon(Icons.add),
                label: const Text('Añadir Ingrediente'),
                onPressed: () => setState(() => _ingredientControllers.add(TextEditingController())),
              ),
              const SizedBox(height: 24),
              // --- Pasos Dinámicos ---
              const Text('Pasos de Preparación', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ..._buildDynamicFields(_stepControllers, 'Paso'),
              TextButton.icon(
                icon: const Icon(Icons.add),
                label: const Text('Añadir Paso'),
                onPressed: () => setState(() => _stepControllers.add(TextEditingController())),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Función auxiliar para construir las listas de campos de texto
  List<Widget> _buildDynamicFields(List<TextEditingController> controllers, String hint) {
    return List<Widget>.generate(controllers.length, (index) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 4.0),
        child: Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: controllers[index],
                decoration: InputDecoration(labelText: '$hint ${index + 1}'),
              ),
            ),
            if (controllers.length > 1) // Solo muestra el botón de eliminar si hay más de un campo
              IconButton(
                icon: const Icon(Icons.remove_circle_outline, color: AppColors.destructive),
                onPressed: () => setState(() => controllers.removeAt(index)),
              ),
          ],
        ),
      );
    });
  }
}
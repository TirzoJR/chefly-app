import 'dart:io';
import 'package:chefly_app/models/recipe_model.dart';
import 'package:chefly_app/services/firestore_service.dart';
import 'package:chefly_app/theme/app_theme.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class AddRecipeScreen extends StatefulWidget {
  const AddRecipeScreen({super.key});

  @override
  State<AddRecipeScreen> createState() => _AddRecipeScreenState();
}

class _AddRecipeScreenState extends State<AddRecipeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firestoreService = FirestoreService();

  // Para la imagen
  XFile? _imageFile;
  final ImagePicker _picker = ImagePicker();

  // Controladores para los campos de texto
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
    // Limpia todos los controladores para liberar memoria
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

  // Función para que el usuario elija una imagen de su galería
  Future<void> _pickImage() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _imageFile = pickedFile;
      });
    }
  }

  // Función principal para guardar la receta
  Future<void> _saveRecipe() async {
    // 1. Valida que todos los campos del formulario estén correctos
    if (!_formKey.currentState!.validate()) {
      return;
    }
    // 2. Valida que se haya seleccionado una imagen
    if (_imageFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor, selecciona una imagen para la receta.')),
      );
      return;
    }

    setState(() => _isLoading = true);

    final User? currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) {
      setState(() => _isLoading = false);
      return;
    }

    // 3. Crea el objeto RecipeModel con todos los datos del formulario
    final newRecipe = RecipeModel(
      id: '', // Firestore generará el ID
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      category: _categoryController.text.trim(),
      difficulty: _difficulty,
      prepTime: int.tryParse(_prepTimeController.text.trim()) ?? 0,
      servings: int.tryParse(_servingsController.text.trim()) ?? 0,
      ingredients: _ingredientControllers
          .map((c) => c.text.trim())
          .where((s) => s.isNotEmpty) // Ignora campos vacíos
          .toList(),
      steps: _stepControllers
          .map((c) => c.text.trim())
          .where((s) => s.isNotEmpty) // Ignora campos vacíos
          .toList(),
      authorId: currentUser.uid,
      authorName: currentUser.displayName ?? 'Anónimo',
      imageUrl: '', // La URL real se genera en el servicio de Firestore
    );

    try {
      // 4. Llama al servicio para guardar la receta y la imagen en Firebase
      await _firestoreService.addRecipe(newRecipe, _imageFile!);
      if (mounted) {
        Navigator.of(context).pop(); // Regresa a la pantalla anterior si todo sale bien
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al guardar la receta: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text('Publicar Receta'),
        backgroundColor: AppColors.orange500,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: Center(
                  child: SizedBox(
                      width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white))),
            )
          else
            IconButton(
              icon: const Icon(Icons.check_rounded),
              onPressed: _saveRecipe,
              tooltip: 'Publicar',
            ),
        ],
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Theme.of(context).brightness == Brightness.light ? AppColors.orange50 : Colors.grey[850]!,
              Theme.of(context).brightness == Brightness.light ? AppColors.red50 : Colors.grey[900]!,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Container(
            padding: const EdgeInsets.all(24.0),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  GestureDetector(
                    onTap: _pickImage,
                    child: Container(
                      height: 200,
                      decoration: BoxDecoration(
                        color: Theme.of(context).brightness == Brightness.light ? Colors.grey[200] : Colors.grey[800],
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.gray300),
                      ),
                      child: _imageFile != null
                          ? ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.file(File(_imageFile!.path), fit: BoxFit.cover),
                      )
                          : const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.add_a_photo_outlined, size: 50, color: AppColors.gray500),
                          SizedBox(height: 8),
                          Text('Toca para seleccionar una imagen', style: TextStyle(color: AppColors.gray500))
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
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
                              .map((label) => DropdownMenuItem(value: label, child: Text(label)))
                              .toList(),
                          onChanged: (value) => setState(() => _difficulty = value!),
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
                  const Divider(),
                  const SizedBox(height: 16),
                  const Text('Ingredientes', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  ..._buildDynamicFields(_ingredientControllers, 'Ingrediente'),
                  TextButton.icon(
                    icon: const Icon(Icons.add_circle_outline),
                    label: const Text('Añadir Ingrediente'),
                    onPressed: () => setState(() => _ingredientControllers.add(TextEditingController())),
                  ),
                  const SizedBox(height: 24),
                  const Divider(),
                  const SizedBox(height: 16),
                  const Text('Pasos de Preparación', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  ..._buildDynamicFields(_stepControllers, 'Paso'),
                  TextButton.icon(
                    icon: const Icon(Icons.add_circle_outline),
                    label: const Text('Añadir Paso'),
                    onPressed: () => setState(() => _stepControllers.add(TextEditingController())),
                  ),
                ],
              ),
            ),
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
            if (controllers.length > 1)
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
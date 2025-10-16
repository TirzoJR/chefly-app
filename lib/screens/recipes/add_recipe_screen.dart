import 'dart:io';
import 'package:chefly_app/models/recipe_model.dart';
import 'package:chefly_app/models/user_model.dart';
import 'package:chefly_app/services/firestore_service.dart';
import 'package:chefly_app/theme/app_theme.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

class AddRecipeScreen extends StatefulWidget {
  final RecipeModel? recipe; // Si se pasa una receta, estamos en modo edición
  const AddRecipeScreen({super.key, this.recipe});

  @override
  State<AddRecipeScreen> createState() => _AddRecipeScreenState();
}

class _AddRecipeScreenState extends State<AddRecipeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firestoreService = FirestoreService();
  XFile? _imageFile;
  final ImagePicker _picker = ImagePicker();

  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  late TextEditingController _categoryController;
  late TextEditingController _prepTimeController;
  late int _servings;
  String _difficulty = 'Fácil';
  late List<TextEditingController> _ingredientControllers;
  late List<TextEditingController> _stepControllers;

  bool _isLoading = false;
  bool get isEditing => widget.recipe != null;

  @override
  void initState() {
    super.initState();
    final recipe = widget.recipe;
    // Si estamos editando, llenamos los campos con los datos existentes
    _titleController = TextEditingController(text: isEditing ? recipe!.title : '');
    _descriptionController = TextEditingController(text: isEditing ? recipe!.description : '');
    _categoryController = TextEditingController(text: isEditing ? recipe!.category : '');
    _prepTimeController = TextEditingController(text: isEditing ? recipe!.prepTime.toString() : '');
    _servings = isEditing ? recipe!.servings : 1;
    _difficulty = isEditing ? recipe!.difficulty : 'Fácil';

    _ingredientControllers = isEditing && recipe!.ingredients.isNotEmpty
        ? recipe.ingredients.map((i) => TextEditingController(text: i)).toList()
        : [TextEditingController()];
    _stepControllers = isEditing && recipe!.steps.isNotEmpty
        ? recipe.steps.map((s) => TextEditingController(text: s)).toList()
        : [TextEditingController()];
  }

  @override
  void dispose() {
    // Limpia todos los controladores para liberar memoria
    _titleController.dispose();
    _descriptionController.dispose();
    _categoryController.dispose();
    _prepTimeController.dispose();
    for (var c in _ingredientControllers) { c.dispose(); }
    for (var c in _stepControllers) { c.dispose(); }
    super.dispose();
  }

  Future<void> _pickImage() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) setState(() => _imageFile = pickedFile);
  }

  Future<void> _saveRecipe() async {
    if (!_formKey.currentState!.validate()) return;
    if (_imageFile == null && !isEditing) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Por favor, selecciona una imagen.')));
      return;
    }
    setState(() => _isLoading = true);

    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) {
      setState(() => _isLoading = false);
      return;
    }

    try {
      final userDoc = await FirebaseFirestore.instance.collection('users').doc(currentUser.uid).get();
      final userProfile = UserModel.fromFirestore(userDoc);
      final recipeData = RecipeModel(
        id: isEditing ? widget.recipe!.id : '',
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        category: _categoryController.text.trim(),
        difficulty: _difficulty,
        prepTime: int.tryParse(_prepTimeController.text.trim()) ?? 0,
        servings: _servings,
        ingredients: _ingredientControllers.map((c) => c.text.trim()).where((s) => s.isNotEmpty).toList(),
        steps: _stepControllers.map((c) => c.text.trim()).where((s) => s.isNotEmpty).toList(),
        authorId: currentUser.uid,
        authorName: userProfile.displayName,
        imageUrl: isEditing ? widget.recipe!.imageUrl : '',
        createdAt: isEditing ? widget.recipe!.createdAt : null,
      );

      if (isEditing) {
        await _firestoreService.updateRecipe(recipeData, _imageFile);
      } else {
        await _firestoreService.addRecipe(recipeData, _imageFile!);
      }
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error al guardar: $e')));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Text(isEditing ? 'Editar Receta' : 'Publicar Receta'),
        backgroundColor: AppColors.orange500,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          if (_isLoading)
            const Padding(padding: EdgeInsets.all(16.0), child: Center(child: SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white))))
          else
            IconButton(icon: const Icon(Icons.check_rounded), onPressed: _saveRecipe, tooltip: 'Guardar'),
        ],
      ),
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
                        color: Theme.of(context).inputDecorationTheme.fillColor,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.gray300),
                        image: _imageFile != null
                            ? DecorationImage(image: FileImage(File(_imageFile!.path)), fit: BoxFit.cover)
                            : (isEditing && widget.recipe!.imageUrl.isNotEmpty
                            ? DecorationImage(image: NetworkImage(widget.recipe!.imageUrl), fit: BoxFit.cover)
                            : null),
                      ),
                      child: (_imageFile == null && (!isEditing || widget.recipe!.imageUrl.isEmpty))
                          ? const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.add_a_photo_outlined, size: 50, color: AppColors.gray500),
                          SizedBox(height: 8),
                          Text('Toca para seleccionar una imagen', style: TextStyle(color: AppColors.gray500))
                        ],
                      )
                          : null,
                    ),
                  ),
                  const SizedBox(height: 24),
                  TextFormField(controller: _titleController, decoration: const InputDecoration(labelText: 'Título'), validator: (v) => v!.isEmpty ? 'Campo obligatorio' : null),
                  const SizedBox(height: 16),
                  TextFormField(controller: _descriptionController, decoration: const InputDecoration(labelText: 'Descripción'), maxLines: 3, validator: (v) => v!.isEmpty ? 'Campo obligatorio' : null),
                  const SizedBox(height: 16),
                  Row(children: [
                    Expanded(child: TextFormField(controller: _categoryController, decoration: const InputDecoration(labelText: 'Categoría'), validator: (v) => v!.isEmpty ? 'Campo obligatorio' : null)),
                    const SizedBox(width: 16),
                    Expanded(child: DropdownButtonFormField<String>(value: _difficulty, decoration: const InputDecoration(labelText: 'Dificultad'), items: ['Fácil', 'Media', 'Difícil'].map((l) => DropdownMenuItem(value: l, child: Text(l))).toList(), onChanged: (v) => setState(() => _difficulty = v!))),
                  ]),
                  const SizedBox(height: 16),
                  Row(children: [
                    Expanded(child: TextFormField(controller: _prepTimeController, decoration: const InputDecoration(labelText: 'Tiempo (min)'), keyboardType: TextInputType.number, inputFormatters: [FilteringTextInputFormatter.digitsOnly], validator: (v) => v!.isEmpty ? 'Campo obligatorio' : null)),
                    const SizedBox(width: 16),
                    Expanded(
                      child: DropdownButtonFormField<int>(
                        value: _servings,
                        decoration: const InputDecoration(labelText: 'Porciones'),
                        items: List.generate(24, (i) => i + 1).map((n) => DropdownMenuItem(value: n, child: Text(n.toString()))).toList(),
                        onChanged: (value) {
                          if (value != null) setState(() => _servings = value);
                        },
                      ),
                    ),
                  ]),
                  const Divider(height: 32),
                  const Text('Ingredientes', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  ..._buildDynamicFields(_ingredientControllers, 'Ingrediente'),
                  TextButton.icon(icon: const Icon(Icons.add_circle_outline), label: const Text('Añadir Ingrediente'), onPressed: () => setState(() => _ingredientControllers.add(TextEditingController()))),
                  const Divider(height: 32),
                  const Text('Pasos', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  ..._buildDynamicFields(_stepControllers, 'Paso'),
                  TextButton.icon(icon: const Icon(Icons.add_circle_outline), label: const Text('Añadir Paso'), onPressed: () => setState(() => _stepControllers.add(TextEditingController()))),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildDynamicFields(List<TextEditingController> controllers, String hint) {
    return List<Widget>.generate(controllers.length, (index) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 4.0),
        child: Row(children: [
          Expanded(child: TextFormField(controller: controllers[index], decoration: InputDecoration(labelText: '$hint ${index + 1}'))),
          if (controllers.length > 1) IconButton(icon: const Icon(Icons.remove_circle_outline, color: AppColors.destructive), onPressed: () => setState(() => controllers.removeAt(index))),
        ]),
      );
    });
  }
}
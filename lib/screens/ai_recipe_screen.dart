import 'package:chefly_app/services/ai_service.dart';
import 'package:chefly_app/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';

class AIRecipeScreen extends StatefulWidget {
  const AIRecipeScreen({super.key});

  @override
  State<AIRecipeScreen> createState() => _AIRecipeScreenState();
}

class _AIRecipeScreenState extends State<AIRecipeScreen> {
  final TextEditingController _ingredientsController = TextEditingController();
  final AIService _aiService = AIService();
  String _result = "";
  bool _isLoading = false;

  void _generateRecipe() async {
    // Validamos que haya escrito algo
    if (_ingredientsController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Por favor, escribe algunos ingredientes.")),
      );
      return;
    }

    // Ocultamos el teclado
    FocusScope.of(context).unfocus();

    setState(() {
      _isLoading = true;
      _result = ""; // Limpiamos el resultado anterior
    });


    final recipe = await _aiService.generateRecipe(_ingredientsController.text);

    if (mounted) {
      setState(() {
        _isLoading = false;
        _result = recipe;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Chef Inteligente "),
        backgroundColor: AppColors.orange500,
        foregroundColor: Colors.white,
      ),
      body: Container(
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              isDarkMode ? AppColors.backgroundDark : AppColors.orange50,
              isDarkMode ? AppColors.backgroundDark : AppColors.backgroundLight,
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                "¿Qué hay en tu cocina?",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              const Text(
                "Escribe los ingredientes que tienes (ej: pollo, arroz, tomate) y deja que la IA cree una receta para ti.",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 24),

              // Campo de texto
              TextField(
                controller: _ingredientsController,
                decoration: InputDecoration(
                  hintText: "Ej: Huevos, jamón, queso...",
                  filled: true,
                  fillColor: Theme.of(context).cardColor,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  prefixIcon: const Icon(Icons.kitchen, color: AppColors.orange500),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 16),

              // Botón de acción
              ElevatedButton.icon(
                onPressed: _isLoading ? null : _generateRecipe,
                icon: _isLoading
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Icon(Icons.auto_awesome),
                label: Text(_isLoading ? "El Chef está pensando..." : "Crear Receta Mágica"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.orange500,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),

              const SizedBox(height: 32),

              // Área de resultado
              if (_result.isNotEmpty)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))
                    ],
                  ),
                  // Usamos Markdown para que el texto se vea con formato
                  child: MarkdownBody(
                    data: _result,
                    styleSheet: MarkdownStyleSheet(
                      h2: const TextStyle(color: AppColors.orange500, fontSize: 22, fontWeight: FontWeight.bold),
                      h3: const TextStyle(color: AppColors.orange50, fontSize: 18, fontWeight: FontWeight.bold),
                      strong: const TextStyle(fontWeight: FontWeight.bold),
                      p: const TextStyle(fontSize: 16, height: 1.5),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
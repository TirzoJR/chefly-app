import 'package:google_generative_ai/google_generative_ai.dart';

class AIService {

  static const String GEMINI_API_KEY = "AIzaSyA4kwqvDsfx95ZK1S7xbLKox9JmToXTpro";

  late final GenerativeModel _model;

  AIService() {
    _model = GenerativeModel(
      model: "models/gemini-2.5-pro",
      apiKey: GEMINI_API_KEY,
    );
  }




  Future<String> generateRecipe(String ingredients) async {

  final prompt = '''
      Eres un chef experto y creativo. Un usuario tiene los siguientes ingredientes: $ingredients.
      
      Por favor, sugiere una receta detallada que pueda preparar con estos ingredientes (y algunos básicos de cocina como sal, aceite, agua).
      
      El formato debe ser claro y fácil de leer en Markdown:
      # [Título de la Receta]
      
      **Descripción:**
      [Breve descripción apetitosa]
      
      **Tiempo:** [Minutos] | **Dificultad:** [Fácil/Media/Difícil]
      
      **Ingredientes:**
      - [Lista]
      
      **Pasos:**
      1. [Paso 1]
      2. [Paso 2]
      
      **Consejo del Chef:**
      [Un tip extra]
    ''';

    try {
      final content = [Content.text(prompt)];
      final response = await _model.generateContent(content);
      return response.text ?? "Lo siento, no se me ocurre nada con esos ingredientes. ¡Intenta con otros!";
    } catch (e) {
      return "Hubo un error al consultar al Chef IA: $e";
    }
  }
}
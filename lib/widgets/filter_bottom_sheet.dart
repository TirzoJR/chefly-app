import 'package:chefly_app/providers/filter_provider.dart';
import 'package:chefly_app/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class FilterBottomSheet extends StatefulWidget {
  const FilterBottomSheet({super.key});

  @override
  State<FilterBottomSheet> createState() => _FilterBottomSheetState();
}

class _FilterBottomSheetState extends State<FilterBottomSheet> {
  late FilterOptions _tempFilters;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Clonamos los filtros activos del provider para poder modificarlos temporalmente
    _tempFilters = Provider.of<FilterProvider>(context, listen: false).activeFilters.copyWith();
  }

  @override
  Widget build(BuildContext context) {
    final filterProvider = Provider.of<FilterProvider>(context, listen: false);
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    // Listas dinámicas para las opciones de los Dropdowns
    final List<String> categories = filterProvider.availableCategories;
    final List<Map<String, String>> authors = filterProvider.availableAuthors;
    final List<int> prepTimes = [15, 30, 45, 60, 90, 120, 180]; // Ejemplo de tiempos
    final List<int> servingsOptions = List.generate(12, (index) => index + 1); // 1 a 12 porciones
    final List<double> minRatingOptions = [0.0, 3.0, 4.0, 4.5]; // Calificación mínima

    return Container(
      padding: EdgeInsets.only(top: 24, left: 24, right: 24, bottom: MediaQuery.of(context).viewInsets.bottom + 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Filtros y Ordenamiento', style: Theme.of(context).textTheme.headlineSmall),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // --- Dropdown para Ordenar por ---
          DropdownButtonFormField<String>(
            value: _tempFilters.sortBy,
            decoration: const InputDecoration(labelText: 'Ordenar por', hintText: 'Más reciente'),
            items: ['Más reciente', 'Mejor calificados']
                .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                .toList(),
            onChanged: (val) => setState(() => _tempFilters.sortBy = val!),
          ),
          const SizedBox(height: 16),

          // --- Dropdown para Autor (dinámico) ---
          DropdownButtonFormField<String>(
            value: _tempFilters.authorId,
            decoration: const InputDecoration(labelText: 'Autor', hintText: 'Todos los autores'),
            items: authors.map((author) {
              return DropdownMenuItem(
                value: author['id'] == 'Todos' ? null : author['id'], // 'Todos' mapea a null
                child: Text(author['name']!),
              );
            }).toList(),
            onChanged: (val) => setState(() => _tempFilters.authorId = val),
          ),
          const SizedBox(height: 16),

          // --- Dropdown para Categoría (dinámico) ---
          DropdownButtonFormField<String>(
            value: _tempFilters.category,
            decoration: const InputDecoration(labelText: 'Categoría', hintText: 'Todas las categorías'),
            items: categories.map((cat) {
              return DropdownMenuItem(
                value: cat == 'Todas' ? null : cat, // 'Todas' mapea a null
                child: Text(cat),
              );
            }).toList(),
            onChanged: (val) => setState(() => _tempFilters.category = val),
          ),
          const SizedBox(height: 16),

          // --- Dropdown para Dificultad ---
          DropdownButtonFormField<String>(
            value: _tempFilters.difficulty,
            decoration: const InputDecoration(labelText: 'Dificultad', hintText: 'Todas'),
            items: ['Fácil', 'Media', 'Difícil']
                .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                .toList(),
            onChanged: (val) => setState(() => _tempFilters.difficulty = val),
          ),
          const SizedBox(height: 16),

          // --- Dropdown para Tiempo máximo (minutos) ---
          DropdownButtonFormField<int>(
            value: _tempFilters.maxPrepTime,
            decoration: const InputDecoration(labelText: 'Tiempo máximo (minutos)', hintText: 'Cualquiera'),
            items: prepTimes.map((time) {
              return DropdownMenuItem(value: time, child: Text('< $time min'));
            }).toList(),
            onChanged: (val) => setState(() => _tempFilters.maxPrepTime = val),
          ),
          const SizedBox(height: 16),

          // --- Dropdown para Porciones ---
          DropdownButtonFormField<int>(
            value: _tempFilters.servings,
            decoration: const InputDecoration(labelText: 'Porciones', hintText: 'Cualquiera'),
            items: servingsOptions.map((s) {
              return DropdownMenuItem(value: s, child: Text('$s porciones'));
            }).toList(),
            onChanged: (val) => setState(() => _tempFilters.servings = val),
          ),
          const SizedBox(height: 16),

          // --- Dropdown para Calificación mínima ---
          DropdownButtonFormField<double>(
            value: _tempFilters.minRating,
            decoration: const InputDecoration(labelText: 'Calificación mínima', hintText: 'Cualquiera'),
            items: minRatingOptions.map((rating) {
              return DropdownMenuItem(value: rating, child: Text(rating == 0.0 ? 'Cualquiera' : '$rating estrellas o más'));
            }).toList(),
            onChanged: (val) => setState(() => _tempFilters.minRating = val ?? 0.0),
          ),
          const SizedBox(height: 24),

          // --- Botón de Aplicar Filtros ---
          ElevatedButton(
            onPressed: () {
              filterProvider.updateFilters(_tempFilters); // Aplica los filtros
              Navigator.of(context).pop();
            },
            child: const Text('Aplicar Filtros'),
          ),
          const SizedBox(height: 8),

          // --- Botón de Limpiar Filtros (solo si hay filtros activos) ---
          if (filterProvider.isFilterActive)
            OutlinedButton(
              onPressed: () {
                filterProvider.clearFilters(); // Limpia todos los filtros
                Navigator.of(context).pop();
              },
              child: const Text('Limpiar todos los filtros'),
            ),
        ],
      ),
    );
  }
}
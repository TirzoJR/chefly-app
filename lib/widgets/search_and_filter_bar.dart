import 'package:chefly_app/providers/filter_provider.dart';
import 'package:chefly_app/theme/app_theme.dart';
import 'package:chefly_app/widgets/filter_bottom_sheet.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class SearchAndFilterBar extends StatelessWidget {
  final ValueChanged<String> onSearchChanged;

  const SearchAndFilterBar({super.key, required this.onSearchChanged});

  @override
  Widget build(BuildContext context) {
    final filterProvider = Provider.of<FilterProvider>(context);
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16.0, 16.0, 16.0, 8.0),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              onChanged: onSearchChanged,
              decoration: InputDecoration(
                hintText: 'Buscar recetas...',
                prefixIcon: const Icon(Icons.search),
                contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.0),
                  borderSide: BorderSide.none,
                ),
                filled: true,
              ),
            ),
          ),
          const SizedBox(width: 12),
          // --- CAMBIO AQUÍ: Icon Button sin 'filled' style por defecto,
          // --- con color de fondo explícito y sin 'side' si está seleccionado
          IconButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: isDarkMode ? AppColors.surfaceDark : Theme.of(context).colorScheme.surface,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              // Aseguramos un borde visible si no hay filtros activos para mejor contraste
              side: filterProvider.isFilterActive
                  ? BorderSide.none // Sin borde si está activo (badge ya lo indica)
                  : BorderSide(color: isDarkMode ? AppColors.gray500 : AppColors.gray300),
            ),
            // El icono de Badge seguirá indicando si hay filtros activos
            icon: Badge(
              isLabelVisible: filterProvider.isFilterActive,
              backgroundColor: AppColors.orange500, // Color del punto de notificación
              child: const Icon(Icons.filter_list), // El icono correcto de filtros
            ),
            onPressed: () {
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                builder: (context) => const FilterBottomSheet(),
              );
            },
            tooltip: 'Filtros y Ordenamiento',
          ),
        ],
      ),
    );
  }
}
import 'package:chefly_app/providers/filter_provider.dart';
import 'package:chefly_app/theme/app_theme.dart';
import 'package:chefly_app/widgets/filter_bottom_sheet.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class SearchAndFilterBar extends StatelessWidget {
  // --- CAMBIO AQUÍ: Acepta un TextEditingController ---
  final TextEditingController controller;
  final ValueChanged<String> onSearchChanged;

  const SearchAndFilterBar({
    super.key,
    required this.controller,
    required this.onSearchChanged,
  });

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
              // --- CAMBIO AQUÍ: Usa el controlador ---
              controller: controller,
              onChanged: onSearchChanged,
              decoration: const InputDecoration(
                hintText: 'Buscar por título o ingrediente...',
                prefixIcon: Icon(Icons.search),
                contentPadding: EdgeInsets.symmetric(vertical: 0, horizontal: 16),
              ),
            ),
          ),
          const SizedBox(width: 12),
          IconButton(
            style: IconButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.surface,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              side: filterProvider.isFilterActive
                  ? BorderSide.none
                  : BorderSide(color: isDarkMode ? AppColors.gray500 : AppColors.gray300),
            ),
            icon: Badge(
              isLabelVisible: filterProvider.isFilterActive,
              backgroundColor: AppColors.orange500,
              child: const Icon(Icons.filter_list),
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
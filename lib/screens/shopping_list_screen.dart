import 'package:chefly_app/services/local_storage_service.dart';
import 'package:chefly_app/theme/app_theme.dart'; // Importa tus colores
import 'package:flutter/material.dart';

class ShoppingListScreen extends StatefulWidget {
  const ShoppingListScreen({super.key});

  @override
  State<ShoppingListScreen> createState() => _ShoppingListScreenState();
}

class _ShoppingListScreenState extends State<ShoppingListScreen> {
  final LocalStorageService _localStorageService = LocalStorageService();
  late Future<List<String>> _shoppingListFuture;

  @override
  void initState() {
    super.initState();
    _loadList();
  }

  void _loadList() {
    setState(() {
      _shoppingListFuture = _localStorageService.getShoppingList();
    });
  }

  void _removeItem(String item) async {
    await _localStorageService.removeFromShoppingList(item);
    _loadList(); // Recarga la lista para reflejar el cambio
  }

  void _clearList() async {
    // Diálogo de confirmación
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirmar'),
        content: const Text('¿Estás seguro de que quieres limpiar toda la lista?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancelar')),
          TextButton(
            onPressed: () async {
              Navigator.of(ctx).pop();
              await _localStorageService.clearShoppingList();
              _loadList(); // Recarga la lista
            },
            child: const Text('Limpiar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent, // Hacemos el fondo transparente
      appBar: AppBar(
        title: const Text('🛒 Lista de Compras'),
        backgroundColor: AppColors.orange500, // Color naranja consistente
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_sweep_outlined),
            onPressed: _clearList,
            tooltip: 'Limpiar toda la lista',
          )
        ],
      ),
      // --- AÑADIMOS EL FONDO DEGRADADO ---
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Theme.of(context).brightness == Brightness.light ? AppColors.orange50 : AppColors.backgroundDark,
              Theme.of(context).brightness == Brightness.light ? AppColors.red50 : AppColors.backgroundDark.withBlue(40),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: FutureBuilder<List<String>>(
          future: _shoppingListFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return const Center(child: Text('Error al cargar la lista.'));
            }
            if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return const Center(child: Text('Tu lista de compras está vacía.'));
            }
            final items = snapshot.data!;
            return ListView.builder(
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  child: ListTile(
                    title: Text(item, style: TextStyle(decoration: TextDecoration.none)),
                    trailing: IconButton(
                      icon: const Icon(Icons.check_circle_outline, color: Colors.green),
                      onPressed: () => _removeItem(item),
                      tooltip: 'Marcar como comprado',
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
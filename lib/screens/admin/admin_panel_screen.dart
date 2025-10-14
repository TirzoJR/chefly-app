import 'package:chefly_app/screens/admin/manage_requests_screen.dart';
import 'package:chefly_app/theme/app_theme.dart';
import 'package:flutter/material.dart';

class AdminPanelScreen extends StatelessWidget {
  const AdminPanelScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('👑 Panel de Administrador'),
        backgroundColor: AppColors.orange500,
        foregroundColor: Colors.white,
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
        child: ListView(
          padding: const EdgeInsets.all(8.0),
          children: [
            Card(
              elevation: 2,
              child: ListTile(
                leading: const Icon(Icons.rule_folder_outlined, color: AppColors.orange500),
                title: const Text('Gestionar Solicitudes'),
                subtitle: const Text('Aprobar o rechazar peticiones'),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const ManageRequestsScreen()),
                  );
                },
              ),
            ),
            // Aquí puedes añadir más opciones para el admin en el futuro
          ],
        ),
      ),
    );
  }
}
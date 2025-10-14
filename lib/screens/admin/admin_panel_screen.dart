import 'package:chefly_app/screens/admin/manage_requests_screen.dart';
import 'package:flutter/material.dart';

class AdminPanelScreen extends StatelessWidget {
  const AdminPanelScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('👑 Panel de Administrador'),
      ),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.rule_folder_outlined),
            title: const Text('Gestionar Solicitudes de Colaborador'),
            subtitle: const Text('Aprobar o rechazar nuevas solicitudes'),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ManageRequestsScreen()),
              );
            },
          ),
          // Aquí puedes añadir más opciones para el admin en el futuro
        ],
      ),
    );
  }
}
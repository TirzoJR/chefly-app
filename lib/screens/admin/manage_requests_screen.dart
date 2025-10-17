import 'package:chefly_app/models/user_model.dart';
import 'package:chefly_app/services/firestore_service.dart';
import 'package:chefly_app/theme/app_theme.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // Importa Firestore para usar Timestamp
import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // Importa intl para formatear la fecha

class ManageRequestsScreen extends StatelessWidget {
  const ManageRequestsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final FirestoreService firestoreService = FirestoreService();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Solicitudes Pendientes'),
        backgroundColor: AppColors.orange500,
        foregroundColor: Colors.white,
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
        child: StreamBuilder<List<UserModel>>(
          stream: firestoreService.getPendingCollaboratorRequests(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return const Center(
                  child:
                  Text('¡Todo al día! No hay solicitudes pendientes.'));
            }
            final requests = snapshot.data!;
            return ListView.builder(
              padding: const EdgeInsets.all(8.0),
              itemCount: requests.length,
              itemBuilder: (context, index) {
                final user = requests[index];
                final requestDetails = user.roleRequest!;

                // --- CORRECCIÓN AQUÍ ---
                // Leemos el campo 'requestedAt' y lo manejamos de forma segura
                final Timestamp? timestamp = requestDetails['requestedAt'];
                final String requestedDate = timestamp != null
                    ? DateFormat('d \'de\' MMMM \'de\' yyyy', 'es_MX').format(timestamp.toDate())
                    : 'Fecha no disponible';

                return Card(
                  elevation: 2,
                  child: ExpansionTile(
                    title: Text(user.displayName),
                    subtitle: Text(user.email),
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildDetailRow('Domina:', requestDetails['knowledge']),
                            _buildDetailRow('Razón:', requestDetails['reason']),
                            _buildDetailRow('Experiencia:', requestDetails['experience']),
                            _buildDetailRow('Solicitado:', requestedDate), // Mostramos la fecha formateada
                            const SizedBox(height: 16),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                TextButton.icon(
                                  icon: const Icon(Icons.cancel_outlined, color: Colors.red),
                                  label: const Text('Rechazar', style: TextStyle(color: Colors.red)),
                                  onPressed: () => firestoreService.rejectCollaborator(user.uid),
                                ),
                                const SizedBox(width: 8),
                                ElevatedButton.icon(
                                  icon: const Icon(Icons.check_circle_outline, color: Colors.white),
                                  label: const Text('Aprobar'),
                                  style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.green,
                                      foregroundColor: Colors.white
                                  ),
                                  onPressed: () => firestoreService.approveCollaborator(user.uid),
                                ),
                              ],
                            ),
                          ],
                        ),
                      )
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildDetailRow(String title, String? value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Text.rich(
        TextSpan(
          text: '$title ',
          style: const TextStyle(fontWeight: FontWeight.bold),
          children: [
            TextSpan(
              text: value ?? 'No especificado',
              style: const TextStyle(fontWeight: FontWeight.normal),
            ),
          ],
        ),
      ),
    );
  }
}
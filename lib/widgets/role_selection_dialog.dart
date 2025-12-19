import 'package:flutter/material.dart';

class RoleSelectionDialog extends StatelessWidget {
  const RoleSelectionDialog({super.key});

  @override
  Widget build(BuildContext context) {

    return AlertDialog(
      title: const Text('Elige tu Rol'),
      content: const Text(
          '¿Cómo quieres usar Chefly? Puedes ser un colaborador y compartir tus recetas, o un usuario para descubrirlas.'),

      actions: <Widget>[
        // Botón para seleccionar 'Usuario'
        TextButton(
          child: const Text('Usuario'),
          onPressed: () {

            Navigator.of(context).pop('user');
          },
        ),
        // Botón para seleccionar 'Colaborador'
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.orange, // Un color para destacarlo
            foregroundColor: Colors.white,
          ),
          child: const Text('Colaborador'),
          onPressed: () {

            Navigator.of(context).pop('collaborator');
          },
        ),
      ],
    );
  }
}

import 'package:chefly_app/services/firestore_service.dart';
import 'package:flutter/material.dart';

class RequestCollaboratorDialog extends StatefulWidget {
  final String userId;
  const RequestCollaboratorDialog({super.key, required this.userId});

  @override
  State<RequestCollaboratorDialog> createState() =>
      _RequestCollaboratorDialogState();
}

class _RequestCollaboratorDialogState extends State<RequestCollaboratorDialog> {
  final _formKey = GlobalKey<FormState>();
  final _knowledgeController = TextEditingController();
  final _reasonController = TextEditingController();
  final _experienceController = TextEditingController();
  final _firestoreService = FirestoreService();
  bool _isLoading = false;

  @override
  void dispose() {
    _knowledgeController.dispose();
    _reasonController.dispose();
    _experienceController.dispose();
    super.dispose();
  }

  void _submitRequest() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      await _firestoreService.requestCollaboratorRole(
        widget.userId,
        _knowledgeController.text,
        _reasonController.text,
        _experienceController.text,
      );
      if (mounted) {
        Navigator.of(context).pop(true); // Devuelve 'true' para indicar éxito
      }
    } catch (e) {
      if (mounted) {
        Navigator.of(context).pop(false); // Devuelve 'false' en caso de error
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Solicitar ser Colaborador'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                  'Cuéntanos un poco más sobre ti para que los administradores puedan revisar tu perfil.'),
              const SizedBox(height: 16),
              TextFormField(
                controller: _knowledgeController,
                decoration: const InputDecoration(
                    labelText: '¿Qué tipo de cocina dominas?'),
                validator: (v) => v!.isEmpty ? 'Campo obligatorio' : null,
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _reasonController,
                decoration: const InputDecoration(
                    labelText: '¿Por qué quieres colaborar?'),
                validator: (v) => v!.isEmpty ? 'Campo obligatorio' : null,
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _experienceController,
                decoration: const InputDecoration(
                    labelText: '¿Cuánto tiempo llevas cocinando?'),
                validator: (v) => v!.isEmpty ? 'Campo obligatorio' : null,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: _isLoading ? null : _submitRequest,
          child: _isLoading
              ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2))
              : const Text('Enviar Solicitud'),
        ),
      ],
    );
  }
}
import 'package:chefly_app/services/auth_service.dart';
import 'package:chefly_app/theme/app_theme.dart';
import 'package:flutter/material.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final AuthService _authService = AuthService();
  bool _isLoading = false;
  bool _isPasswordVisible = false;

  // --- FUNCIÓN _register CON MENSAJES DE DEPURACIÓN ---
  void _register() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isLoading = true);
    print("REGISTER: Botón presionado. Iniciando registro...");

    final userCredential = await _authService.registerWithEmailAndPassword(
      _emailController.text.trim(),
      _passwordController.text.trim(),
      _nameController.text.trim(),
      'user', // Rol por defecto
    );

    if (!mounted) return;

    if (userCredential != null) {
      print("REGISTER: ¡Registro en AuthService fue EXITOSO! Usuario UID: ${userCredential.user?.uid}");
      print("REGISTER: Navegando fuera de la pantalla de registro...");
      // Esta línea es crucial para que AuthGate tome el control.
      Navigator.of(context).popUntil((route) => route.isFirst);
    } else {
      print("REGISTER: *** Registro en AuthService FALLÓ. ***");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text(
                'Error en el registro. El correo podría ya estar en uso.')),
      );
      setState(() => _isLoading = false);
    }
  }

  // El resto del archivo es el mismo...
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [AppColors.orange50, AppColors.red50],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Ocultamos el formulario si está cargando para evitar clics accidentales
                  if (!_isLoading)
                    Container(
                      padding: const EdgeInsets.all(24.0),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surface,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 15,
                            offset: const Offset(0, 5),
                          )
                        ],
                      ),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: const BoxDecoration(
                                color: AppColors.orange500,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.restaurant_menu,
                                  color: Colors.white, size: 32),
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              'Crear Cuenta',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                  fontSize: 24, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Únete a nuestra comunidad',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                  fontSize: 16, color: AppColors.gray500),
                            ),
                            const SizedBox(height: 32),
                            TextFormField(
                              controller: _nameController,
                              decoration: const InputDecoration(
                                  labelText: 'Nombre completo'),
                              validator: (value) => value!.isEmpty
                                  ? 'Por favor, ingresa tu nombre'
                                  : null,
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _emailController,
                              decoration: const InputDecoration(
                                  labelText: 'Correo electrónico'),
                              keyboardType: TextInputType.emailAddress,
                              validator: (value) =>
                              value!.isEmpty || !value.contains('@')
                                  ? 'Ingresa un correo válido'
                                  : null,
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _passwordController,
                              obscureText: !_isPasswordVisible,
                              decoration: InputDecoration(
                                labelText: 'Contraseña',
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    _isPasswordVisible
                                        ? Icons.visibility_off
                                        : Icons.visibility,
                                    color: AppColors.gray500,
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      _isPasswordVisible = !_isPasswordVisible;
                                    });
                                  },
                                ),
                              ),
                              validator: (value) => value!.length < 6
                                  ? 'La contraseña debe tener al menos 6 caracteres'
                                  : null,
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _confirmPasswordController,
                              obscureText: !_isPasswordVisible,
                              decoration: const InputDecoration(
                                  labelText: 'Confirmar contraseña'),
                              validator: (value) {
                                if (value != _passwordController.text) {
                                  return 'Las contraseñas no coinciden';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 24),
                            ElevatedButton(
                              onPressed: _register,
                              child: const Text('Crear Cuenta'),
                            ),
                            const SizedBox(height: 24),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text("¿Ya tienes cuenta?",
                                    style:
                                    TextStyle(color: AppColors.gray500)),
                                TextButton(
                                  onPressed: () {
                                    Navigator.pop(context);
                                  },
                                  child: const Text('Inicia sesión'),
                                ),
                              ],
                            )
                          ],
                        ),
                      ),
                    ),
                  // El loader se muestra encima de todo si _isLoading es true
                  if (_isLoading) const CircularProgressIndicator(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

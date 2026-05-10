// Pantalla de inicio de sesion y registro
// Usa Firebase Auth para autenticar al usuario

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import '../providers/app_provider.dart';
import '../theme/app_theme.dart';
import '../services/usage_monitor_service.dart';
import '../services/background_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _authService = AuthService();
  final _nombreController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _modoRegistro = false;
  bool _cargando = false;
  String? _error;

  @override
  void dispose() {
    _nombreController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _enviar() async {
    final nombre = _nombreController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      setState(() => _error = 'Completa todos los campos');
      return;
    }

    setState(() {
      _cargando = true;
      _error = null;
    });

    try {
      if (_modoRegistro) {
        if (nombre.isEmpty) {
          setState(() => _error = 'Ingresa tu nombre');
          return;
        }
        final usuario = await _authService.registrar(
          nombre: nombre,
          email: email,
          password: password,
        );
        if (usuario != null && mounted) {
          await context
              .read<AppProvider>()
              .inicializarUsuario(usuario.uid);

          // Activa el monitoreo en segundo plano si ya tiene el permiso
          if (await UsageMonitorService.tienePermiso()) {
            await BackgroundService.registrarTareaPeriodica();
          }
        }
      } else {
        final usuario = await _authService.iniciarSesion(
          email: email,
          password: password,
        );
        if (usuario != null && mounted) {
          await context
              .read<AppProvider>()
              .inicializarUsuario(usuario.uid);

          // Activa el monitoreo en segundo plano si ya tiene el permiso
          if (await UsageMonitorService.tienePermiso()) {
            await BackgroundService.registrarTareaPeriodica();
          }
        }
      }
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 60),
              // Logo y nombre de la app
              const Center(
                child: Text('🌱', style: TextStyle(fontSize: 72)),
              ),
              const SizedBox(height: 16),
              const Center(
                child: Text(
                  'FocusTrack',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ),
              const Center(
                child: Text(
                  'Tu entrenador personal de productividad',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppTheme.textMuted,
                  ),
                ),
              ),
              const SizedBox(height: 56),
              // Formulario
              if (_modoRegistro) ...[
                TextField(
                  controller: _nombreController,
                  decoration: const InputDecoration(
                    hintText: 'Tu nombre',
                  ),
                  style: const TextStyle(color: AppTheme.textPrimary),
                ),
                const SizedBox(height: 12),
              ],
              TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  hintText: 'Correo electronico',
                ),
                style: const TextStyle(color: AppTheme.textPrimary),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _passwordController,
                obscureText: true,
                decoration: const InputDecoration(
                  hintText: 'Contrasena',
                ),
                style: const TextStyle(color: AppTheme.textPrimary),
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(
                  _error!,
                  style: const TextStyle(
                    color: AppTheme.colorDanger,
                    fontSize: 13,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _cargando ? null : _enviar,
                child: _cargando
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : Text(
                        _modoRegistro ? 'Crear cuenta' : 'Iniciar sesion',
                      ),
              ),
              const SizedBox(height: 16),
              // Cambiar entre modo login y registro
              TextButton(
                onPressed: () {
                  setState(() {
                    _modoRegistro = !_modoRegistro;
                    _error = null;
                  });
                },
                child: Text(
                  _modoRegistro
                      ? 'Ya tengo cuenta — Iniciar sesion'
                      : 'No tengo cuenta — Registrarme',
                  style: const TextStyle(
                    color: AppTheme.accentPurpleLight,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

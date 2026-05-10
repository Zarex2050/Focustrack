// Punto de entrada de la aplicacion FocusTrack
// Inicializa Firebase, configura Provider y escucha el estado de autenticacion

import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';
import 'theme/app_theme.dart';
import 'providers/app_provider.dart';
import 'providers/timer_provider.dart';
import 'screens/login_screen.dart';
import 'screens/main_scaffold.dart';
import 'services/background_service.dart';
import 'services/notification_service.dart';

void main() async {
  // Asegura que Flutter este listo antes de inicializar Firebase
  WidgetsFlutterBinding.ensureInitialized();

  // Inicializa Firebase con la configuracion generada por FlutterFire CLI
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Inicializa WorkManager para tareas en segundo plano
  await BackgroundService.inicializar();

  // Inicializa el plugin de notificaciones locales y solicita permiso
  await NotificationService.inicializar();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppProvider()),
        ChangeNotifierProvider(create: (_) => TimerProvider()),
      ],
      child: const FocusTrackApp(),
    ),
  );
}

class FocusTrackApp extends StatelessWidget {
  const FocusTrackApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FocusTrack',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      // StreamBuilder escucha cambios en la sesion del usuario
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          // Mientras Firebase verifica la sesion muestra una pantalla de carga
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const _PantallaCarga();
          }

          // Si hay un usuario autenticado, lo inicializa y muestra la app
          if (snapshot.hasData && snapshot.data != null) {
            final uid = snapshot.data!.uid;
            final provider = context.read<AppProvider>();

            // Solo inicializa si el proveedor no tiene datos del usuario
            if (provider.usuario == null) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                provider.inicializarUsuario(uid);
              });
            }

            return const MainScaffold();
          }

          // Si no hay sesion activa, muestra la pantalla de login
          return const LoginScreen();
        },
      ),
    );
  }
}

// Pantalla de carga mientras Firebase verifica la autenticacion
class _PantallaCarga extends StatelessWidget {
  const _PantallaCarga();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppTheme.bgPrimary,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('🌱', style: TextStyle(fontSize: 64)),
            SizedBox(height: 16),
            Text(
              'FocusTrack',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
              ),
            ),
            SizedBox(height: 32),
            CircularProgressIndicator(
              color: AppTheme.accentPurple,
              strokeWidth: 2,
            ),
          ],
        ),
      ),
    );
  }
}
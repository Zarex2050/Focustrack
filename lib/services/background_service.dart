// Servicio de trabajo en segundo plano
// Usa WorkManager para ejecutar tareas periodicas sin que la app este abierta
// Se ejecuta cada 15 minutos para registrar el uso de apps automaticamente

import 'package:workmanager/workmanager.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:uuid/uuid.dart';
import '../firebase_options.dart';
import '../models/activity_model.dart';
import '../services/usage_monitor_service.dart';
import '../services/firestore_service.dart';
import '../services/gamification_service.dart';

// Nombre unico de la tarea periodica
const String tareaMonitoreoUso = 'monitoreo_uso_apps';

// Callback que ejecuta WorkManager en segundo plano
// Esta funcion corre en un isolate separado de Flutter
@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    try {
      // Inicializa Firebase en el isolate de segundo plano
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );

      // Verifica que haya un usuario autenticado
      final usuario = FirebaseAuth.instance.currentUser;
      if (usuario == null) return true;

      // Verifica que el permiso de uso siga concedido
      final tienePermiso = await UsageMonitorService.tienePermiso();
      if (!tienePermiso) return true;

      // Obtiene el uso de apps desde el ultimo chequeo
      final usoDetectado =
      await UsageMonitorService.obtenerUsoDesdeUltimoChequeo();

      if (usoDetectado.isEmpty) return true;

      final firestoreService = FirestoreService();
      const uuid = Uuid();

      // Obtiene el usuario actual de Firestore para actualizar su XP
      var usuarioModel = await firestoreService.obtenerUsuario(usuario.uid);
      if (usuarioModel == null) return true;

      // Registra cada actividad detectada automaticamente
      for (final uso in usoDetectado) {
        final tipo = uso['tipo'] as TipoActividad;
        final minutos = uso['minutos'] as int;
        final nombre = uso['nombre'] as String;

        final xpGanado = GamificationService.calcularXP(tipo, minutos);

        final actividad = ActivityModel(
          id: uuid.v4(),
          nombre: '$nombre (automatico)',
          tipo: tipo,
          minutos: minutos,
          xpGanado: xpGanado,
          fecha: DateTime.now(),
          uidUsuario: usuario.uid,
        );

        await firestoreService.guardarActividad(actividad);

        // Actualiza el XP del usuario si gano puntos
        if (xpGanado > 0) {
          usuarioModel = GamificationService.aplicarXP(usuarioModel!, xpGanado);

          // Actualiza los minutos del dia
          if (tipo == TipoActividad.distraccion) {
            usuarioModel = usuarioModel.copyWith(
              minutosDistraccionHoy:
              usuarioModel.minutosDistraccionHoy + minutos,
            );
          } else {
            usuarioModel = usuarioModel.copyWith(
              minutosProductivosHoy:
              usuarioModel.minutosProductivosHoy + minutos,
            );
          }
        }
      }

      // Guarda el estado actualizado del usuario en Firestore
      await firestoreService.guardarUsuario(usuarioModel!);

      return true;
    } catch (e) {
      // Si hay un error no critico, retorna true para no reintentar
      return true;
    }
  });
}

class BackgroundService {
  // Inicializa WorkManager con el dispatcher de tareas
  static Future<void> inicializar() async {
    await Workmanager().initialize(
      callbackDispatcher,
      isInDebugMode: false, // Cambia a true para ver logs de depuracion
    );
  }

  // Registra la tarea periodica de monitoreo
  // Se ejecuta cada 15 minutos (el minimo permitido por Android)
  static Future<void> registrarTareaPeriodica() async {
    await Workmanager().registerPeriodicTask(
      tareaMonitoreoUso,
      tareaMonitoreoUso,
      frequency: const Duration(minutes: 15),
      constraints: Constraints(
        networkType: NetworkType.connected, // Requiere conexion para Firestore
        requiresBatteryNotLow: false,
        requiresCharging: false,
        requiresDeviceIdle: false,
        requiresStorageNotLow: false,
      ),
      existingWorkPolicy: ExistingWorkPolicy.replace,
    );
  }

  // Cancela la tarea de monitoreo si el usuario desactiva la funcion
  static Future<void> cancelarTareaPeriodica() async {
    await Workmanager().cancelByUniqueName(tareaMonitoreoUso);
  }

  // Ejecuta la tarea de monitoreo una vez de inmediato (para pruebas)
  static Future<void> ejecutarAhora() async {
    await Workmanager().registerOneOffTask(
      '${tareaMonitoreoUso}_ahora',
      tareaMonitoreoUso,
    );
  }
}
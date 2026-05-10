// Servicio de notificaciones locales
// Avisa cuando termina el temporizador aunque la app este en segundo plano.
// Limitacion: depende de que el proceso de Flutter siga vivo (la mayoria
// de telefonos mantienen la app por varios minutos despues de minimizarla).

import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static const String _canalIdTimer = 'timer_focustrack';
  static const int _idNotificacionTimer = 1001;

  static bool _inicializado = false;

  // Inicializa el plugin y crea el canal de Android
  static Future<void> inicializar() async {
    if (_inicializado) return;

    const settingsAndroid = AndroidInitializationSettings('@mipmap/ic_launcher');
    const settings = InitializationSettings(android: settingsAndroid);

    await _plugin.initialize(settings);

    // Canal de notificaciones del temporizador (Android 8+)
    final androidImpl =
        _plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    await androidImpl?.createNotificationChannel(
      const AndroidNotificationChannel(
        _canalIdTimer,
        'Temporizador',
        description: 'Avisa cuando termina una sesion de estudio',
        importance: Importance.high,
      ),
    );

    // Permiso POST_NOTIFICATIONS (Android 13+)
    await androidImpl?.requestNotificationsPermission();

    _inicializado = true;
  }

  // Muestra la notificacion de fin de sesion
  static Future<void> mostrarFinTemporizador({
    required String nombreTarea,
    required int minutosProductivos,
    required int minutosDistraccion,
  }) async {
    if (!_inicializado) await inicializar();

    final cuerpo = minutosDistraccion > 0
        ? '$minutosProductivos min productivos, $minutosDistraccion de distraccion'
        : '$minutosProductivos min productivos. Buen trabajo.';

    const detallesAndroid = AndroidNotificationDetails(
      _canalIdTimer,
      'Temporizador',
      channelDescription: 'Avisa cuando termina una sesion de estudio',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
    );

    await _plugin.show(
      _idNotificacionTimer,
      'Sesion completada: $nombreTarea',
      cuerpo,
      const NotificationDetails(android: detallesAndroid),
    );
  }

  // Cancela la notificacion del temporizador (si la sesion se cancela)
  static Future<void> cancelarTimer() async {
    await _plugin.cancel(_idNotificacionTimer);
  }
}

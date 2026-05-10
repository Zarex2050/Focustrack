// Proveedor del temporizador de sesion
// Detecta cuando la app va a segundo plano y cuenta ese tiempo como distraccion
// Usa WidgetsBindingObserver sin necesitar permisos especiales

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/timer_session_model.dart';
import '../models/activity_model.dart';
import '../models/user_model.dart';
import '../services/firestore_service.dart';
import '../services/gamification_service.dart';
import '../services/notification_service.dart';

class TimerProvider extends ChangeNotifier with WidgetsBindingObserver {
  final FirestoreService _firestoreService = FirestoreService();
  final _uuid = const Uuid();

  TimerSession? _sesionActiva;
  Timer? _ticker;
  DateTime? _momentoSalidaApp;

  // Uid del usuario dueño de la sesion activa, necesario para auto-guardar
  // si el temporizador expira y el usuario no toca "Guardar y continuar"
  String? _uidSesion;
  // Marca si la sesion ya se persistio en Firestore (evita doble guardado)
  bool _sesionGuardada = false;
  // Completer para que confirmarResultados espere si el auto-guardado
  // todavia esta en curso (evita race de doble escritura)
  Completer<void>? _autoGuardadoCompleter;

  // Callbacks para notificar a la pantalla de resultados
  Function(TimerSession)? onSesionCompletada;
  Function(TimerSession)? onSesionCancelada;

  TimerSession? get sesionActiva => _sesionActiva;
  bool get hayTemporizadorActivo => _sesionActiva != null;

  TimerProvider() {
    // Registra el observer para detectar cambios de ciclo de vida
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _ticker?.cancel();
    super.dispose();
  }

  // Detecta cuando la app va a segundo plano o regresa al frente
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_sesionActiva == null) return;

    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.hidden) {
      // El usuario salio de la app, registra el momento
      _momentoSalidaApp = DateTime.now();
    } else if (state == AppLifecycleState.resumed) {
      // El usuario regreso, suma el tiempo afuera como distraccion.
      // No tocamos minutosProductivos: se calcula al cierre como
      // tiempo transcurrido menos distraccion.
      if (_momentoSalidaApp != null) {
        final minutosAfuera =
            DateTime.now().difference(_momentoSalidaApp!).inSeconds ~/ 60;
        if (minutosAfuera > 0) {
          _sesionActiva!.minutosDistraccion += minutosAfuera;
        }
        _momentoSalidaApp = null;
        notifyListeners();
      }
    }
  }

  // Inicia una nueva sesion de temporizador
  void iniciarSesion({
    required String uidUsuario,
    required String nombre,
    required TipoActividad tipo,
    required int duracionMinutos,
  }) {
    if (_sesionActiva != null) return;

    _uidSesion = uidUsuario;
    _sesionGuardada = false;
    _sesionActiva = TimerSession(
      id: _uuid.v4(),
      nombre: nombre,
      tipo: tipo,
      duracionPlanificadaMinutos: duracionMinutos,
      inicio: DateTime.now(),
      // Arranca en 0 — el valor real se computa al terminar/cancelar
      minutosProductivos: 0,
    );

    // Ticker que actualiza la UI cada segundo
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_sesionActiva == null) return;

      // Verifica si el temporizador termino
      if (_sesionActiva!.haTerminado) {
        _completarSesion();
      } else {
        notifyListeners();
      }
    });

    notifyListeners();
  }

  // Cancela la sesion y guarda el tiempo acumulado hasta ahora
  Future<void> cancelarSesion(UserModel usuario) async {
    if (_sesionActiva == null) return;

    _ticker?.cancel();
    await NotificationService.cancelarTimer();
    _sesionActiva!.estado = EstadoSesion.cancelada;

    // Calcula cuanto tiempo productivo real lleva
    final transcurridos = DateTime.now()
        .difference(_sesionActiva!.inicio)
        .inMinutes;
    final minutosProductivosReales =
    (transcurridos - _sesionActiva!.minutosDistraccion).clamp(0, 999999);
    _sesionActiva!.minutosProductivos = minutosProductivosReales;

    await _guardarSesion(usuario);
    _sesionGuardada = true;
    final sesionGuardada = _sesionActiva!;
    _sesionActiva = null;
    _uidSesion = null;
    _sesionGuardada = false;
    notifyListeners();
    onSesionCancelada?.call(sesionGuardada);
  }

  // Completa la sesion al terminar el tiempo planificado.
  // Auto-guarda en Firestore para que la sesion no se pierda si el
  // usuario sale antes de tocar "Guardar y continuar".
  Future<void> _completarSesion() async {
    if (_sesionActiva == null) return;

    _ticker?.cancel();
    _sesionActiva!.estado = EstadoSesion.completada;

    // Los minutos productivos finales son duracion menos distraccion
    final minutosProductivosReales =
    (_sesionActiva!.duracionPlanificadaMinutos -
        _sesionActiva!.minutosDistraccion)
        .clamp(0, _sesionActiva!.duracionPlanificadaMinutos);
    _sesionActiva!.minutosProductivos = minutosProductivosReales;

    notifyListeners();

    // Auto-guarda usando el usuario fresco de Firestore
    _autoGuardadoCompleter = Completer<void>();
    try {
      if (_uidSesion != null && !_sesionGuardada) {
        final usuario = await _firestoreService.obtenerUsuario(_uidSesion!);
        if (usuario != null) {
          await _guardarSesion(usuario);
          _sesionGuardada = true;
        }
      }
    } catch (_) {
      // Si falla el auto-guardado, el usuario aun puede usar
      // "Guardar y continuar" desde la pantalla de resultados
    } finally {
      _autoGuardadoCompleter!.complete();
      _autoGuardadoCompleter = null;
    }

    // Notificacion local: avisa aunque la app este en segundo plano
    await NotificationService.mostrarFinTemporizador(
      nombreTarea: _sesionActiva!.nombre,
      minutosProductivos: _sesionActiva!.minutosProductivos,
      minutosDistraccion: _sesionActiva!.minutosDistraccion,
    );

    onSesionCompletada?.call(_sesionActiva!);
  }

  // Guarda la sesion como actividades en Firestore y actualiza el XP
  Future<UserModel?> _guardarSesion(UserModel usuario) async {
    if (_sesionActiva == null) return null;

    final sesion = _sesionActiva!;
    var usuarioActualizado = usuario;

    // Registra el tiempo productivo si hay alguno
    if (sesion.minutosProductivos > 0) {
      final xpBase = GamificationService.calcularXP(
        sesion.tipo,
        sesion.minutosProductivos,
      );
      // Aplica el factor de reduccion por distracciones
      final xpFinal = (xpBase * sesion.factorXP).round();

      final actividadProductiva = ActivityModel(
        id: '${sesion.id}_prod',
        nombre: sesion.nombre,
        tipo: sesion.tipo,
        minutos: sesion.minutosProductivos,
        xpGanado: xpFinal,
        fecha: DateTime.now(),
        uidUsuario: usuario.uid,
      );

      await _firestoreService.guardarActividad(actividadProductiva);
      usuarioActualizado = GamificationService.aplicarXP(
        usuarioActualizado,
        xpFinal,
      );
      usuarioActualizado = usuarioActualizado.copyWith(
        minutosProductivosHoy:
        usuarioActualizado.minutosProductivosHoy + sesion.minutosProductivos,
      );
    }

    // Registra el tiempo de distraccion si hay alguno
    if (sesion.minutosDistraccion > 0) {
      final actividadDistraccion = ActivityModel(
        id: '${sesion.id}_dist',
        nombre: 'Distraccion durante ${sesion.nombre}',
        tipo: TipoActividad.distraccion,
        minutos: sesion.minutosDistraccion,
        xpGanado: 0,
        fecha: DateTime.now(),
        uidUsuario: usuario.uid,
      );

      await _firestoreService.guardarActividad(actividadDistraccion);
      usuarioActualizado = usuarioActualizado.copyWith(
        minutosDistraccionHoy:
        usuarioActualizado.minutosDistraccionHoy + sesion.minutosDistraccion,
      );
    }

    // Verifica logros nuevos
    final logrosNuevos =
    GamificationService.verificarLogros(usuarioActualizado);
    if (logrosNuevos.isNotEmpty) {
      usuarioActualizado = usuarioActualizado.copyWith(
        logrosDesbloqueados: [
          ...usuarioActualizado.logrosDesbloqueados,
          ...logrosNuevos,
        ],
      );
    }

    await _firestoreService.guardarUsuario(usuarioActualizado);
    return usuarioActualizado;
  }

  // Guarda (si no se auto-guardo ya) y limpia la sesion despues
  // de mostrar resultados al usuario.
  Future<UserModel?> confirmarResultados(UserModel usuario) async {
    // Espera al auto-guardado si esta en vuelo (evita doble escritura)
    if (_autoGuardadoCompleter != null) {
      await _autoGuardadoCompleter!.future;
    }

    UserModel? resultado;
    if (!_sesionGuardada) {
      resultado = await _guardarSesion(usuario);
      _sesionGuardada = true;
    } else {
      // Ya se persistio, devuelve el estado fresco para refrescar la UI
      resultado = await _firestoreService.obtenerUsuario(usuario.uid);
    }
    _sesionActiva = null;
    _uidSesion = null;
    _sesionGuardada = false;
    notifyListeners();
    return resultado;
  }
}
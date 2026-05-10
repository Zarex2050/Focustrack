// Proveedor global del estado de la aplicacion
// Usa el paquete Provider para compartir datos entre pantallas

import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/user_model.dart';
import '../models/activity_model.dart';
import '../models/mission_model.dart';
import '../services/firestore_service.dart';
import '../services/gamification_service.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AppProvider extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();
  final _uuid = Uuid();

  UserModel? _usuario;
  List<ActivityModel> _actividadesHoy = [];
  List<MissionModel> _misiones = [];
  List<Map<String, dynamic>> _resumenSemanal = [];
  bool _cargando = false;
  String? _mensajeError;
  String? _logrosNuevos; // Notificacion de logro desbloqueado

  // Getters para acceder al estado desde cualquier pantalla
  UserModel? get usuario => _usuario;
  List<ActivityModel> get actividadesHoy => _actividadesHoy;
  List<MissionModel> get misiones => _misiones;
  List<Map<String, dynamic>> get resumenSemanal => _resumenSemanal;
  bool get cargando => _cargando;
  String? get mensajeError => _mensajeError;
  String? get logrosNuevos => _logrosNuevos;

  // Inicializa los datos del usuario cuando inicia sesion
  Future<void> inicializarUsuario(String uid) async {
    _cargando = true;
    notifyListeners();

    try {
      var usuario = await _firestoreService.obtenerUsuario(uid);

      // Si no existe el documento, lo crea con datos basicos
      if (usuario == null) {
        final auth = FirebaseAuth.instance.currentUser;
        usuario = UserModel(
          uid: uid,
          nombre: auth?.displayName ?? auth?.email?.split('@')[0] ?? 'Usuario',
          email: auth?.email ?? '',
          ultimaSesion: DateTime.now(),
        );
        await _firestoreService.guardarUsuario(usuario);
      }

      // Si la ultima sesion fue otro dia calendario, resetea los
      // contadores de minutos productivos/distraccion del dia
      final ahora = DateTime.now();
      final ultima = usuario.ultimaSesion;
      final esOtroDia = ultima.year != ahora.year ||
          ultima.month != ahora.month ||
          ultima.day != ahora.day;
      if (esOtroDia) {
        usuario = usuario.copyWith(
          minutosProductivosHoy: 0,
          minutosDistraccionHoy: 0,
        );
      }

      usuario = GamificationService.actualizarRacha(usuario);
      await _firestoreService.guardarUsuario(usuario);
      _usuario = usuario;

      await _cargarActividadesHoy(uid);
      await _cargarMisiones(uid);
      await _cargarResumenSemanal(uid);
    } catch (e) {
      _mensajeError = 'Error al cargar datos: $e';
    }

    _cargando = false;
    notifyListeners();
  }

  // Carga las actividades registradas hoy
  Future<void> _cargarActividadesHoy(String uid) async {
    final hoy = DateTime.now();
    _actividadesHoy = await _firestoreService.obtenerActividades(
      uid: uid,
      desde: DateTime(hoy.year, hoy.month, hoy.day),
      hasta: DateTime(hoy.year, hoy.month, hoy.day, 23, 59, 59),
    );
  }

  // Carga las misiones del usuario
  Future<void> _cargarMisiones(String uid) async {
    _misiones = await _firestoreService.obtenerMisiones(uid);
    // Si no tiene misiones guardadas, inicializa las predeterminadas
    if (_misiones.isEmpty ||
        !_misiones.any((m) => m.id == 'estudio_1h')) {
      _misiones = MissionModel.misionesDefault();
      await _firestoreService.guardarMisiones(uid, _misiones);
    }
  }

  // Carga el resumen de actividades de los ultimos 7 dias
  Future<void> _cargarResumenSemanal(String uid) async {
    _resumenSemanal =
        await _firestoreService.obtenerResumenSemanal(uid);
  }

  // Registra una nueva actividad y actualiza el XP del usuario
  Future<void> registrarActividad({
    required String nombre,
    required TipoActividad tipo,
    required int minutos,
  }) async {
    if (_usuario == null) return;

    final xpGanado = GamificationService.calcularXP(tipo, minutos);
    final actividad = ActivityModel(
      id: _uuid.v4(),
      nombre: nombre,
      tipo: tipo,
      minutos: minutos,
      xpGanado: xpGanado,
      fecha: DateTime.now(),
      uidUsuario: _usuario!.uid,
    );

    // Guarda la actividad en Firestore
    await _firestoreService.guardarActividad(actividad);
    _actividadesHoy.insert(0, actividad);

    // Actualiza el XP y tiempo del usuario
    var usuarioActualizado =
        GamificationService.aplicarXP(_usuario!, xpGanado);

    // Suma los minutos al contador del dia segun el tipo
    if (tipo == TipoActividad.distraccion) {
      usuarioActualizado = usuarioActualizado.copyWith(
        minutosDistraccionHoy:
            usuarioActualizado.minutosDistraccionHoy + minutos,
      );
    } else {
      usuarioActualizado = usuarioActualizado.copyWith(
        minutosProductivosHoy:
            usuarioActualizado.minutosProductivosHoy + minutos,
      );
    }

    // Verifica si se desbloquearon logros nuevos
    final logrosNuevos =
        GamificationService.verificarLogros(usuarioActualizado);
    if (logrosNuevos.isNotEmpty) {
      final infoLogro = GamificationService
          .catalogoLogros[logrosNuevos.first];
      _logrosNuevos = '${infoLogro?['icono']} ${infoLogro?['titulo']}';
      usuarioActualizado = usuarioActualizado.copyWith(
        logrosDesbloqueados: [
          ...usuarioActualizado.logrosDesbloqueados,
          ...logrosNuevos,
        ],
      );
    }

    // Verifica misiones automaticamente
    await _verificarMisionesAutomaticas(usuarioActualizado);

    _usuario = usuarioActualizado;
    await _firestoreService.guardarUsuario(usuarioActualizado);

    notifyListeners();
  }

  // Marca una mision como completada manualmente
  Future<void> completarMision(String misionId) async {
    if (_usuario == null) return;

    final index = _misiones.indexWhere((m) => m.id == misionId);
    if (index < 0 || _misiones[index].completada) return;

    final mision = _misiones[index];
    _misiones[index] = mision.copyWith(completada: true);

    // Otorga el XP de recompensa
    var usuarioActualizado =
        GamificationService.aplicarXP(_usuario!, mision.xpRecompensa);
    _usuario = usuarioActualizado;

    await _firestoreService.completarMision(_usuario!.uid, misionId);
    await _firestoreService.guardarUsuario(usuarioActualizado);

    notifyListeners();
  }

  // Verifica si alguna mision se completo automaticamente
  Future<void> _verificarMisionesAutomaticas(
      UserModel usuario) async {
    bool cambios = false;

    for (var i = 0; i < _misiones.length; i++) {
      if (_misiones[i].completada) continue;

      final mision = _misiones[i];
      bool cumplida = false;

      // Revisa cada condicion segun el ID de la mision
      if (mision.id == 'registra_3' &&
          _actividadesHoy.length >= 3) {
        cumplida = true;
      } else if (mision.id == 'productividad_70' &&
          usuario.porcentajeProductividad >= 0.7 &&
          usuario.minutosProductivosHoy > 0) {
        cumplida = true;
      } else if (mision.id == 'racha' && usuario.racha > 1) {
        cumplida = true;
      }

      if (cumplida) {
        _misiones[i] = mision.copyWith(completada: true);
        cambios = true;
        if (usuario.uid.isNotEmpty) {
          await _firestoreService.completarMision(
              usuario.uid, mision.id);
        }
      }
    }

    if (cambios) notifyListeners();
  }

  // Genera recomendaciones personalizadas basadas en el comportamiento
  List<Map<String, String>> get recomendaciones {
    if (_usuario == null) return [];
    return GamificationService.generarRecomendaciones(
      _usuario!,
      _actividadesHoy,
    );
  }

  // Limpia la notificacion de logro despues de mostrarla
  void limpiarNotificacionLogro() {
    _logrosNuevos = null;
    notifyListeners();
  }

  // Limpia el estado al cerrar sesion
  void limpiarEstado() {
    _usuario = null;
    _actividadesHoy = [];
    _misiones = [];
    _resumenSemanal = [];
    notifyListeners();
  }
}

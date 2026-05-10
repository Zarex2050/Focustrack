// Servicio de base de datos con Cloud Firestore
// Lee y escribe actividades, misiones y progreso del usuario

import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import '../models/activity_model.dart';
import '../models/mission_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // --- USUARIO ---

  // Obtiene los datos actualizados del usuario desde Firestore
  Future<UserModel?> obtenerUsuario(String uid) async {
    final doc = await _db.collection('usuarios').doc(uid).get();
    if (!doc.exists || doc.data() == null) return null;
    return UserModel.fromFirestore(doc.data()!);
  }

  // Guarda el estado actual del usuario en Firestore
  Future<void> guardarUsuario(UserModel usuario) async {
    await _db
        .collection('usuarios')
        .doc(usuario.uid)
        .set(usuario.toFirestore(), SetOptions(merge: true));
  }

  // Stream que escucha cambios en tiempo real del documento del usuario
  Stream<UserModel?> streamUsuario(String uid) {
    return _db
        .collection('usuarios')
        .doc(uid)
        .snapshots()
        .map((snap) {
      if (!snap.exists || snap.data() == null) return null;
      return UserModel.fromFirestore(snap.data()!);
    });
  }

  // --- ACTIVIDADES ---

  // Guarda una nueva actividad en la subcoleccion del usuario
  Future<void> guardarActividad(ActivityModel actividad) async {
    await _db
        .collection('usuarios')
        .doc(actividad.uidUsuario)
        .collection('actividades')
        .doc(actividad.id)
        .set(actividad.toFirestore());
  }

  // Obtiene las actividades del usuario en un rango de fechas
  Future<List<ActivityModel>> obtenerActividades({
    required String uid,
    required DateTime desde,
    required DateTime hasta,
  }) async {
    final query = await _db
        .collection('usuarios')
        .doc(uid)
        .collection('actividades')
        .where('fecha',
            isGreaterThanOrEqualTo: desde.toIso8601String())
        .where('fecha', isLessThanOrEqualTo: hasta.toIso8601String())
        .orderBy('fecha', descending: true)
        .get();

    return query.docs
        .map((doc) => ActivityModel.fromFirestore(doc.data()))
        .toList();
  }

  // Stream de actividades de hoy para actualizaciones en tiempo real
  Stream<List<ActivityModel>> streamActividadesHoy(String uid) {
    final hoy = DateTime.now();
    final inicioDia = DateTime(hoy.year, hoy.month, hoy.day);
    final finDia = inicioDia.add(const Duration(days: 1));

    return _db
        .collection('usuarios')
        .doc(uid)
        .collection('actividades')
        .where('fecha',
            isGreaterThanOrEqualTo: inicioDia.toIso8601String())
        .where('fecha', isLessThan: finDia.toIso8601String())
        .orderBy('fecha', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => ActivityModel.fromFirestore(doc.data()))
            .toList());
  }

  // --- MISIONES ---

  // Guarda las misiones del dia para el usuario
  Future<void> guardarMisiones(
    String uid,
    List<MissionModel> misiones,
  ) async {
    final batch = _db.batch();
    for (final mision in misiones) {
      final ref = _db
          .collection('usuarios')
          .doc(uid)
          .collection('misiones')
          .doc(mision.id);
      batch.set(ref, mision.toFirestore(), SetOptions(merge: true));
    }
    await batch.commit();
  }

  // Obtiene las misiones guardadas del usuario
  Future<List<MissionModel>> obtenerMisiones(String uid) async {
    final query = await _db
        .collection('usuarios')
        .doc(uid)
        .collection('misiones')
        .get();

    if (query.docs.isEmpty) {
      // Si no hay misiones guardadas, devuelve las predeterminadas
      return MissionModel.misionesDefault();
    }

    return query.docs
        .map((doc) => MissionModel.fromFirestore(doc.data()))
        .toList();
  }

  // Marca una mision como completada
  Future<void> completarMision(String uid, String misionId) async {
    await _db
        .collection('usuarios')
        .doc(uid)
        .collection('misiones')
        .doc(misionId)
        .update({'completada': true});
  }

  // --- ESTADISTICAS SEMANALES ---

  // Calcula el resumen de actividades por dia de la ultima semana
  Future<List<Map<String, dynamic>>> obtenerResumenSemanal(
      String uid) async {
    final hoy = DateTime.now();
    final hace7Dias = hoy.subtract(const Duration(days: 7));

    final actividades = await obtenerActividades(
      uid: uid,
      desde: hace7Dias,
      hasta: hoy,
    );

    // Agrupa las actividades por dia
    final resumenPorDia = <String, Map<String, dynamic>>{};
    for (var i = 0; i < 7; i++) {
      final dia = hoy.subtract(Duration(days: 6 - i));
      final clave =
          '${dia.year}-${dia.month.toString().padLeft(2, '0')}-${dia.day.toString().padLeft(2, '0')}';
      resumenPorDia[clave] = {
        'fecha': dia,
        'minutosProductivos': 0,
        'minutosDistraccion': 0,
      };
    }

    for (final act in actividades) {
      final clave =
          '${act.fecha.year}-${act.fecha.month.toString().padLeft(2, '0')}-${act.fecha.day.toString().padLeft(2, '0')}';
      if (resumenPorDia.containsKey(clave)) {
        if (act.tipo == TipoActividad.distraccion) {
          resumenPorDia[clave]!['minutosDistraccion'] += act.minutos;
        } else {
          resumenPorDia[clave]!['minutosProductivos'] += act.minutos;
        }
      }
    }

    return resumenPorDia.values.toList();
  }
}

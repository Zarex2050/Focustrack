// Modelo de usuario para FocusTrack
// Almacena el progreso, nivel y racha del estudiante

class UserModel {
  final String uid;
  final String nombre;
  final String email;
  final int xp;
  final int xpParaSiguienteNivel;
  final int nivel;
  final int racha;
  final DateTime ultimaSesion;
  final int minutosProductivosHoy;
  final int minutosDistraccionHoy;
  final List<String> logrosDesbloqueados;

  const UserModel({
    required this.uid,
    required this.nombre,
    required this.email,
    this.xp = 0,
    this.xpParaSiguienteNivel = 500,
    this.nivel = 1,
    this.racha = 0,
    required this.ultimaSesion,
    this.minutosProductivosHoy = 0,
    this.minutosDistraccionHoy = 0,
    this.logrosDesbloqueados = const [],
  });

  // Calcula el porcentaje de XP para la barra de progreso
  double get porcentajeXP =>
      xp / xpParaSiguienteNivel;

  // Devuelve el nombre del rango segun el nivel actual
  String get rango {
    if (nivel <= 2) return 'Principiante';
    if (nivel <= 5) return 'Explorador';
    if (nivel <= 10) return 'Estudiante';
    if (nivel <= 15) return 'Enfocado';
    if (nivel <= 20) return 'Experto';
    return 'Maestro';
  }

  // Porcentaje de productividad del dia
  double get porcentajeProductividad {
    final total = minutosProductivosHoy + minutosDistraccionHoy;
    if (total == 0) return 0;
    return minutosProductivosHoy / total;
  }

  // Etapa del avatar segun el XP total acumulado
  String get etapaAvatar {
    final xpTotal = (nivel - 1) * xpParaSiguienteNivel + xp;
    if (xpTotal < 500) return 'semilla';
    if (xpTotal < 2000) return 'planta';
    if (xpTotal < 5000) return 'brote';
    if (xpTotal < 10000) return 'arbol';
    return 'bosque';
  }

  // Convierte el modelo a Map para guardar en Firestore
  Map<String, dynamic> toFirestore() {
    return {
      'uid': uid,
      'nombre': nombre,
      'email': email,
      'xp': xp,
      'xpParaSiguienteNivel': xpParaSiguienteNivel,
      'nivel': nivel,
      'racha': racha,
      'ultimaSesion': ultimaSesion.toIso8601String(),
      'minutosProductivosHoy': minutosProductivosHoy,
      'minutosDistraccionHoy': minutosDistraccionHoy,
      'logrosDesbloqueados': logrosDesbloqueados,
    };
  }

  // Crea un UserModel desde un documento de Firestore
  factory UserModel.fromFirestore(Map<String, dynamic> data) {
    return UserModel(
      uid: data['uid'] ?? '',
      nombre: data['nombre'] ?? 'Usuario',
      email: data['email'] ?? '',
      xp: data['xp'] ?? 0,
      xpParaSiguienteNivel: data['xpParaSiguienteNivel'] ?? 500,
      nivel: data['nivel'] ?? 1,
      racha: data['racha'] ?? 0,
      ultimaSesion: DateTime.tryParse(data['ultimaSesion'] ?? '') ??
          DateTime.now(),
      minutosProductivosHoy: data['minutosProductivosHoy'] ?? 0,
      minutosDistraccionHoy: data['minutosDistraccionHoy'] ?? 0,
      logrosDesbloqueados:
          List<String>.from(data['logrosDesbloqueados'] ?? []),
    );
  }

  // Crea una copia del modelo con valores actualizados
  UserModel copyWith({
    int? xp,
    int? xpParaSiguienteNivel,
    int? nivel,
    int? racha,
    DateTime? ultimaSesion,
    int? minutosProductivosHoy,
    int? minutosDistraccionHoy,
    List<String>? logrosDesbloqueados,
  }) {
    return UserModel(
      uid: uid,
      nombre: nombre,
      email: email,
      xp: xp ?? this.xp,
      xpParaSiguienteNivel:
          xpParaSiguienteNivel ?? this.xpParaSiguienteNivel,
      nivel: nivel ?? this.nivel,
      racha: racha ?? this.racha,
      ultimaSesion: ultimaSesion ?? this.ultimaSesion,
      minutosProductivosHoy:
          minutosProductivosHoy ?? this.minutosProductivosHoy,
      minutosDistraccionHoy:
          minutosDistraccionHoy ?? this.minutosDistraccionHoy,
      logrosDesbloqueados:
          logrosDesbloqueados ?? this.logrosDesbloqueados,
    );
  }
}

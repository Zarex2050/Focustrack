// Modelo de actividad registrada por el usuario
// Puede ser productiva, distractora o academica

enum TipoActividad { productiva, distraccion, academica }

class ActivityModel {
  final String id;
  final String nombre;
  final TipoActividad tipo;
  final int minutos;
  final int xpGanado;
  final DateTime fecha;
  final String uidUsuario;

  const ActivityModel({
    required this.id,
    required this.nombre,
    required this.tipo,
    required this.minutos,
    required this.xpGanado,
    required this.fecha,
    required this.uidUsuario,
  });

  // Devuelve true si la actividad suma XP
  bool get esProductiva => tipo != TipoActividad.distraccion;

  // Etiqueta legible del tipo de actividad
  String get tipoTexto {
    switch (tipo) {
      case TipoActividad.productiva:
        return 'Productiva';
      case TipoActividad.distraccion:
        return 'Distraccion';
      case TipoActividad.academica:
        return 'Academica';
    }
  }

  // Formato legible de la duracion
  String get duracionTexto {
    final h = minutos ~/ 60;
    final m = minutos % 60;
    if (h > 0) return '${h}h ${m}min';
    return '${m}min';
  }

  Map<String, dynamic> toFirestore() {
    return {
      'id': id,
      'nombre': nombre,
      'tipo': tipo.name,
      'minutos': minutos,
      'xpGanado': xpGanado,
      'fecha': fecha.toIso8601String(),
      'uidUsuario': uidUsuario,
    };
  }

  factory ActivityModel.fromFirestore(Map<String, dynamic> data) {
    return ActivityModel(
      id: data['id'] ?? '',
      nombre: data['nombre'] ?? '',
      tipo: TipoActividad.values.firstWhere(
        (t) => t.name == data['tipo'],
        orElse: () => TipoActividad.productiva,
      ),
      minutos: data['minutos'] ?? 0,
      xpGanado: data['xpGanado'] ?? 0,
      fecha: DateTime.tryParse(data['fecha'] ?? '') ?? DateTime.now(),
      uidUsuario: data['uidUsuario'] ?? '',
    );
  }
}

// Modelo de mision diaria o semanal
// Las misiones motivan al usuario a mantener habitos constantes

enum TipoMision { diaria, semanal }

class MissionModel {
  final String id;
  final String titulo;
  final String descripcion;
  final int xpRecompensa;
  final TipoMision tipo;
  final bool completada;
  final String? condicion; // Ejemplo: 'minutos_productivos >= 60'
  final String icono;

  const MissionModel({
    required this.id,
    required this.titulo,
    required this.descripcion,
    required this.xpRecompensa,
    this.tipo = TipoMision.diaria,
    this.completada = false,
    this.condicion,
    this.icono = '🎯',
  });

  MissionModel copyWith({bool? completada}) {
    return MissionModel(
      id: id,
      titulo: titulo,
      descripcion: descripcion,
      xpRecompensa: xpRecompensa,
      tipo: tipo,
      completada: completada ?? this.completada,
      condicion: condicion,
      icono: icono,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'id': id,
      'titulo': titulo,
      'descripcion': descripcion,
      'xpRecompensa': xpRecompensa,
      'tipo': tipo.name,
      'completada': completada,
      'condicion': condicion,
      'icono': icono,
    };
  }

  factory MissionModel.fromFirestore(Map<String, dynamic> data) {
    return MissionModel(
      id: data['id'] ?? '',
      titulo: data['titulo'] ?? '',
      descripcion: data['descripcion'] ?? '',
      xpRecompensa: data['xpRecompensa'] ?? 0,
      tipo: TipoMision.values.firstWhere(
        (t) => t.name == data['tipo'],
        orElse: () => TipoMision.diaria,
      ),
      completada: data['completada'] ?? false,
      condicion: data['condicion'],
      icono: data['icono'] ?? '🎯',
    );
  }

  // Misiones predefinidas que se generan cada dia
  static List<MissionModel> misionesDefault() {
    return [
      const MissionModel(
        id: 'estudio_1h',
        titulo: 'Estudia 1 hora sin parar',
        descripcion: 'Completa un bloque de estudio continuo',
        xpRecompensa: 30,
        icono: '📖',
      ),
      const MissionModel(
        id: 'registra_3',
        titulo: 'Registra 3 actividades',
        descripcion: 'Lleva control detallado de tu dia',
        xpRecompensa: 20,
        icono: '✅',
      ),
      const MissionModel(
        id: 'racha',
        titulo: 'Mantén la racha',
        descripcion: 'Abre la app un dia mas consecutivo',
        xpRecompensa: 25,
        icono: '🔥',
      ),
      const MissionModel(
        id: 'productividad_70',
        titulo: 'Supera 70% de productividad',
        descripcion: 'Que mas del 70% de tu tiempo sea productivo',
        xpRecompensa: 40,
        icono: '🎯',
      ),
    ];
  }
}

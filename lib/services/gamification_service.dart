// Servicio de gamificacion
// Calcula XP, niveles, rachas y logros del usuario

import '../models/user_model.dart';
import '../models/activity_model.dart';

class GamificationService {
  // XP base que da cada minuto segun el tipo de actividad
  static const double _xpPorMinutoProductivo = 0.5;
  static const double _xpPorMinutoAcademico = 0.4;

  // Calcula cuantos XP gana una actividad
  static int calcularXP(TipoActividad tipo, int minutos) {
    switch (tipo) {
      case TipoActividad.productiva:
        return (minutos * _xpPorMinutoProductivo).round();
      case TipoActividad.academica:
        return (minutos * _xpPorMinutoAcademico).round();
      case TipoActividad.distraccion:
        return 0; // Las distracciones no suman XP
    }
  }

  // XP necesario para llegar al siguiente nivel
  // Aumenta progresivamente con cada nivel
  static int xpParaNivel(int nivel) {
    return (500 * (1 + (nivel - 1) * 0.3)).round();
  }

  // Aplica el XP ganado al usuario y sube de nivel si es necesario
  static UserModel aplicarXP(UserModel usuario, int xpGanado) {
    int xpActual = usuario.xp + xpGanado;
    int nivel = usuario.nivel;
    int xpMaximo = usuario.xpParaSiguienteNivel;

    // Si el XP supera el maximo, el usuario sube de nivel
    while (xpActual >= xpMaximo) {
      xpActual -= xpMaximo;
      nivel++;
      xpMaximo = xpParaNivel(nivel);
    }

    return usuario.copyWith(
      xp: xpActual,
      nivel: nivel,
      xpParaSiguienteNivel: xpMaximo,
    );
  }

  // Verifica y actualiza la racha del usuario
  static UserModel actualizarRacha(UserModel usuario) {
    final ahora = DateTime.now();
    final ultimaSesion = usuario.ultimaSesion;
    final diferenciaDias = ahora.difference(ultimaSesion).inDays;

    int nuevaRacha = usuario.racha;

    if (diferenciaDias == 1) {
      // El usuario entro ayer: la racha continua
      nuevaRacha++;
    } else if (diferenciaDias > 1) {
      // Perdio la racha por inactividad
      nuevaRacha = 1;
    }
    // Si es el mismo dia no cambia la racha

    return usuario.copyWith(
      racha: nuevaRacha,
      ultimaSesion: ahora,
    );
  }

  // Verifica si el usuario desbloqueo algun logro nuevo
  static List<String> verificarLogros(UserModel usuario) {
    final logrosNuevos = <String>[];
    final logrosActuales = usuario.logrosDesbloqueados;

    // Logro: Primera racha de 7 dias
    if (usuario.racha >= 7 &&
        !logrosActuales.contains('racha_7')) {
      logrosNuevos.add('racha_7');
    }

    // Logro: Primera racha de 30 dias
    if (usuario.racha >= 30 &&
        !logrosActuales.contains('racha_30')) {
      logrosNuevos.add('racha_30');
    }

    // Logro: Nivel 5 alcanzado
    if (usuario.nivel >= 5 &&
        !logrosActuales.contains('nivel_5')) {
      logrosNuevos.add('nivel_5');
    }

    // Logro: Nivel 10 alcanzado
    if (usuario.nivel >= 10 &&
        !logrosActuales.contains('nivel_10')) {
      logrosNuevos.add('nivel_10');
    }

    // Logro: Primer dia con mas de 70% de productividad
    if (usuario.porcentajeProductividad >= 0.7 &&
        !logrosActuales.contains('prod_70')) {
      logrosNuevos.add('prod_70');
    }

    return logrosNuevos;
  }

  // Descripcion y emoji de cada logro
  static Map<String, Map<String, String>> catalogoLogros = {
    'racha_7': {
      'titulo': 'Racha de 7 dias',
      'descripcion': 'Usaste FocusTrack 7 dias seguidos',
      'icono': '🔥',
      'xp': '150',
    },
    'racha_30': {
      'titulo': 'Maestro de la constancia',
      'descripcion': 'Racha de 30 dias consecutivos',
      'icono': '🏆',
      'xp': '500',
    },
    'nivel_5': {
      'titulo': 'Explorador',
      'descripcion': 'Alcanzaste el nivel 5',
      'icono': '⭐',
      'xp': '100',
    },
    'nivel_10': {
      'titulo': 'Estudiante Avanzado',
      'descripcion': 'Alcanzaste el nivel 10',
      'icono': '🌟',
      'xp': '300',
    },
    'prod_70': {
      'titulo': 'Dia Productivo',
      'descripcion': 'Superaste el 70% de productividad',
      'icono': '🎯',
      'xp': '80',
    },
  };

  // Devuelve el emoji y nombre del avatar segun la etapa
  static Map<String, String> infoAvatar(String etapa) {
    switch (etapa) {
      case 'semilla':
        return {'emoji': '🥚', 'nombre': 'Semilla', 'descripcion': 'Estas empezando tu camino'};
      case 'planta':
        return {'emoji': '🌱', 'nombre': 'Planta Nueva', 'descripcion': 'Tus habitos comienzan a crecer'};
      case 'brote':
        return {'emoji': '🌿', 'nombre': 'Brote Fuerte', 'descripcion': 'Estas desarrollando rutinas solidas'};
      case 'arbol':
        return {'emoji': '🌳', 'nombre': 'Arbol Productivo', 'descripcion': 'Tu disciplina es tu fortaleza'};
      case 'bosque':
        return {'emoji': '🌲', 'nombre': 'Maestro del Bosque', 'descripcion': 'Nivel maximo de productividad'};
      default:
        return {'emoji': '🥚', 'nombre': 'Semilla', 'descripcion': 'Estas empezando'};
    }
  }

  // Genera recomendaciones simples basadas en el comportamiento del usuario
  static List<Map<String, String>> generarRecomendaciones(
    UserModel usuario,
    List<ActivityModel> actividades,
  ) {
    final recomendaciones = <Map<String, String>>[];

    // Verifica si la productividad del dia es baja
    if (usuario.porcentajeProductividad < 0.5 &&
        usuario.minutosProductivosHoy > 0) {
      recomendaciones.add({
        'tipo': 'alerta',
        'titulo': 'Tu productividad esta baja hoy',
        'descripcion':
            'Has tenido mas tiempo de distraccion que productivo. '
            'Intenta un bloque de 25 minutos enfocado ahora.',
        'icono': '⚠️',
      });
    }

    // Si lleva varios dias de racha, lo motiva a continuar
    if (usuario.racha >= 3) {
      recomendaciones.add({
        'tipo': 'motivacion',
        'titulo': 'Vas muy bien con tu racha',
        'descripcion':
            'Llevas ${usuario.racha} dias consecutivos. '
            'Si la mantienes 7 dias, desbloqueas el logro Racha de 7 dias.',
        'icono': '🔥',
      });
    }

    // Sugerencia general si el usuario no tiene actividades hoy
    if (actividades.isEmpty) {
      recomendaciones.add({
        'tipo': 'sugerencia',
        'titulo': 'Registra tu primera actividad del dia',
        'descripcion':
            'El simple acto de registrar lo que haces '
            'te vuelve mas consciente de tu tiempo.',
        'icono': '📝',
      });
    }

    // Recomendacion de logro proximo
    recomendaciones.add({
      'tipo': 'logro',
      'titulo': 'Logro en camino',
      'descripcion':
          'Mantén tu productividad por encima del 70% hoy '
          'para desbloquear el logro Dia Productivo y ganar 80 XP.',
      'icono': '🎯',
    });

    return recomendaciones;
  }
}
